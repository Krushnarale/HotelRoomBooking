package com.hotel.controller;

import com.hotel.dao.BookingDAO;
import com.hotel.dao.BookingDAO.BookingResult;
import com.hotel.dao.RoomDAO;
import com.hotel.model.Booking;
import com.hotel.model.Room;
import com.hotel.model.User;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Handles room reservation form display, transactional booking submission,
 * and viewing guest booking history (/booking and /myBookings).
 */
public class BookingServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final RoomDAO roomDAO = new RoomDAO();
    private final BookingDAO bookingDAO = new BookingDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String servletPath = request.getServletPath();
        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("loggedInUser") : null;

        if ("/myBookings".equals(servletPath)) {
            if (currentUser == null) {
                HttpSession newSession = request.getSession(true);
                newSession.setAttribute("flashError", "Please sign in to view your bookings.");
                response.sendRedirect(request.getContextPath() + "/login.jsp?next=myBookings");
                return;
            }
            loadUserBookings(request, response, currentUser);
            return;
        }

        // /booking GET: load selected room details for booking.jsp
        String roomIdStr = request.getParameter("roomId");
        int roomId = parseInt(roomIdStr, -1);
        if (roomId <= 0) {
            response.sendRedirect(request.getContextPath() + "/rooms");
            return;
        }

        if (currentUser == null) {
            String next = "booking?roomId=" + roomId;
            String ci = request.getParameter("checkIn");
            String co = request.getParameter("checkOut");
            String g = request.getParameter("guests");
            if (ci != null && !ci.isEmpty()) {
                next += "&checkIn=" + ci;
            }
            if (co != null && !co.isEmpty()) {
                next += "&checkOut=" + co;
            }
            if (g != null && !g.isEmpty()) {
                next += "&guests=" + g;
            }
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("flashError", "Please sign in to reserve a room.");
            response.sendRedirect(request.getContextPath() + "/login.jsp?next=" + java.net.URLEncoder.encode(next, "UTF-8"));
            return;
        }

        forwardToBookingPage(request, response, roomId,
                request.getParameter("checkIn"),
                request.getParameter("checkOut"),
                request.getParameter("guests"),
                "");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("loggedInUser") : null;
        if (currentUser == null) {
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("flashError", "Your session expired. Please sign in again.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int roomId = parseInt(request.getParameter("roomId"), -1);
        String checkInStr = trimParam(request, "checkIn");
        String checkOutStr = trimParam(request, "checkOut");
        String guestsStr = trimParam(request, "guests");
        String specialRequests = trimParam(request, "specialRequests");

        if (roomId <= 0) {
            response.sendRedirect(request.getContextPath() + "/rooms");
            return;
        }

        if (specialRequests.length() > 500) {
            request.setAttribute("error", "Special requests must be 500 characters or fewer.");
            forwardToBookingPage(request, response, roomId, checkInStr, checkOutStr, guestsStr, specialRequests);
            return;
        }

        int guests = parseInt(guestsStr, -1);
        if (guests < 1) {
            request.setAttribute("error", "Please select at least 1 guest.");
            forwardToBookingPage(request, response, roomId, checkInStr, checkOutStr, guestsStr, specialRequests);
            return;
        }

        LocalDate checkIn;
        LocalDate checkOut;
        try {
            checkIn = LocalDate.parse(checkInStr);
            checkOut = LocalDate.parse(checkOutStr);
        } catch (DateTimeParseException e) {
            request.setAttribute("error", "Please select valid check-in and check-out dates.");
            forwardToBookingPage(request, response, roomId, checkInStr, checkOutStr, guestsStr, specialRequests);
            return;
        }

        try {
            BookingResult result = bookingDAO.createBookingTransactional(
                    currentUser.getId(), roomId, checkIn, checkOut, guests, specialRequests);
            if (result.isSuccess()) {
                session.setAttribute("flashSuccess",
                        "Reservation #" + result.getBookingId()
                                + " submitted successfully! Status: Pending confirmation.");
                response.sendRedirect(request.getContextPath() + "/myBookings");
            } else {
                request.setAttribute("error", result.getMessage());
                forwardToBookingPage(request, response, roomId, checkInStr, checkOutStr, guestsStr, specialRequests);
            }
        } catch (SQLException e) {
            getServletContext().log("Database error creating booking", e);
            request.setAttribute("error", "Unable to complete your booking right now. Please try again.");
            forwardToBookingPage(request, response, roomId, checkInStr, checkOutStr, guestsStr, specialRequests);
        }
    }

    private void loadUserBookings(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        try {
            List<Booking> bookings = bookingDAO.findByUserId(user.getId());
            request.setAttribute("bookings", bookings);
        } catch (SQLException e) {
            getServletContext().log("Database error loading user bookings", e);
            request.setAttribute("bookings", Collections.emptyList());
            request.setAttribute("error", "Unable to load your booking history right now.");
        }
        request.getRequestDispatcher("/myBookings.jsp").forward(request, response);
    }

    private void forwardToBookingPage(HttpServletRequest request, HttpServletResponse response,
                                      int roomId, String checkIn, String checkOut,
                                      String guests, String specialRequests)
            throws ServletException, IOException {
        try {
            Room room = roomDAO.findById(roomId);
            if (room == null) {
                HttpSession session = request.getSession(true);
                session.setAttribute("flashError", "The requested room was not found.");
                response.sendRedirect(request.getContextPath() + "/rooms");
                return;
            }
            List<Date[]> bookedRanges = bookingDAO.findUpcomingBookedRanges(roomId);
            request.setAttribute("room", room);
            request.setAttribute("bookedRanges", bookedRanges);
            request.setAttribute("checkIn", checkIn != null ? checkIn : "");
            request.setAttribute("checkOut", checkOut != null ? checkOut : "");
            request.setAttribute("guests", guests != null && !guests.isEmpty() ? guests : "1");
            request.setAttribute("specialRequests", specialRequests != null ? specialRequests : "");
            request.getRequestDispatcher("/booking.jsp").forward(request, response);
        } catch (SQLException e) {
            getServletContext().log("Database error loading booking page", e);
            HttpSession session = request.getSession(true);
            session.setAttribute("flashError", "Unable to load room details right now.");
            response.sendRedirect(request.getContextPath() + "/rooms");
        }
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
