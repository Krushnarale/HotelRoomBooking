package com.hotel.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Manages JDBC connections to the MySQL hotel_booking database.
 * Reads configuration from src/main/resources/db.properties and allows
 * environment variable overrides (HOTEL_DB_URL, HOTEL_DB_USER, HOTEL_DB_PASSWORD).
 */
public class DBConnection {

    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/hotel_booking?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "";
    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";

    private static final String dbUrl;
    private static final String dbUsername;
    private static final String dbPassword;

    static {
        Properties props = new Properties();
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException e) {
            throw new ExceptionInInitializerError("Failed to load db.properties: " + e.getMessage());
        }

        String envUrl = System.getenv("HOTEL_DB_URL");
        String envUser = System.getenv("HOTEL_DB_USER");
        String envPass = System.getenv("HOTEL_DB_PASSWORD");

        dbUrl = isNotBlank(envUrl) ? envUrl : props.getProperty("db.url", DEFAULT_URL).trim();
        dbUsername = isNotBlank(envUser) ? envUser : props.getProperty("db.username", DEFAULT_USER).trim();
        dbPassword = envPass != null ? envPass : props.getProperty("db.password", DEFAULT_PASSWORD);

        String driver = props.getProperty("db.driver", DEFAULT_DRIVER).trim();
        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL JDBC driver not found: " + driver);
        }
    }

    private DBConnection() {
        // Utility class
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(dbUrl, dbUsername, dbPassword);
    }

    private static boolean isNotBlank(String value) {
        return value != null && !value.trim().isEmpty();
    }
}
