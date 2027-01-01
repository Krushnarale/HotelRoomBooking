package com.hotel.dao;

import com.hotel.model.Room;
import com.hotel.util.DBConnection;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for hotel rooms (rooms table).
 */
public class RoomDAO {

    private static final String SELECT_COLS =
            "id, room_number, room_name, category, price_per_night, capacity, "
            + "description, amenities, image_url, is_available, created_at";

    public List<Room> findAll() throws SQLException {
        List<Room> rooms = new ArrayList<>();
        String sql = "SELECT " + SELECT_COLS + " FROM rooms ORDER BY price_per_night ASC, room_number ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                rooms.add(mapRow(rs));
            }
        }
        return rooms;
    }

    public List<Room> findFeatured(int limit) throws SQLException {
        List<Room> rooms = new ArrayList<>();
        String sql = "SELECT " + SELECT_COLS + " FROM rooms WHERE is_available = TRUE "
                + "ORDER BY price_per_night ASC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(1, limit));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    rooms.add(mapRow(rs));
                }
            }
        }
        return rooms;
    }

    public Room findById(int id) throws SQLException {
        String sql = "SELECT " + SELECT_COLS + " FROM rooms WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public List<String> findAllCategories() throws SQLException {
        List<String> categories = new ArrayList<>();
        String sql = "SELECT DISTINCT category FROM rooms ORDER BY category ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                categories.add(rs.getString("category"));
            }
        }
        return categories;
    }

    /**
     * Searches rooms with optional filters: keyword, category, guest capacity, max price,
     * and date-range availability (excluding rooms with overlapping PENDING/CONFIRMED bookings).
     */
    public List<Room> searchAvailableRooms(String keyword, String category, Integer guests,
                                           BigDecimal maxPrice, Date checkIn, Date checkOut,
                                           boolean onlyAvailable) throws SQLException {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT " + SELECT_COLS + " FROM rooms r WHERE 1=1");

        if (onlyAvailable || (checkIn != null && checkOut != null)) {
            sql.append(" AND r.is_available = TRUE");
        }

        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + keyword.trim().toLowerCase() + "%";
            sql.append(" AND (LOWER(r.room_name) LIKE ? OR LOWER(r.description) LIKE ? "
                    + "OR LOWER(r.amenities) LIKE ? OR LOWER(r.category) LIKE ? "
                    + "OR LOWER(r.room_number) LIKE ?)");
            for (int i = 0; i < 5; i++) {
                params.add(like);
            }
        }

        if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category.trim())) {
            sql.append(" AND r.category = ?");
            params.add(category.trim());
        }

        if (guests != null && guests > 0) {
            sql.append(" AND r.capacity >= ?");
            params.add(guests);
        }

        if (maxPrice != null && maxPrice.compareTo(BigDecimal.ZERO) > 0) {
            sql.append(" AND r.price_per_night <= ?");
            params.add(maxPrice);
        }

        if (checkIn != null && checkOut != null) {
            sql.append(" AND NOT EXISTS ("
                    + "SELECT 1 FROM bookings b "
                    + "WHERE b.room_id = r.id "
                    + "AND b.status IN ('PENDING', 'CONFIRMED') "
                    + "AND b.check_in_date < ? "
                    + "AND b.check_out_date > ?"
                    + ")");
            params.add(checkOut);
            params.add(checkIn);
        }

        sql.append(" ORDER BY r.price_per_night ASC, r.room_number ASC");

        List<Room> rooms = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                Object param = params.get(i);
                if (param instanceof String) {
                    ps.setString(i + 1, (String) param);
                } else if (param instanceof Integer) {
                    ps.setInt(i + 1, (Integer) param);
                } else if (param instanceof BigDecimal) {
                    ps.setBigDecimal(i + 1, (BigDecimal) param);
                } else if (param instanceof Date) {
                    ps.setDate(i + 1, (Date) param);
                }
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    rooms.add(mapRow(rs));
                }
            }
        }
        return rooms;
    }

    public boolean roomNumberExists(String roomNumber, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM rooms WHERE room_number = ?"
                : "SELECT 1 FROM rooms WHERE room_number = ? AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, roomNumber.trim());
            if (excludeId != null) {
                ps.setInt(2, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int addRoom(Room room) throws SQLException {
        String sql = "INSERT INTO rooms (room_number, room_name, category, price_per_night, capacity, "
                + "description, amenities, image_url, is_available) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, room.getRoomNumber().trim());
            ps.setString(2, room.getRoomName().trim());
            ps.setString(3, room.getCategory().trim());
            ps.setBigDecimal(4, room.getPricePerNight());
            ps.setInt(5, room.getCapacity());
            ps.setString(6, room.getDescription() != null ? room.getDescription().trim() : "");
            ps.setString(7, room.getAmenities() != null ? room.getAmenities().trim() : "");
            ps.setString(8, room.getImageUrl() != null ? room.getImageUrl().trim() : "images/room-standard.jpg");
            ps.setBoolean(9, room.isAvailable());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    room.setId(id);
                    return id;
                }
            }
        }
        return -1;
    }

    public boolean updateRoom(Room room) throws SQLException {
        String sql = "UPDATE rooms SET room_number = ?, room_name = ?, category = ?, price_per_night = ?, "
                + "capacity = ?, description = ?, amenities = ?, image_url = ?, is_available = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, room.getRoomNumber().trim());
            ps.setString(2, room.getRoomName().trim());
            ps.setString(3, room.getCategory().trim());
            ps.setBigDecimal(4, room.getPricePerNight());
            ps.setInt(5, room.getCapacity());
            ps.setString(6, room.getDescription() != null ? room.getDescription().trim() : "");
            ps.setString(7, room.getAmenities() != null ? room.getAmenities().trim() : "");
            ps.setString(8, room.getImageUrl() != null ? room.getImageUrl().trim() : "images/room-standard.jpg");
            ps.setBoolean(9, room.isAvailable());
            ps.setInt(10, room.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleAvailability(int roomId, boolean available) throws SQLException {
        String sql = "UPDATE rooms SET is_available = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, available);
            ps.setInt(2, roomId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean hasBookings(int roomId) throws SQLException {
        String sql = "SELECT 1 FROM bookings WHERE room_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean deleteRoom(int roomId) throws SQLException {
        String sql = "DELETE FROM rooms WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countRooms() throws SQLException {
        return queryCount("SELECT COUNT(*) FROM rooms");
    }

    public int countAvailableRooms() throws SQLException {
        return queryCount("SELECT COUNT(*) FROM rooms WHERE is_available = TRUE");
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

    private Room mapRow(ResultSet rs) throws SQLException {
        Room room = new Room();
        room.setId(rs.getInt("id"));
        room.setRoomNumber(rs.getString("room_number"));
        room.setRoomName(rs.getString("room_name"));
        room.setCategory(rs.getString("category"));
        room.setPricePerNight(rs.getBigDecimal("price_per_night"));
        room.setCapacity(rs.getInt("capacity"));
        room.setDescription(rs.getString("description"));
        room.setAmenities(rs.getString("amenities"));
        room.setImageUrl(rs.getString("image_url"));
        room.setAvailable(rs.getBoolean("is_available"));
        room.setCreatedAt(rs.getTimestamp("created_at"));
        return room;
    }
}
