package com.hotel.controller;

import com.hotel.dao.UserDAO;
import com.hotel.model.User;
import com.hotel.util.PasswordUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Handles new guest account registration with validation and PBKDF2 password hashing.
 */
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN =
            Pattern.compile("^[0-9+\\-\\s()]{7,20}$");

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loggedInUser") != null) {
            response.sendRedirect(request.getContextPath() + "/rooms");
            return;
        }
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String fullName = trimParam(request, "fullName");
        String email = trimParam(request, "email").toLowerCase();
        String phone = trimParam(request, "phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        request.setAttribute("fullName", fullName);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);

        if (fullName.length() < 2 || fullName.length() > 100) {
            forwardError(request, response, "Full name must be between 2 and 100 characters.");
            return;
        }
        if (!EMAIL_PATTERN.matcher(email).matches()) {
            forwardError(request, response, "Please enter a valid email address.");
            return;
        }
        if (!phone.isEmpty() && !PHONE_PATTERN.matcher(phone).matches()) {
            forwardError(request, response, "Please enter a valid phone number.");
            return;
        }
        if (password == null || password.length() < 6) {
            forwardError(request, response, "Password must be at least 6 characters long.");
            return;
        }
        if (!password.equals(confirmPassword)) {
            forwardError(request, response, "Passwords do not match.");
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                forwardError(request, response, "An account with this email already exists. Please sign in.");
                return;
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPhone(phone);
            user.setPasswordHash(PasswordUtil.hashPassword(password));

            int userId = userDAO.registerUser(user);
            if (userId > 0) {
                HttpSession session = request.getSession(true);
                session.setAttribute("flashSuccess", "Account created successfully! Please sign in to book rooms.");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            } else {
                forwardError(request, response, "Could not create your account. Please try again.");
            }
        } catch (SQLException e) {
            getServletContext().log("Database error during registration", e);
            forwardError(request, response, "A database error occurred while creating your account.");
        }
    }

    private void forwardError(HttpServletRequest req, HttpServletResponse resp, String message)
            throws ServletException, IOException {
        req.setAttribute("error", message);
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }
}
