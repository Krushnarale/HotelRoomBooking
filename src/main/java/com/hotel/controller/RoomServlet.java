package com.hotel.controller;

import com.hotel.dao.RoomDAO;
import com.hotel.model.Room;
import java.io.IOException;
import java.math.BigDecimal;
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

/**
 * Handles room browsing and availability search with optional date, guest, category, and price filters.
 */
public class RoomServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final RoomDAO roomDAO = new RoomDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String keyword = trimParam(request, "keyword");
        String category = trimParam(request, "category");
        String checkInStr = trimParam(request, "checkIn");
        String checkOutStr = trimParam(request, "checkOut");
        String guestsStr = trimParam(request, "guests");
        String maxPriceStr = trimParam(request, "maxPrice");

        Integer guests = parsePositiveInt(guestsStr);
        BigDecimal maxPrice = parsePositiveDecimal(maxPriceStr);
        Date checkIn = null;
        Date checkOut = null;
        String dateError = null;
        boolean hasDateFilter = !checkInStr.isEmpty() || !checkOutStr.isEmpty();

        if (hasDateFilter) {
            if (checkInStr.isEmpty() || checkOutStr.isEmpty()) {
                dateError = "Please select both check-in and check-out dates to check availability.";
            } else {
                try {
                    LocalDate ci = LocalDate.parse(checkInStr);
                    LocalDate co = LocalDate.parse(checkOutStr);
                    if (ci.isBefore(LocalDate.now())) {
                        dateError = "Check-in date must be today or a future date.";
                    } else if (!co.isAfter(ci)) {
                        dateError = "Check-out date must be after the check-in date.";
                    } else {
                        checkIn = Date.valueOf(ci);
                        checkOut = Date.valueOf(co);
                    }
                } catch (DateTimeParseException e) {
                    dateError = "Invalid date format. Please use the date picker.";
                }
            }
        }

        try {
            List<String> categories = roomDAO.findAllCategories();
            List<Room> rooms;
            if (dateError != null) {
                rooms = roomDAO.searchAvailableRooms(keyword, category, guests, maxPrice, null, null, false);
                request.setAttribute("error", dateError);
            } else {
                boolean anyFilter = !keyword.isEmpty()
                        || (!category.isEmpty() && !"ALL".equalsIgnoreCase(category))
                        || guests != null
                        || maxPrice != null
                        || (checkIn != null && checkOut != null);
                if (anyFilter) {
                    rooms = roomDAO.searchAvailableRooms(
                            keyword, category, guests, maxPrice, checkIn, checkOut, checkIn != null);
                } else {
                    rooms = roomDAO.findAll();
                }
            }

            request.setAttribute("rooms", rooms);
            request.setAttribute("categories", categories);
        } catch (SQLException e) {
            getServletContext().log("Database error loading rooms", e);
            request.setAttribute("rooms", Collections.emptyList());
            request.setAttribute("categories", Collections.emptyList());
            request.setAttribute("error", "Unable to load rooms from the database. Please check MySQL connection.");
        }

        request.setAttribute("keyword", keyword);
        request.setAttribute("selectedCategory", category);
        request.setAttribute("checkIn", checkInStr);
        request.setAttribute("checkOut", checkOutStr);
        request.setAttribute("guests", guestsStr);
        request.setAttribute("maxPrice", maxPriceStr);

        request.getRequestDispatcher("/rooms.jsp").forward(request, response);
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }

    private Integer parsePositiveInt(String val) {
        if (val == null || val.isEmpty()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(val);
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private BigDecimal parsePositiveDecimal(String val) {
        if (val == null || val.isEmpty()) {
            return null;
        }
        try {
            BigDecimal parsed = new BigDecimal(val);
            return parsed.compareTo(BigDecimal.ZERO) > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
