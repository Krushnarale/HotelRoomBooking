<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty room}">
    <c:redirect url="/rooms"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book <c:out value="${room.roomName}"/> | Grand Horizon Hotel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/includes/navbar.jsp">
    <jsp:param name="activePage" value="rooms"/>
</jsp:include>

<main>
    <section class="page-header-band">
        <div class="container">
            <nav aria-label="breadcrumb" class="small mb-2">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/index.jsp">Home</a></li>
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/rooms">Rooms</a></li>
                    <li class="breadcrumb-item active" aria-current="page"><c:out value="${room.roomName}"/></li>
                </ol>
            </nav>
            <h1 class="h2 fw-bold mb-0">Reserve Your Stay</h1>
        </div>
    </section>

    <div class="container py-4">
        <c:if test="${not empty error}">
            <div class="alert alert-danger"><i class="bi bi-exclamation-circle me-2"></i><c:out value="${error}"/></div>
        </c:if>

        <div class="row g-4">
            <!-- Left Column: Room Details & Booking Form -->
            <div class="col-lg-8">
                <div class="card border rounded-4 overflow-hidden shadow-sm mb-4">
                    <div class="row g-0">
                        <div class="col-md-5">
                            <img src="${pageContext.request.contextPath}/${room.imageUrl}"
                                 alt="<c:out value='${room.roomName}'/>"
                                 class="w-100 h-100" style="object-fit: cover; min-height: 220px;"
                                 onerror="this.src='${pageContext.request.contextPath}/images/hero-hotel.jpg'">
                        </div>
                        <div class="col-md-7">
                            <div class="card-body p-4">
                                <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                    <div>
                                        <span class="badge bg-primary-subtle text-primary mb-2"><c:out value="${room.category}"/></span>
                                        <h4 class="fw-bold mb-0"><c:out value="${room.roomName}"/></h4>
                                    </div>
                                    <span class="badge bg-light text-secondary border">Room <c:out value="${room.roomNumber}"/></span>
                                </div>
                                <p class="text-secondary small mb-3"><c:out value="${room.description}"/></p>
                                <div class="d-flex flex-wrap gap-3 small text-secondary mb-3">
                                    <span><i class="bi bi-people text-primary me-1"></i>Max <c:out value="${room.capacity}"/> guests</span>
                                    <span><i class="bi bi-cash-coin text-primary me-1"></i>&#8377;<fmt:formatNumber value="${room.pricePerNight}" minFractionDigits="2"/> / night</span>
                                </div>
                                <c:if test="${not empty room.amenities}">
                                    <div>
                                        <c:forEach var="item" items="${fn:split(room.amenities, ',')}">
                                            <span class="amenity-chip"><c:out value="${fn:trim(item)}"/></span>
                                        </c:forEach>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Unavailable / Already Reserved Ranges -->
                <c:if test="${not empty bookedRanges}">
                    <div class="alert alert-light border small mb-4">
                        <div class="fw-semibold text-dark mb-1">
                            <i class="bi bi-calendar-x text-primary me-1"></i>Currently Reserved Dates for This Room
                        </div>
                        <div class="d-flex flex-wrap gap-2 mt-2">
                            <c:forEach var="range" items="${bookedRanges}">
                                <span class="badge bg-warning-subtle text-dark border">
                                    <c:out value="${range[0]}"/> &rarr; <c:out value="${range[1]}"/>
                                </span>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>

                <!-- Reservation Form -->
                <div class="card border rounded-4 shadow-sm p-4">
                    <h5 class="fw-bold mb-3">Guest &amp; Stay Details</h5>

                    <c:choose>
                        <c:when test="${!room.available}">
                            <div class="alert alert-secondary mb-0">
                                This room is currently marked unavailable by hotel management. Please <a href="${pageContext.request.contextPath}/rooms">choose another room</a>.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div id="bookingClientError" class="alert alert-danger small d-none"></div>

                            <form id="bookingForm" method="post" action="${pageContext.request.contextPath}/booking"
                                  data-price="${room.pricePerNight}" data-capacity="${room.capacity}">
                                <input type="hidden" name="roomId" value="${room.id}">

                                <div class="row g-3 mb-3">
                                    <div class="col-md-4">
                                        <label for="checkIn" class="form-label fw-medium">Check-in Date</label>
                                        <input type="date" id="checkIn" name="checkIn" class="form-control"
                                               value="<c:out value='${checkIn}'/>" required>
                                    </div>
                                    <div class="col-md-4">
                                        <label for="checkOut" class="form-label fw-medium">Check-out Date</label>
                                        <input type="date" id="checkOut" name="checkOut" class="form-control"
                                               value="<c:out value='${checkOut}'/>" required>
                                    </div>
                                    <div class="col-md-4">
                                        <label for="guests" class="form-label fw-medium">Guests (max ${room.capacity})</label>
                                        <input type="number" id="guests" name="guests" class="form-control"
                                               min="1" max="${room.capacity}" value="<c:out value='${guests}'/>" required>
                                    </div>
                                </div>

                                <div class="mb-4">
                                    <label for="specialRequests" class="form-label fw-medium">
                                        Special Requests <span class="text-muted fw-normal">(Optional)</span>
                                    </label>
                                    <textarea id="specialRequests" name="specialRequests" class="form-control" rows="3"
                                              maxlength="500" placeholder="Early check-in, extra pillows, quiet floor..."><c:out value="${specialRequests}"/></textarea>
                                </div>

                                <div class="d-flex flex-wrap gap-2">
                                    <button type="submit" id="confirmBookingBtn" class="btn btn-primary px-4 py-2">
                                        <i class="bi bi-check2-circle me-1"></i>Confirm Booking
                                    </button>
                                    <a href="${pageContext.request.contextPath}/rooms" class="btn btn-outline-secondary px-4 py-2">
                                        Back to Rooms
                                    </a>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Right Column: Live Price Summary -->
            <div class="col-lg-4">
                <div class="summary-card">
                    <h5 class="fw-bold mb-3">Booking Summary</h5>
                    <div class="d-flex justify-content-between small mb-2">
                        <span class="text-secondary">Room</span>
                        <span class="fw-medium"><c:out value="${room.roomName}"/></span>
                    </div>
                    <div class="d-flex justify-content-between small mb-2">
                        <span class="text-secondary">Guest</span>
                        <span class="fw-medium"><c:out value="${sessionScope.loggedInUser.fullName}"/></span>
                    </div>
                    <div class="d-flex justify-content-between small mb-2">
                        <span class="text-secondary">Nightly Rate</span>
                        <span class="fw-medium">&#8377;<fmt:formatNumber value="${room.pricePerNight}" minFractionDigits="2"/></span>
                    </div>
                    <div class="d-flex justify-content-between small mb-2">
                        <span class="text-secondary">Duration</span>
                        <span class="fw-medium" id="nightsCount">&mdash;</span>
                    </div>
                    <div class="d-flex justify-content-between small mb-3 pb-3 border-bottom">
                        <span class="text-secondary">Calculation</span>
                        <span class="text-muted" id="subtotalText">Select dates</span>
                    </div>

                    <div class="total-price-box d-flex justify-content-between align-items-center mb-3">
                        <span class="fw-semibold text-dark">Total Price</span>
                        <span class="fs-4 fw-bold text-primary" id="totalPrice">&#8377;0.00</span>
                    </div>

                    <ul class="list-unstyled small text-secondary mb-0 d-flex flex-column gap-2">
                        <li><i class="bi bi-shield-check text-success me-2"></i>Protected against double booking</li>
                        <li><i class="bi bi-info-circle text-primary me-2"></i>Final total verified on server</li>
                        <li><i class="bi bi-x-circle text-secondary me-2"></i>Free cancellation from My Bookings</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/includes/footer.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
