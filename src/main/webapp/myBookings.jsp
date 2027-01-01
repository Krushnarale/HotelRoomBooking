<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login.jsp?next=myBookings"/>
</c:if>
<c:if test="${bookings == null}">
    <c:redirect url="/myBookings"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings | Grand Horizon Hotel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/includes/navbar.jsp">
    <jsp:param name="activePage" value="myBookings"/>
</jsp:include>

<main>
    <section class="page-header-band">
        <div class="container d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2">
            <div>
                <h1 class="h2 fw-bold mb-1">My Bookings</h1>
                <p class="text-secondary mb-0">View your upcoming reservations, past stays, and cancel eligible bookings.</p>
            </div>
            <a href="${pageContext.request.contextPath}/rooms" class="btn btn-primary btn-sm px-3">
                <i class="bi bi-plus-circle me-1"></i>Book Another Room
            </a>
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
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-circle me-2"></i><c:out value="${sessionScope.flashError}"/>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="flashError" scope="session"/>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <c:choose>
            <c:when test="${empty bookings}">
                <div class="text-center py-5 bg-light rounded-4 border">
                    <i class="bi bi-calendar2-x fs-1 text-secondary"></i>
                    <h5 class="mt-3 fw-semibold">No bookings yet</h5>
                    <p class="text-secondary small mb-3">You haven't made any room reservations yet. Explore our available rooms to get started.</p>
                    <a href="${pageContext.request.contextPath}/rooms" class="btn btn-primary px-4">Browse Rooms</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-card">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead>
                            <tr>
                                <th>Ref #</th>
                                <th>Room</th>
                                <th>Check-in</th>
                                <th>Check-out</th>
                                <th>Guests / Nights</th>
                                <th>Total</th>
                                <th>Status</th>
                                <th class="text-end">Action</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="b" items="${bookings}">
                                <tr>
                                    <td class="fw-semibold text-primary">#<c:out value="${b.id}"/></td>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <img src="${pageContext.request.contextPath}/${b.roomImageUrl}"
                                                 alt="" class="room-thumb-sm d-none d-sm-block"
                                                 onerror="this.src='${pageContext.request.contextPath}/images/hero-hotel.jpg'">
                                            <div>
                                                <div class="fw-semibold"><c:out value="${b.roomName}"/></div>
                                                <div class="small text-muted">
                                                    Room <c:out value="${b.roomNumber}"/> &bull; <c:out value="${b.roomCategory}"/>
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="small"><c:out value="${b.checkInDate}"/></td>
                                    <td class="small"><c:out value="${b.checkOutDate}"/></td>
                                    <td class="small">
                                        <c:out value="${b.guests}"/> guest(s)<br>
                                        <span class="text-muted"><c:out value="${b.nights}"/> night(s)</span>
                                    </td>
                                    <td class="fw-semibold">
                                        &#8377;<fmt:formatNumber value="${b.totalPrice}" minFractionDigits="2" maxFractionDigits="2"/>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${b.status == 'CONFIRMED'}">
                                                <span class="status-badge status-confirmed">Confirmed</span>
                                            </c:when>
                                            <c:when test="${b.status == 'PENDING'}">
                                                <span class="status-badge status-pending">Pending</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="status-badge status-cancelled">Cancelled</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end">
                                        <c:choose>
                                            <c:when test="${b.cancellable}">
                                                <form method="post" action="${pageContext.request.contextPath}/cancelBooking"
                                                      class="d-inline"
                                                      data-confirm="Cancel booking #${b.id} for ${b.roomName}? These dates will be released immediately.">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm">
                                                        Cancel
                                                    </button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="small text-muted">&mdash;</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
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
