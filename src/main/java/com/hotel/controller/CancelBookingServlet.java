package com.hotel.controller;

import com.hotel.dao.BookingDAO;
import com.hotel.model.User;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Allows authenticated guests to cancel their own bookings.
 * Cancelled bookings immediately free up room availability for the dates.
 */
public class CancelBookingServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final BookingDAO bookingDAO = new BookingDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("loggedInUser") : null;
        if (currentUser == null) {
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("flashError", "Please sign in to manage your bookings.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String idStr = request.getParameter("bookingId");
        int bookingId;
        try {
            bookingId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Invalid booking reference.");
            response.sendRedirect(request.getContextPath() + "/myBookings");
            return;
        }

        try {
            boolean cancelled = bookingDAO.cancelByUser(bookingId, currentUser.getId());
            if (cancelled) {
                session.setAttribute("flashSuccess",
                        "Booking #" + bookingId + " has been cancelled. The room dates are now available again.");
            } else {
                session.setAttribute("flashError",
                        "Unable to cancel booking #" + bookingId + ". It may already be cancelled or not belong to your account.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error cancelling booking", e);
            session.setAttribute("flashError", "A database error occurred while cancelling the booking.");
        }

        response.sendRedirect(request.getContextPath() + "/myBookings");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Enforce POST for state-changing cancellations
        response.sendRedirect(request.getContextPath() + "/myBookings");
    }
}
