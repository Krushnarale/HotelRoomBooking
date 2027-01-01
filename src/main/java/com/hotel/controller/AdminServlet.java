package com.hotel.controller;

import com.hotel.dao.AdminDAO;
import com.hotel.dao.BookingDAO;
import com.hotel.dao.RoomDAO;
import com.hotel.dao.UserDAO;
import com.hotel.model.Admin;
import com.hotel.model.Booking;
import com.hotel.model.Room;
import com.hotel.model.User;
import com.hotel.util.PasswordUtil;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Unified Admin Controller handling authentication, dashboard analytics,
 * room CRUD + availability management, registered users view, and booking management.
 */
public class AdminServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final AdminDAO adminDAO = new AdminDAO();
    private final RoomDAO roomDAO = new RoomDAO();
    private final BookingDAO bookingDAO = new BookingDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = trimParam(request, "action");
        if ("login".equals(action)) {
            if (getLoggedInAdmin(request) != null) {
                response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
            } else {
                request.getRequestDispatcher("/adminLogin.jsp").forward(request, response);
            }
            return;
        }

        if (getLoggedInAdmin(request) == null) {
            HttpSession session = request.getSession(true);
            session.setAttribute("flashError", "Please sign in with an administrator account.");
            response.sendRedirect(request.getContextPath() + "/adminLogin.jsp");
            return;
        }

        if (action.isEmpty() || "dashboard".equals(action)) {
            showDashboard(request, response);
        } else if ("rooms".equals(action)) {
            showManageRooms(request, response);
        } else if ("editRoom".equals(action)) {
            showManageRoomsWithEdit(request, response);
        } else if ("bookings".equals(action)) {
            showManageBookings(request, response);
        } else {
            showDashboard(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = trimParam(request, "action");

        if ("login".equals(action)) {
            handleAdminLogin(request, response);
            return;
        }

        if (getLoggedInAdmin(request) == null) {
            HttpSession session = request.getSession(true);
            session.setAttribute("flashError", "Administrator authentication required.");
            response.sendRedirect(request.getContextPath() + "/adminLogin.jsp");
            return;
        }

        if ("addRoom".equals(action)) {
            handleAddRoom(request, response);
        } else if ("updateRoom".equals(action)) {
            handleUpdateRoom(request, response);
        } else if ("deleteRoom".equals(action)) {
            handleDeleteRoom(request, response);
        } else if ("toggleAvailability".equals(action)) {
            handleToggleAvailability(request, response);
        } else if ("confirmBooking".equals(action)) {
            handleConfirmBooking(request, response);
        } else if ("cancelBooking".equals(action)) {
            handleCancelBooking(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
        }
    }

    private void handleAdminLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = trimParam(request, "email");
        String password = request.getParameter("password");

        if (email.isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("error", "Please enter both administrator email and password.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/adminLogin.jsp").forward(request, response);
            return;
        }

        try {
            Admin admin = adminDAO.findByEmail(email);
            if (admin == null || !PasswordUtil.verifyPassword(password, admin.getPasswordHash())) {
                request.setAttribute("error", "Invalid administrator credentials.");
                request.setAttribute("email", email);
                request.getRequestDispatcher("/adminLogin.jsp").forward(request, response);
                return;
            }

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = request.getSession(true);
            admin.setPasswordHash(null);
            newSession.setAttribute("loggedInAdmin", admin);
            newSession.setMaxInactiveInterval(30 * 60);

            response.sendRedirect(request.getContextPath() + "/admin?action=dashboard");
        } catch (SQLException e) {
            getServletContext().log("Database error during admin login", e);
            request.setAttribute("error", "Unable to connect to the database. Please try again.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/adminLogin.jsp").forward(request, response);
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int totalRooms = roomDAO.countRooms();
            int availableRooms = roomDAO.countAvailableRooms();
            int totalUsers = userDAO.countUsers();
            int totalBookings = bookingDAO.countBookings();
            int pendingBookings = bookingDAO.countBookingsByStatus(Booking.STATUS_PENDING);
            int confirmedBookings = bookingDAO.countBookingsByStatus(Booking.STATUS_CONFIRMED);
            int cancelledBookings = bookingDAO.countBookingsByStatus(Booking.STATUS_CANCELLED);
            BigDecimal totalRevenue = bookingDAO.calculateTotalRevenue();
            List<Booking> recentBookings = bookingDAO.findRecent(6);
            List<User> users = userDAO.findAll();

            request.setAttribute("totalRooms", totalRooms);
            request.setAttribute("availableRooms", availableRooms);
            request.setAttribute("totalUsers", totalUsers);
            request.setAttribute("totalBookings", totalBookings);
            request.setAttribute("pendingBookings", pendingBookings);
            request.setAttribute("confirmedBookings", confirmedBookings);
            request.setAttribute("cancelledBookings", cancelledBookings);
            request.setAttribute("totalRevenue", totalRevenue);
            request.setAttribute("recentBookings", recentBookings);
            request.setAttribute("users", users);
        } catch (SQLException e) {
            getServletContext().log("Database error loading admin dashboard", e);
            request.setAttribute("error", "Failed to load dashboard statistics from MySQL.");
        }
        request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
    }

    private void showManageRooms(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("rooms", roomDAO.findAll());
        } catch (SQLException e) {
            getServletContext().log("Database error loading rooms for admin", e);
            request.setAttribute("error", "Failed to load rooms from database.");
        }
        request.getRequestDispatcher("/manageRooms.jsp").forward(request, response);
    }

    private void showManageRoomsWithEdit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int roomId = parseInt(request.getParameter("roomId"), -1);
        try {
            if (roomId > 0) {
                Room editRoom = roomDAO.findById(roomId);
                request.setAttribute("editRoom", editRoom);
            }
            request.setAttribute("rooms", roomDAO.findAll());
        } catch (SQLException e) {
            getServletContext().log("Database error loading room to edit", e);
            request.setAttribute("error", "Failed to load room details.");
        }
        request.getRequestDispatcher("/manageRooms.jsp").forward(request, response);
    }

    private void showManageBookings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String statusFilter = trimParam(request, "status");
        if (statusFilter.isEmpty()) {
            statusFilter = "ALL";
        }
        try {
            List<Booking> bookings = bookingDAO.findAllByStatus(statusFilter);
            request.setAttribute("bookings", bookings);
            request.setAttribute("statusFilter", statusFilter.toUpperCase());
        } catch (SQLException e) {
            getServletContext().log("Database error loading bookings for admin", e);
            request.setAttribute("error", "Failed to load bookings from database.");
        }
        request.getRequestDispatcher("/manageBookings.jsp").forward(request, response);
    }

    private void handleAddRoom(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Room room = buildRoomFromRequest(request, false);
        String validationError = validateRoom(room);
        if (validationError != null) {
            session.setAttribute("flashError", validationError);
            response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
            return;
        }

        try {
            if (roomDAO.roomNumberExists(room.getRoomNumber(), null)) {
                session.setAttribute("flashError",
                        "Room number '" + room.getRoomNumber() + "' already exists.");
                response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
                return;
            }
            roomDAO.addRoom(room);
            session.setAttribute("flashSuccess",
                    "Room " + room.getRoomNumber() + " (" + room.getRoomName() + ") added successfully.");
        } catch (SQLException e) {
            getServletContext().log("Database error adding room", e);
            session.setAttribute("flashError", "Failed to add room. Please check your input.");
        }
        response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
    }

    private void handleUpdateRoom(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Room room = buildRoomFromRequest(request, true);
        if (room.getId() <= 0) {
            session.setAttribute("flashError", "Invalid room ID.");
            response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
            return;
        }
        String validationError = validateRoom(room);
        if (validationError != null) {
            session.setAttribute("flashError", validationError);
            response.sendRedirect(request.getContextPath() + "/admin?action=editRoom&roomId=" + room.getId());
            return;
        }

        try {
            if (roomDAO.roomNumberExists(room.getRoomNumber(), room.getId())) {
                session.setAttribute("flashError",
                        "Another room already uses number '" + room.getRoomNumber() + "'.");
                response.sendRedirect(request.getContextPath() + "/admin?action=editRoom&roomId=" + room.getId());
                return;
            }
            boolean updated = roomDAO.updateRoom(room);
            if (updated) {
                session.setAttribute("flashSuccess", "Room " + room.getRoomNumber() + " updated successfully.");
            } else {
                session.setAttribute("flashError", "Room not found.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error updating room", e);
            session.setAttribute("flashError", "Failed to update room.");
        }
        response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
    }

    private void handleDeleteRoom(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        int roomId = parseInt(request.getParameter("roomId"), -1);
        if (roomId <= 0) {
            session.setAttribute("flashError", "Invalid room ID.");
            response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
            return;
        }

        try {
            if (roomDAO.hasBookings(roomId)) {
                session.setAttribute("flashError",
                        "Cannot delete this room because it has booking history. Mark it Unavailable instead to preserve records.");
            } else if (roomDAO.deleteRoom(roomId)) {
                session.setAttribute("flashSuccess", "Room deleted successfully.");
            } else {
                session.setAttribute("flashError", "Room not found.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error deleting room", e);
            session.setAttribute("flashError", "Failed to delete room.");
        }
        response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
    }

    private void handleToggleAvailability(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        int roomId = parseInt(request.getParameter("roomId"), -1);
        boolean available = "true".equalsIgnoreCase(request.getParameter("available"))
                || "1".equals(request.getParameter("available"));

        if (roomId <= 0) {
            session.setAttribute("flashError", "Invalid room ID.");
            response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
            return;
        }

        try {
            if (roomDAO.toggleAvailability(roomId, available)) {
                session.setAttribute("flashSuccess",
                        "Room availability updated to " + (available ? "Available" : "Unavailable") + ".");
            } else {
                session.setAttribute("flashError", "Room not found.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error toggling availability", e);
            session.setAttribute("flashError", "Failed to update room availability.");
        }
        response.sendRedirect(request.getContextPath() + "/admin?action=rooms");
    }

    private void handleConfirmBooking(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        int bookingId = parseInt(request.getParameter("bookingId"), -1);
        String redirectTo = resolveBookingReturn(request);

        if (bookingId <= 0) {
            session.setAttribute("flashError", "Invalid booking ID.");
            response.sendRedirect(redirectTo);
            return;
        }

        try {
            boolean confirmed = bookingDAO.canConfirmBooking(bookingId);
            if (confirmed) {
                session.setAttribute("flashSuccess", "Booking #" + bookingId + " confirmed.");
            } else {
                session.setAttribute("flashError",
                        "Could not confirm booking #" + bookingId + " due to a date conflict with another active booking.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error confirming booking", e);
            session.setAttribute("flashError", "Failed to confirm booking.");
        }
        response.sendRedirect(redirectTo);
    }

    private void handleCancelBooking(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        int bookingId = parseInt(request.getParameter("bookingId"), -1);
        String redirectTo = resolveBookingReturn(request);

        if (bookingId <= 0) {
            session.setAttribute("flashError", "Invalid booking ID.");
            response.sendRedirect(redirectTo);
            return;
        }

        try {
            boolean updated = bookingDAO.updateStatusByAdmin(bookingId, Booking.STATUS_CANCELLED);
            if (updated) {
                session.setAttribute("flashSuccess",
                        "Booking #" + bookingId + " cancelled. Room dates are now open.");
            } else {
                session.setAttribute("flashError", "Booking not found.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error cancelling booking", e);
            session.setAttribute("flashError", "Failed to cancel booking.");
        }
        response.sendRedirect(redirectTo);
    }

    private String resolveBookingReturn(HttpServletRequest request) {
        String source = request.getParameter("from");
        if ("dashboard".equalsIgnoreCase(source)) {
            return request.getContextPath() + "/admin?action=dashboard";
        }
        String status = trimParam(request, "statusFilter");
        if (!status.isEmpty() && !"ALL".equalsIgnoreCase(status)) {
            return request.getContextPath() + "/admin?action=bookings&status=" + status;
        }
        return request.getContextPath() + "/admin?action=bookings";
    }

    private Room buildRoomFromRequest(HttpServletRequest request, boolean includeId) {
        Room room = new Room();
        if (includeId) {
            room.setId(parseInt(request.getParameter("roomId"), -1));
        }
        room.setRoomNumber(trimParam(request, "roomNumber"));
        room.setRoomName(trimParam(request, "roomName"));
        room.setCategory(trimParam(request, "category"));
        room.setCapacity(parseInt(request.getParameter("capacity"), 0));
        room.setDescription(trimParam(request, "description"));
        room.setAmenities(trimParam(request, "amenities"));

        String imageUrl = trimParam(request, "imageUrl");
        if (imageUrl.isEmpty()) {
            imageUrl = "images/room-standard.jpg";
        }
        room.setImageUrl(imageUrl);

        String availableParam = request.getParameter("isAvailable");
        room.setAvailable("true".equalsIgnoreCase(availableParam) || "on".equalsIgnoreCase(availableParam) || "1".equals(availableParam));

        try {
            String priceStr = trimParam(request, "pricePerNight");
            room.setPricePerNight(priceStr.isEmpty() ? BigDecimal.ZERO : new BigDecimal(priceStr));
        } catch (NumberFormatException e) {
            room.setPricePerNight(BigDecimal.valueOf(-1));
        }
        return room;
    }

    private String validateRoom(Room room) {
        if (room.getRoomNumber().isEmpty() || room.getRoomNumber().length() > 20) {
            return "Room number is required (max 20 characters).";
        }
        if (room.getRoomName().isEmpty() || room.getRoomName().length() > 100) {
            return "Room name is required (max 100 characters).";
        }
        if (room.getCategory().isEmpty() || room.getCategory().length() > 50) {
            return "Room category is required.";
        }
        if (room.getPricePerNight() == null || room.getPricePerNight().compareTo(BigDecimal.ZERO) <= 0) {
            return "Price per night must be a positive number.";
        }
        if (room.getCapacity() < 1 || room.getCapacity() > 20) {
            return "Guest capacity must be between 1 and 20.";
        }
        return null;
    }

    private Admin getLoggedInAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session != null ? (Admin) session.getAttribute("loggedInAdmin") : null;
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }

    private int parseInt(String val, int fallback) {
        if (val == null || val.isEmpty()) {
            return fallback;
        }
        try {
            return Integer.parseInt(val.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }
}
