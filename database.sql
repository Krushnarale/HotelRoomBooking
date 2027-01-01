-- =====================================================================
-- Grand Horizon Hotel Room Booking System - MySQL Database Script
-- Database: hotel_booking
-- Compatible with MySQL 5.7+, MySQL 8.x, and MariaDB (XAMPP)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS hotel_booking
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE hotel_booking;

-- Drop tables in dependency order for clean re-import
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS users;

-- ---------------------------------------------------------------------
-- 1. Users (Registered Guests)
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20) DEFAULT '',
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. Admins (Hotel Staff / Administrators)
-- ---------------------------------------------------------------------
CREATE TABLE admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. Rooms (Hotel Room Inventory)
-- ---------------------------------------------------------------------
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL UNIQUE,
    room_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price_per_night DECIMAL(10, 2) NOT NULL,
    capacity INT NOT NULL,
    description TEXT,
    amenities VARCHAR(255) DEFAULT '',
    image_url VARCHAR(255) DEFAULT 'images/room-standard.jpg',
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rooms_price CHECK (price_per_night > 0),
    CONSTRAINT chk_rooms_capacity CHECK (capacity >= 1)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. Bookings (Customer Reservations)
-- ---------------------------------------------------------------------
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    guests INT NOT NULL,
    nights INT NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    status ENUM('PENDING', 'CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    special_requests VARCHAR(500) DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_room FOREIGN KEY (room_id)
        REFERENCES rooms(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_bookings_dates CHECK (check_out_date > check_in_date),
    CONSTRAINT chk_bookings_guests CHECK (guests >= 1),
    CONSTRAINT chk_bookings_nights CHECK (nights >= 1),
    CONSTRAINT chk_bookings_total CHECK (total_price > 0)
) ENGINE=InnoDB;

-- Index to speed up overlapping booking availability queries
CREATE INDEX idx_bookings_room_status_dates
    ON bookings (room_id, status, check_in_date, check_out_date);

-- =====================================================================
-- Seed Data
-- Passwords are hashed using PBKDF2WithHmacSHA256 (65,536 iterations)
--   Admin login: admin@grandhorizon.com / Admin@123
--   Guest login: john@example.com       / User@123
--   Guest login: priya@example.com      / User@123
-- =====================================================================

INSERT INTO admins (full_name, email, password_hash) VALUES
('Hotel Administrator', 'admin@grandhorizon.com',
 '65536:IJYb7mFNkRNBWlgowp1LQQ==:ADWPRAwGhPyQTkrvxUoD8vzVdku4G3LNEGSDGkR1GdQ=');

INSERT INTO users (full_name, email, phone, password_hash) VALUES
('John Carter', 'john@example.com', '+1 555 201 4410',
 '65536:YkhyMC2fktygkOiYE9JRQA==:PlXmgWI723o4HGCiPvMwzUy7ZpuiUeSsBqrJEnCB0vA='),
('Priya Sharma', 'priya@example.com', '+1 555 839 1124',
 '65536:YkhyMC2fktygkOiYE9JRQA==:PlXmgWI723o4HGCiPvMwzUy7ZpuiUeSsBqrJEnCB0vA=');

-- 6 Sample Hotel Rooms across 5 categories
INSERT INTO rooms (room_number, room_name, category, price_per_night, capacity, description, amenities, image_url, is_available) VALUES
('101', 'Standard Single Room', 'Standard', 2499.00, 1,
 'Cozy, sunlit room thoughtfully designed for solo business or weekend travelers, featuring a plush single bed and minimalist workspace.',
 'Free Wi-Fi, Work Desk, Air Conditioning, Smart TV, Coffee Maker',
 'images/room-standard.jpg', TRUE),

('201', 'Deluxe Twin Room', 'Deluxe', 3999.00, 2,
 'Bright city-view room with two crisp queen beds, soft blue accents, and generous storage space—ideal for friends or colleagues.',
 'Free Wi-Fi, Twin Queen Beds, City View, Smart TV, Mini Fridge, Breakfast',
 'images/room-deluxe-twin.jpg', TRUE),

('205', 'Deluxe Queen Room', 'Deluxe', 4499.00, 2,
 'Modern sanctuary featuring a plush queen bed with velvet headboard, comfortable armchair seating, and natural daylight through sheer drapes.',
 'Free Wi-Fi, Queen Bed, Seating Area, Air Conditioning, Room Service, Smart TV',
 'images/room-deluxe-queen.jpg', TRUE),

('302', 'Executive King Room', 'Executive', 6499.00, 3,
 'Spacious corner room with a king bed, floor-to-ceiling skyline views, glass-top executive desk, and a private lounge corner.',
 'Free Wi-Fi, King Bed, Skyline View, Executive Desk, Lounge Sofa, Breakfast Included',
 'images/room-executive.jpg', TRUE),

('401', 'Family Comfort Suite', 'Family', 7999.00, 4,
 'Expansive family suite equipped with two large beds, a relaxed living sofa area, and a sunlit dining nook for effortless family stays.',
 'Free Wi-Fi, Two Large Beds, Sofa Lounge, Dining Nook, Mini Kitchenette, Breakfast',
 'images/room-family.jpg', TRUE),

('501', 'Presidential Pool Suite', 'Suite', 12499.00, 5,
 'Signature luxury suite offering panoramic pool-side architecture, sunlit glass walls, priority concierge service, and unmatched comfort.',
 'Free Wi-Fi, Pool View, Living Lounge, Priority Check-in, Breakfast, Complimentary Spa',
 'images/hero-hotel.jpg', TRUE);

-- Sample Bookings (relative dates so availability stays fresh on any import date)
INSERT INTO bookings (user_id, room_id, check_in_date, check_out_date, guests, nights, total_price, status, special_requests) VALUES
(1, 3, DATE_ADD(CURRENT_DATE, INTERVAL 5 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 8 DAY), 2, 3, 13497.00, 'CONFIRMED', 'High floor if available'),
(2, 4, DATE_ADD(CURRENT_DATE, INTERVAL 10 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 12 DAY), 2, 2, 12998.00, 'PENDING', 'Early check-in around 12 PM'),
(1, 2, DATE_ADD(CURRENT_DATE, INTERVAL 2 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 4 DAY), 2, 2, 7998.00, 'CANCELLED', 'Changed travel plans');
