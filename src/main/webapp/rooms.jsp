<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${rooms == null}">
    <c:redirect url="/rooms"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rooms &amp; Availability | Grand Horizon Hotel</title>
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
            <h1 class="h2 fw-bold mb-1">Our Rooms &amp; Suites</h1>
            <p class="text-secondary mb-0">Filter by dates, guest capacity, category, or nightly rate to find an available room.</p>
        </div>
    </section>

    <div class="container py-4">
        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success alert-dismissible fade show alert-auto-dismiss" role="alert">
                <i class="bi bi-check-circle me-2"></i><c:out value="${sessionScope.flashSuccess}"/>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashError}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle me-2"></i><c:out value="${sessionScope.flashError}"/>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="flashError" scope="session"/>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-danger"><i class="bi bi-exclamation-circle me-2"></i><c:out value="${error}"/></div>
        </c:if>

        <!-- Search & Filter Form -->
        <div class="search-card mb-4">
            <form method="get" action="${pageContext.request.contextPath}/rooms">
                <div class="row g-3 align-items-end">
                    <div class="col-lg-3 col-md-6">
                        <label for="keyword" class="form-label">Search</label>
                        <input type="text" id="keyword" name="keyword" class="form-control"
                               value="<c:out value='${keyword}'/>" placeholder="Room name or amenity...">
                    </div>
                    <div class="col-lg-2 col-md-3 col-sm-6">
                        <label for="searchCheckIn" class="form-label">Check-in</label>
                        <input type="date" id="searchCheckIn" name="checkIn" class="form-control"
                               value="<c:out value='${checkIn}'/>">
                    </div>
                    <div class="col-lg-2 col-md-3 col-sm-6">
                        <label for="searchCheckOut" class="form-label">Check-out</label>
                        <input type="date" id="searchCheckOut" name="checkOut" class="form-control"
                               value="<c:out value='${checkOut}'/>">
                    </div>
                    <div class="col-lg-1 col-md-3 col-sm-4">
                        <label for="guests" class="form-label">Guests</label>
                        <input type="number" id="guests" name="guests" class="form-control"
                               min="1" max="20" value="<c:out value='${guests}'/>" placeholder="Any">
                    </div>
                    <div class="col-lg-2 col-md-4 col-sm-4">
                        <label for="category" class="form-label">Category</label>
                        <select id="category" name="category" class="form-select">
                            <option value="ALL">All Categories</option>
                            <c:forEach var="cat" items="${categories}">
                                <option value="<c:out value='${cat}'/>" ${selectedCategory == cat ? 'selected' : ''}>
                                    <c:out value="${cat}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-lg-1 col-md-2 col-sm-4">
                        <label for="maxPrice" class="form-label">Max &#8377;</label>
                        <input type="number" id="maxPrice" name="maxPrice" class="form-control"
                               min="1" step="1" value="<c:out value='${maxPrice}'/>" placeholder="Any">
                    </div>
                    <div class="col-lg-1 col-md-3 d-grid">
                        <button type="submit" class="btn btn-primary" title="Search Rooms">
                            <i class="bi bi-search"></i>
                        </button>
                    </div>
                </div>
                <div class="d-flex justify-content-between align-items-center mt-3 pt-2 border-top small">
                    <span class="text-secondary">
                        Showing <strong><c:out value="${fn:length(rooms)}"/></strong> room(s)
                        <c:if test="${not empty checkIn and not empty checkOut}">
                            available from <strong><c:out value="${checkIn}"/></strong> to <strong><c:out value="${checkOut}"/></strong>
                        </c:if>
                    </span>
                    <a href="${pageContext.request.contextPath}/rooms" class="text-decoration-none">Clear Filters</a>
                </div>
            </form>
        </div>

        <!-- Room Grid -->
        <c:choose>
            <c:when test="${empty rooms}">
                <div class="text-center py-5 bg-light rounded-4 border">
                    <i class="bi bi-search fs-1 text-secondary"></i>
                    <h5 class="mt-3 fw-semibold">No matching rooms found</h5>
                    <p class="text-secondary small mb-3">Try adjusting your dates, guest count, or price filter.</p>
                    <a href="${pageContext.request.contextPath}/rooms" class="btn btn-outline-primary btn-sm">Reset Filters</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-4">
                    <c:forEach var="room" items="${rooms}">
                        <div class="col-lg-4 col-md-6">
                            <div class="room-card">
                                <div class="room-card-img-wrap">
                                    <img src="${pageContext.request.contextPath}/${room.imageUrl}"
                                         alt="<c:out value='${room.roomName}'/>"
                                         onerror="this.src='${pageContext.request.contextPath}/images/hero-hotel.jpg'">
                                    <span class="room-category-badge"><c:out value="${room.category}"/></span>
                                    <c:choose>
                                        <c:when test="${room.available}">
                                            <span class="room-availability-badge bg-success text-white">Available</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="room-availability-badge bg-secondary text-white">Unavailable</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="p-3 d-flex flex-column flex-grow-1">
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                                        <h5 class="fw-semibold mb-0"><c:out value="${room.roomName}"/></h5>
                                        <span class="badge bg-light text-secondary border">#<c:out value="${room.roomNumber}"/></span>
                                    </div>
                                    <div class="small text-muted mb-2">
                                        <i class="bi bi-people me-1"></i>Max <c:out value="${room.capacity}"/> guests
                                    </div>
                                    <p class="text-secondary small mb-2"><c:out value="${room.description}"/></p>

                                    <c:if test="${not empty room.amenities}">
                                        <div class="mb-3 flex-grow-1">
                                            <c:forEach var="item" items="${fn:split(room.amenities, ',')}">
                                                <span class="amenity-chip"><c:out value="${fn:trim(item)}"/></span>
                                            </c:forEach>
                                        </div>
                                    </c:if>

                                    <div class="d-flex justify-content-between align-items-center pt-3 border-top mt-auto">
                                        <div class="room-price">
                                            &#8377;<fmt:formatNumber value="${room.pricePerNight}" minFractionDigits="2" maxFractionDigits="2"/>
                                            <span>/ night</span>
                                        </div>
                                        <c:choose>
                                            <c:when test="${room.available}">
                                                <c:url var="bookUrl" value="/booking">
                                                    <c:param name="roomId" value="${room.id}"/>
                                                    <c:if test="${not empty checkIn}"><c:param name="checkIn" value="${checkIn}"/></c:if>
                                                    <c:if test="${not empty checkOut}"><c:param name="checkOut" value="${checkOut}"/></c:if>
                                                    <c:if test="${not empty guests}"><c:param name="guests" value="${guests}"/></c:if>
                                                </c:url>
                                                <a href="${bookUrl}" class="btn btn-primary btn-sm px-3">Book Room</a>
                                            </c:when>
                                            <c:otherwise>
                                                <button type="button" class="btn btn-secondary btn-sm px-3" disabled>Unavailable</button>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<jsp:include page="/WEB-INF/includes/footer.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
