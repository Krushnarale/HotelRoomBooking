# Grand Horizon Hotel Room Booking System

A complete Java Full Stack **Hotel Room Booking System** built with **Java Servlets, JSP, JDBC, MySQL, HTML5, CSS3, Bootstrap 5, and JavaScript** — designed for **Apache Tomcat 9** and compatible with **Eclipse IDE** and **XAMPP / MySQL Workbench**.

---

## Features

### Guest Features
- User registration and login with **PBKDF2WithHmacSHA256** salted password hashing
- Secure session-based authentication and logout
- Browse all hotel rooms with real room photos, categories, capacities, and amenities
- Search available rooms by **check-in/check-out dates, guest count, category, keyword, and max price**
- View currently reserved upcoming dates on each room's booking page
- Automatic client-side **nights × nightly rate** price calculator (re-verified server-side with `BigDecimal`)
- Transactional booking creation using `SELECT ... FOR UPDATE` row locking to prevent double bookings
- View booking history (`myBookings.jsp`) and cancel own bookings
- Cancelled bookings immediately release dates back into availability

### Admin Features
- Dedicated admin login portal (`adminLogin.jsp`)
- Dashboard with **Total Rooms, Total Bookings, Registered Users, Pending/Confirmed/Cancelled counts, and Confirmed Revenue**
- Add, edit, and delete rooms (safely blocks deleting rooms with booking history)
- Toggle room availability (**Available / Unavailable**) directly from the rooms table
- View all registered users
- View and filter all bookings by status (`ALL`, `PENDING`, `CONFIRMED`, `CANCELLED`)
- Confirm or cancel customer bookings (re-confirming checks for date conflicts transactionally)

---

## Project Structure

```text
HotelRoomBooking/
├── pom.xml
├── database.sql
├── README.md
└── src/
    └── main/
        ├── java/com/hotel/
        │   ├── model/       (User, Admin, Room, Booking)
        │   ├── dao/         (UserDAO, AdminDAO, RoomDAO, BookingDAO)
        │   ├── controller/  (LoginServlet, RegisterServlet, LogoutServlet,
        │   │                 RoomServlet, BookingServlet, CancelBookingServlet, AdminServlet)
        │   └── util/        (DBConnection, PasswordUtil, HtmlUtil)
        ├── resources/
        │   └── db.properties
        └── webapp/
            ├── css/style.css
            ├── js/app.js
            ├── images/      (hero-hotel.jpg and room photos)
            ├── index.jsp
            ├── login.jsp
            ├── register.jsp
            ├── rooms.jsp
            ├── booking.jsp
            ├── myBookings.jsp
            ├── adminLogin.jsp
            ├── adminDashboard.jsp
            ├── manageRooms.jsp
            ├── manageBookings.jsp
            └── WEB-INF/
                ├── web.xml
                └── includes/ (navbar.jsp, adminSidebar.jsp, footer.jsp)
```

---

## Default Demo Credentials

| Role | Email | Password |
|------|-------|----------|
| **Admin** | `admin@grandhorizon.com` | `Admin@123` |
| **Guest** | `john@example.com` | `User@123` |
| **Guest** | `priya@example.com` | `User@123` |

---

## Setup & Run Instructions

### 1. Import the MySQL Database
1. Start **MySQL** in **XAMPP Control Panel** (or your standalone MySQL Server).
2. Open **phpMyAdmin** (`http://localhost/phpmyadmin`) or **MySQL Workbench**.
3. Import and execute [`database.sql`](database.sql).
   - Creates database `hotel_booking`
   - Creates tables: `users`, `admins`, `rooms`, `bookings`
   - Inserts 1 admin, 2 sample users, 6 sample rooms, and 3 sample bookings

### 2. Configure Database Credentials (if needed)
Edit [`src/main/resources/db.properties`](src/main/resources/db.properties):
```properties
db.url=jdbc:mysql://localhost:3306/hotel_booking?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
db.username=root
db.password=
```
*(Default XAMPP uses `root` with an empty password. You can also override these with environment variables: `HOTEL_DB_URL`, `HOTEL_DB_USER`, `HOTEL_DB_PASSWORD`.)*

### 3. Build the WAR File with Maven
```powershell
mvn clean package
```
This generates `target/HotelRoomBooking.war`.

### 4. Deploy to Apache Tomcat 9
**Option A — Manual Deployment (including XAMPP Tomcat)**
1. Copy `target/HotelRoomBooking.war` to your Tomcat `webapps/` folder (e.g., `C:\xampp\tomcat\webapps\`).
2. Start Tomcat 9 (via `catalina_start.bat` or XAMPP Control Panel).
3. Open in your browser:
   - Website: `http://localhost:8080/HotelRoomBooking/`
   - Admin Portal: `http://localhost:8080/HotelRoomBooking/adminLogin.jsp`

**Option B — Eclipse IDE**
1. Open Eclipse (Enterprise Java / Web Developers edition).
2. Go to **File → Import → Maven → Existing Maven Projects**.
3. Select the `HotelRoomBooking` folder and finish.
4. Configure **Apache Tomcat v9.0** in the **Servers** view.
5. Right-click the project → **Run As → Run on Server**.

---

## Servlet URL Mappings (`WEB-INF/web.xml`)

| URL Pattern | Servlet | Purpose |
|-------------|---------|---------|
| `/login` | `LoginServlet` | Guest authentication |
| `/register` | `RegisterServlet` | New guest registration |
| `/logout` | `LogoutServlet` | Session logout (guest/admin) |
| `/rooms` | `RoomServlet` | Browse & search available rooms |
| `/booking` | `BookingServlet` | Show booking form (`GET`) & submit reservation (`POST`) |
| `/myBookings` | `BookingServlet` | Guest booking history |
| `/cancelBooking` | `CancelBookingServlet` | Guest booking cancellation |
| `/admin` | `AdminServlet` | Admin login, dashboard, room CRUD, availability & booking actions |
