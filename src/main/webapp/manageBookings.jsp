<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty sessionScope.loggedInAdmin}">
    <c:redirect url="/adminLogin.jsp"/>
</c:if>
<c:if test="${bookings == null}">
    <c:redirect url="/admin?action=bookings"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Bookings | Grand Horizon Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<div class="admin-shell">
    <jsp:include page="/WEB-INF/includes/adminSidebar.jsp">
        <jsp:param name="activePage" value="bookings"/>
    </jsp:include>

    <main class="admin-main">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="h3 fw-bold mb-1">Manage Bookings</h1>
                <p class="text-secondary small mb-0">Review all customer reservations, confirm pending requests, or cancel bookings.</p>
            </div>
            <div class="btn-group btn-group-sm" role="group" aria-label="Filter bookings">
                <a href="${pageContext.request.contextPath}/admin?action=bookings&status=ALL"
                   class="btn ${statusFilter == 'ALL' ? 'btn-primary' : 'btn-outline-primary'}">All</a>
                <a href="${pageContext.request.contextPath}/admin?action=bookings&status=PENDING"
                   class="btn ${statusFilter == 'PENDING' ? 'btn-primary' : 'btn-outline-primary'}">Pending</a>
                <a href="${pageContext.request.contextPath}/admin?action=bookings&status=CONFIRMED"
                   class="btn ${statusFilter == 'CONFIRMED' ? 'btn-primary' : 'btn-outline-primary'}">Confirmed</a>
                <a href="${pageContext.request.contextPath}/admin?action=bookings&status=CANCELLED"
                   class="btn ${statusFilter == 'CANCELLED' ? 'btn-primary' : 'btn-outline-primary'}">Cancelled</a>
            </div>
        </div>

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

        <div class="table-card">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th>Ref</th>
                        <th>Customer</th>
                        <th>Room</th>
                        <th>Stay Dates</th>
                        <th>Guests</th>
                        <th>Total</th>
                        <th>Status</th>
                        <th class="text-end">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty bookings}">
                            <tr><td colspan="8" class="text-center py-4 text-secondary">No bookings match this filter.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="b" items="${bookings}">
                                <tr>
                                    <td class="fw-semibold text-primary">#<c:out value="${b.id}"/></td>
                                    <td>
                                        <div class="fw-medium"><c:out value="${b.userName}"/></div>
                                        <div class="small text-muted"><c:out value="${b.userEmail}"/></div>
                                        <c:if test="${not empty b.userPhone}">
                                            <div class="small text-muted"><c:out value="${b.userPhone}"/></div>
                                        </c:if>
                                    </td>
                                    <td>
                                        <div class="fw-medium"><c:out value="${b.roomName}"/></div>
                                        <div class="small text-muted">Room #<c:out value="${b.roomNumber}"/> &bull; <c:out value="${b.roomCategory}"/></div>
                                        <c:if test="${not empty b.specialRequests}">
                                            <div class="small text-info-emphasis mt-1" title="Special Requests">
                                                <i class="bi bi-chat-left-text me-1"></i><c:out value="${b.specialRequests}"/>
                                            </div>
                                        </c:if>
                                    </td>
                                    <td class="small">
                                        <div><c:out value="${b.checkInDate}"/> &rarr; <c:out value="${b.checkOutDate}"/></div>
                                        <div class="text-muted"><c:out value="${b.nights}"/> night(s)</div>
                                    </td>
                                    <td class="small"><c:out value="${b.guests}"/></td>
                                    <td class="fw-semibold">&#8377;<fmt:formatNumber value="${b.totalPrice}" minFractionDigits="2"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${b.status == 'CONFIRMED'}"><span class="status-badge status-confirmed">Confirmed</span></c:when>
                                            <c:when test="${b.status == 'PENDING'}"><span class="status-badge status-pending">Pending</span></c:when>
                                            <c:otherwise><span class="status-badge status-cancelled">Cancelled</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-inline-flex gap-1">
                                            <c:if test="${b.status != 'CONFIRMED'}">
                                                <form method="post" action="${pageContext.request.contextPath}/admin" class="d-inline">
                                                    <input type="hidden" name="action" value="confirmBooking">
                                                    <input type="hidden" name="statusFilter" value="<c:out value='${statusFilter}'/>">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-success btn-sm">Confirm</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${b.status != 'CANCELLED'}">
                                                <form method="post" action="${pageContext.request.contextPath}/admin" class="d-inline"
                                                      data-confirm="Cancel booking #${b.id}?">
                                                    <input type="hidden" name="action" value="cancelBooking">
                                                    <input type="hidden" name="statusFilter" value="<c:out value='${statusFilter}'/>">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm">Cancel</button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
