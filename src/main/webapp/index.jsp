<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Collections, com.hotel.dao.RoomDAO, com.hotel.model.Room" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    List<Room> featuredRooms = Collections.emptyList();
    boolean dbUnavailable = false;
    try {
        RoomDAO roomDAO = new RoomDAO();
        featuredRooms = roomDAO.findFeatured(6);
    } catch (Exception e) {
        dbUnavailable = true;
    }
    request.setAttribute("featuredRooms", featuredRooms);
    request.setAttribute("dbUnavailable", dbUnavailable);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Grand Horizon Hotel | Modern Room Booking</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/includes/navbar.jsp">
    <jsp:param name="activePage" value="home"/>
</jsp:include>

<main>
    <!-- Flash notifications -->
    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="container mt-3">
            <div class="alert alert-success alert-dismissible fade show alert-auto-dismiss mb-0" role="alert">
                <i class="bi bi-check-circle me-2"></i><c:out value="${sessionScope.flashSuccess}"/>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>

    <!-- Hero Banner -->
    <section class="hero-section" style="background-image: url('${pageContext.request.contextPath}/images/hero-hotel.jpg');">
        <div class="hero-overlay"></div>
        <div class="container hero-content">
            <div class="row align-items-center">
                <div class="col-lg-7">
                    <span class="hero-badge mb-3">
                        <i class="bi bi-stars"></i> Comfort Meets Simplicity
                    </span>
                    <h1 class="hero-title mb-3">Find Your Perfect Stay at Grand Horizon</h1>
                    <p class="hero-subtitle mb-4">
                        Discover thoughtfully designed rooms and suites with flexible booking, transparent nightly pricing, and instant availability checking.
                    </p>
                    <div class="d-flex flex-wrap gap-3">
                        <a href="${pageContext.request.contextPath}/rooms" class="btn btn-primary btn-lg px-4">
                            <i class="bi bi-search me-2"></i>Explore Rooms
                        </a>
                        <c:if test="${empty sessionScope.loggedInUser}">
                            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-outline-light btn-lg px-4">
                                Create Account
                            </a>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Quick Availability Search Bar -->
    <div class="container search-card-wrapper">
        <div class="search-card">
            <form action="${pageContext.request.contextPath}/rooms" method="get">
                <div class="row g-3 align-items-end">
                    <div class="col-md-3 col-sm-6">
                        <label for="searchCheckIn" class="form-label">Check-in</label>
                        <input type="date" id="searchCheckIn" name="checkIn" class="form-control">
                    </div>
                    <div class="col-md-3 col-sm-6">
                        <label for="searchCheckOut" class="form-label">Check-out</label>
                        <input type="date" id="searchCheckOut" name="checkOut" class="form-control">
                    </div>
                    <div class="col-md-2 col-sm-6">
                        <label for="searchGuests" class="form-label">Guests</label>
                        <select id="searchGuests" name="guests" class="form-select">
                            <option value="1">1 Guest</option>
                            <option value="2" selected>2 Guests</option>
                            <option value="3">3 Guests</option>
                            <option value="4">4 Guests</option>
                            <option value="5">5+ Guests</option>
                        </select>
                    </div>
                    <div class="col-md-2 col-sm-6">
                        <label for="searchCategory" class="form-label">Category</label>
                        <select id="searchCategory" name="category" class="form-select">
                            <option value="ALL">All Types</option>
                            <option value="Standard">Standard</option>
                            <option value="Deluxe">Deluxe</option>
                            <option value="Executive">Executive</option>
                            <option value="Family">Family</option>
                            <option value="Suite">Suite</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <button type="submit" class="btn btn-primary w-100 py-2">
                            <i class="bi bi-search me-1"></i>Search
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <!-- Why Choose Us -->
    <section class="py-5">
        <div class="container py-2">
            <div class="text-center mb-4">
                <h2 class="section-heading">Why Book With Grand Horizon</h2>
                <p class="text-secondary mb-0">A straightforward, reliable booking experience from search to check-out.</p>
            </div>
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="bi bi-calendar-check"></i></div>
                        <h5 class="fw-semibold">Real-Time Availability</h5>
                        <p class="text-secondary small mb-0">Live date checking prevents overlapping bookings and immediately releases cancelled dates back into inventory.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="bi bi-shield-lock"></i></div>
                        <h5 class="fw-semibold">Transparent Pricing</h5>
                        <p class="text-secondary small mb-0">See the exact nightly rate, number of nights, and total stay cost automatically before you confirm your reservation.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="bi bi-arrow-counterclockwise"></i></div>
                        <h5 class="fw-semibold">Easy Management</h5>
                        <p class="text-secondary small mb-0">View your full reservation history anytime and cancel upcoming bookings directly from your guest dashboard.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Featured Rooms -->
    <section class="py-5 section-grey">
        <div class="container py-2">
            <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-end gap-2 mb-4">
                <div>
                    <h2 class="section-heading mb-1">Featured Rooms &amp; Suites</h2>
                    <p class="text-secondary mb-0">Comfortable spaces crafted for solo travelers, couples, and families.</p>
                </div>
                <a href="${pageContext.request.contextPath}/rooms" class="btn btn-outline-primary btn-sm">
                    View All Rooms <i class="bi bi-arrow-right ms-1"></i>
                </a>
            </div>

            <c:choose>
                <c:when test="${dbUnavailable}">
                    <div class="alert alert-warning">
                        <i class="bi bi-database-exclamation me-2"></i>
                        Could not connect to the MySQL <code>hotel_booking</code> database yet. Start MySQL and import <code>database.sql</code>, then refresh this page.
                    </div>
                </c:when>
                <c:when test="${empty featuredRooms}">
                    <div class="alert alert-info mb-0">No rooms are currently listed. Sign in to the Admin Panel to add rooms.</div>
                </c:when>
                <c:otherwise>
                    <div class="row g-4">
                        <c:forEach var="room" items="${featuredRooms}">
                            <div class="col-lg-4 col-md-6">
                                <div class="room-card">
                                    <div class="room-card-img-wrap">
                                        <img src="${pageContext.request.contextPath}/${room.imageUrl}"
                                             alt="<c:out value='${room.roomName}'/>"
                                             onerror="this.src='${pageContext.request.contextPath}/images/hero-hotel.jpg'">
                                        <span class="room-category-badge"><c:out value="${room.category}"/></span>
                                    </div>
                                    <div class="p-3 d-flex flex-column flex-grow-1">
                                        <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                                            <h5 class="fw-semibold mb-0"><c:out value="${room.roomName}"/></h5>
                                            <span class="badge bg-light text-secondary border">Room <c:out value="${room.roomNumber}"/></span>
                                        </div>
                                        <div class="small text-muted mb-2">
                                            <i class="bi bi-people me-1"></i>Up to <c:out value="${room.capacity}"/> guests
                                        </div>
                                        <p class="text-secondary small mb-3 flex-grow-1">
                                            <c:out value="${room.description}"/>
                                        </p>
                                        <div class="d-flex justify-content-between align-items-center pt-3 border-top">
                                            <div class="room-price">
                                                &#8377;<fmt:formatNumber value="${room.pricePerNight}" minFractionDigits="2" maxFractionDigits="2"/>
                                                <span>/ night</span>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/booking?roomId=${room.id}"
                                               class="btn btn-primary btn-sm px-3">
                                                Book Now
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </section>
</main>

<jsp:include page="/WEB-INF/includes/footer.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
