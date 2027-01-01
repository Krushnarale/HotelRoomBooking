package com.hotel.dao;

import com.hotel.model.Booking;
import com.hotel.util.DBConnection;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for hotel bookings (bookings table).
 * Uses database transactions and row-level locking (SELECT ... FOR UPDATE)
 * to prevent overlapping double bookings under concurrent requests.
 */
public class BookingDAO {

    /**
     * Outcome object returned when creating a booking transactionally.
     */
    public static class BookingResult {
        private final boolean success;
        private final int bookingId;
        private final String message;

        public BookingResult(boolean success, int bookingId, String message) {
            this.success = success;
            this.bookingId = bookingId;
            this.message = message;
        }

        public boolean isSuccess() {
            return success;
        }

        public int getBookingId() {
            return bookingId;
        }

        public String getMessage() {
            return message;
        }
    }

    private static final String BASE_JOIN_SQL =
            "SELECT b.id, b.user_id, b.room_id, b.check_in_date, b.check_out_date, "
            + "b.guests, b.nights, b.total_price, b.status, b.special_requests, b.created_at, "
            + "u.full_name AS user_name, u.email AS user_email, u.phone AS user_phone, "
            + "r.room_number, r.room_name, r.category AS room_category, "
            + "r.image_url AS room_image_url, r.price_per_night "
            + "FROM bookings b "
            + "INNER JOIN users u ON b.user_id = u.id "
            + "INNER JOIN rooms r ON b.room_id = r.id ";

    /**
     * Creates a booking inside a database transaction.
     * Locks the target room row with FOR UPDATE, validates availability, capacity,
     * dates, and overlapping reservations, computes total price server-side,
     * and inserts the booking atomically.
     */
    public BookingResult createBookingTransactional(int userId, int roomId, LocalDate checkIn,
                                                    LocalDate checkOut, int guests, String specialRequests)
            throws SQLException {

        LocalDate today = LocalDate.now();
        if (checkIn == null || checkOut == null) {
            return new BookingResult(false, -1, "Please select both check-in and check-out dates.");
        }
        if (checkIn.isBefore(today)) {
            return new BookingResult(false, -1, "Check-in date must be today or a future date.");
        }
        if (!checkOut.isAfter(checkIn)) {
            return new BookingResult(false, -1, "Check-out date must be after the check-in date.");
        }
        if (guests < 1) {
            return new BookingResult(false, -1, "At least 1 guest is required.");
        }

        long nightsLong = ChronoUnit.DAYS.between(checkIn, checkOut);
        if (nightsLong < 1 || nightsLong > 365) {
            return new BookingResult(false, -1, "Stay duration must be between 1 and 365 nights.");
        }
        int nights = (int) nightsLong;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // Lock the room row to serialize concurrent booking attempts for this room
            BigDecimal pricePerNight;
            int capacity;
            boolean isAvailable;
            String lockRoomSql = "SELECT price_per_night, capacity, is_available FROM rooms WHERE id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(lockRoomSql)) {
                ps.setInt(1, roomId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return new BookingResult(false, -1, "Selected room was not found.");
                    }
                    pricePerNight = rs.getBigDecimal("price_per_night");
                    capacity = rs.getInt("capacity");
                    isAvailable = rs.getBoolean("is_available");
                }
            }

            if (!isAvailable) {
                conn.rollback();
                return new BookingResult(false, -1, "This room is currently unavailable for booking.");
            }
            if (guests > capacity) {
                conn.rollback();
                return new BookingResult(false, -1,
                        "Guest count exceeds room capacity (maximum " + capacity + " guests).");
            }

            // Check for overlapping active bookings (CANCELLED bookings do not block availability)
            String overlapSql = "SELECT COUNT(*) FROM bookings "
                    + "WHERE room_id = ? "
                    + "AND status IN ('PENDING', 'CONFIRMED') "
                    + "AND check_in_date < ? "
                    + "AND check_out_date > ?";
            try (PreparedStatement ps = conn.prepareStatement(overlapSql)) {
                ps.setInt(1, roomId);
                ps.setDate(2, Date.valueOf(checkOut));
                ps.setDate(3, Date.valueOf(checkIn));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        conn.rollback();
                        return new BookingResult(false, -1,
                                "This room is already booked for the selected dates. Please choose different dates or another room.");
                    }
                }
            }

            // Authoritative server-side price calculation
            BigDecimal totalPrice = pricePerNight.multiply(BigDecimal.valueOf(nights));

            String insertSql = "INSERT INTO bookings "
                    + "(user_id, room_id, check_in_date, check_out_date, guests, nights, total_price, status, special_requests) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            int newId = -1;
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, userId);
                ps.setInt(2, roomId);
                ps.setDate(3, Date.valueOf(checkIn));
                ps.setDate(4, Date.valueOf(checkOut));
                ps.setInt(5, guests);
                ps.setInt(6, nights);
                ps.setBigDecimal(7, totalPrice);
                ps.setString(8, Booking.STATUS_PENDING);
                ps.setString(9, specialRequests != null ? specialRequests.trim() : "");
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        newId = keys.getInt(1);
                    }
                }
            }

            conn.commit();
            return new BookingResult(true, newId, "Booking confirmed successfully!");
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                    // Keep original exception
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                    // Closing best-effort
                }
            }
        }
    }

    public boolean isRoomAvailableForDates(int roomId, LocalDate checkIn, LocalDate checkOut) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings "
                + "WHERE room_id = ? "
                + "AND status IN ('PENDING', 'CONFIRMED') "
                + "AND check_in_date < ? "
                + "AND check_out_date > ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setDate(2, Date.valueOf(checkOut));
            ps.setDate(3, Date.valueOf(checkIn));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) == 0;
            }
        }
    }

    public List<Booking> findByUserId(int userId) throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = BASE_JOIN_SQL + "WHERE b.user_id = ? ORDER BY b.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Booking> findAll() throws SQLException {
        return findAllByStatus(null);
    }

    public List<Booking> findAllByStatus(String status) throws SQLException {
        List<Booking> list = new ArrayList<>();
        boolean filterStatus = status != null && !status.trim().isEmpty() && !"ALL".equalsIgnoreCase(status.trim());
        String sql = BASE_JOIN_SQL
                + (filterStatus ? "WHERE b.status = ? " : "")
                + "ORDER BY b.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (filterStatus) {
                ps.setString(1, status.trim().toUpperCase());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Booking> findRecent(int limit) throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = BASE_JOIN_SQL + "ORDER BY b.created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(1, limit));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /**
     * Cancels a booking owned by the specified user.
     * Cancelled bookings no longer block room availability.
     */
    public boolean cancelByUser(int bookingId, int userId) throws SQLException {
        String sql = "UPDATE bookings SET status = ? "
                + "WHERE id = ? AND user_id = ? AND status IN ('PENDING', 'CONFIRMED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, Booking.STATUS_CANCELLED);
            ps.setInt(2, bookingId);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Updates booking status from the admin panel (CONFIRMED or CANCELLED).
     */
    public boolean updateStatusByAdmin(int bookingId, String newStatus) throws SQLException {
        if (!Booking.STATUS_CONFIRMED.equals(newStatus)
                && !Booking.STATUS_CANCELLED.equals(newStatus)
                && !Booking.STATUS_PENDING.equals(newStatus)) {
            return false;
        }
        String sql = "UPDATE bookings SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Checks if a room has upcoming/overlapping active bookings when an admin tries to re-confirm a cancelled booking.
     */
    public boolean canConfirmBooking(int bookingId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int roomId;
            Date checkIn;
            Date checkOut;
            String findSql = "SELECT room_id, check_in_date, check_out_date FROM bookings WHERE id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(findSql)) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    roomId = rs.getInt("room_id");
                    checkIn = rs.getDate("check_in_date");
                    checkOut = rs.getDate("check_out_date");
                }
            }

            String overlapSql = "SELECT COUNT(*) FROM bookings "
                    + "WHERE room_id = ? AND id <> ? "
                    + "AND status IN ('PENDING', 'CONFIRMED') "
                    + "AND check_in_date < ? AND check_out_date > ?";
            boolean available;
            try (PreparedStatement ps = conn.prepareStatement(overlapSql)) {
                ps.setInt(1, roomId);
                ps.setInt(2, bookingId);
                ps.setDate(3, checkOut);
                ps.setDate(4, checkIn);
                try (ResultSet rs = ps.executeQuery()) {
                    available = rs.next() && rs.getInt(1) == 0;
                }
            }

            if (!available) {
                conn.rollback();
                return false;
            }

            String updateSql = "UPDATE bookings SET status = ? WHERE id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, Booking.STATUS_CONFIRMED);
                ps.setInt(2, bookingId);
                ps.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    /**
     * Fetches booked date ranges for a specific room (used to inform guests on the booking page).
     */
    public List<Date[]> findUpcomingBookedRanges(int roomId) throws SQLException {
        List<Date[]> ranges = new ArrayList<>();
        String sql = "SELECT check_in_date, check_out_date FROM bookings "
                + "WHERE room_id = ? AND status IN ('PENDING', 'CONFIRMED') "
                + "AND check_out_date > CURRENT_DATE "
                + "ORDER BY check_in_date ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ranges.add(new Date[]{rs.getDate("check_in_date"), rs.getDate("check_out_date")});
                }
            }
        }
        return ranges;
    }

    public int countBookings() throws SQLException {
        return queryCount("SELECT COUNT(*) FROM bookings");
    }

    public int countBookingsByStatus(String status) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings WHERE status = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public BigDecimal calculateTotalRevenue() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_price), 0) FROM bookings WHERE status = 'CONFIRMED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        }
        return BigDecimal.ZERO;
    }

    private int queryCount(String sql) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setId(rs.getInt("id"));
        b.setUserId(rs.getInt("user_id"));
        b.setRoomId(rs.getInt("room_id"));
        b.setCheckInDate(rs.getDate("check_in_date"));
        b.setCheckOutDate(rs.getDate("check_out_date"));
        b.setGuests(rs.getInt("guests"));
        b.setNights(rs.getInt("nights"));
        b.setTotalPrice(rs.getBigDecimal("total_price"));
        b.setStatus(rs.getString("status"));
        b.setSpecialRequests(rs.getString("special_requests"));
        b.setCreatedAt(rs.getTimestamp("created_at"));
        b.setUserName(rs.getString("user_name"));
        b.setUserEmail(rs.getString("user_email"));
        b.setUserPhone(rs.getString("user_phone"));
        b.setRoomNumber(rs.getString("room_number"));
        b.setRoomName(rs.getString("room_name"));
        b.setRoomCategory(rs.getString("room_category"));
        b.setRoomImageUrl(rs.getString("room_image_url"));
        b.setPricePerNight(rs.getBigDecimal("price_per_night"));
        return b;
    }
}
