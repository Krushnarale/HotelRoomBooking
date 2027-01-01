package com.hotel.controller;

import com.hotel.dao.UserDAO;
import com.hotel.model.User;
import com.hotel.util.PasswordUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Handles guest login requests (GET shows login.jsp, POST authenticates).
 */
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loggedInUser") != null) {
            response.sendRedirect(request.getContextPath() + "/rooms");
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String email = trimParam(request, "email");
        String password = request.getParameter("password");
        String next = trimParam(request, "next");

        if (email.isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("error", "Please enter both your email address and password.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        try {
            User user = userDAO.findByEmail(email);
            if (user == null || !PasswordUtil.verifyPassword(password, user.getPasswordHash())) {
                request.setAttribute("error", "Invalid email or password. Please try again.");
                request.setAttribute("email", email);
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // Prevent session fixation by creating a fresh session on login
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = request.getSession(true);
            user.setPasswordHash(null); // Do not store hash in session
            newSession.setAttribute("loggedInUser", user);
            newSession.setMaxInactiveInterval(30 * 60);

            String target = resolveSafeRedirect(request.getContextPath(), next);
            response.sendRedirect(target);
        } catch (SQLException e) {
            getServletContext().log("Database error during user login", e);
            request.setAttribute("error", "Unable to sign in right now. Please ensure the database is running and try again.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private String resolveSafeRedirect(String contextPath, String next) {
        if (next != null && !next.isEmpty()
                && !next.contains("://")
                && !next.startsWith("//")
                && !next.contains("\\")) {
            if (next.startsWith("/")) {
                return contextPath + next;
            }
            return contextPath + "/" + next;
        }
        return contextPath + "/rooms";
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }
}
