<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty sessionScope.loggedInAdmin}">
    <c:redirect url="/adminLogin.jsp"/>
</c:if>
<c:if test="${totalRooms == null}">
    <c:redirect url="/admin?action=dashboard"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | Grand Horizon Hotel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<div class="admin-shell">
    <jsp:include page="/WEB-INF/includes/adminSidebar.jsp">
        <jsp:param name="activePage" value="dashboard"/>
    </jsp:include>

    <main class="admin-main">
        <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 mb-4">
            <div>
                <h1 class="h3 fw-bold mb-1">Dashboard Overview</h1>
                <p class="text-secondary small mb-0">Monitor rooms, customer bookings, and registered guests.</p>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/admin?action=rooms" class="btn btn-primary btn-sm">
                    <i class="bi bi-plus-circle me-1"></i>Add / Edit Rooms
                </a>
                <a href="${pageContext.request.contextPath}/admin?action=bookings" class="btn btn-outline-primary btn-sm">
                    All Bookings
                </a>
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
        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <!-- Summary KPI Cards -->
        <div class="row g-3 mb-4">
            <div class="col-xl-3 col-sm-6">
                <div class="stat-card d-flex justify-content-between align-items-start">
                    <div>
                        <div class="text-secondary small fw-medium mb-1">Total Rooms</div>
                        <div class="stat-value"><c:out value="${totalRooms}"/></div>
                        <div class="small text-success mt-1"><c:out value="${availableRooms}"/> available</div>
                    </div>
                    <span class="stat-icon bg-primary-subtle text-primary"><i class="bi bi-door-open"></i></span>
                </div>
            </div>
            <div class="col-xl-3 col-sm-6">
                <div class="stat-card d-flex justify-content-between align-items-start">
                    <div>
                        <div class="text-secondary small fw-medium mb-1">Total Bookings</div>
                        <div class="stat-value"><c:out value="${totalBookings}"/></div>
                        <div class="small text-warning-emphasis mt-1"><c:out value="${pendingBookings}"/> pending</div>
                    </div>
                    <span class="stat-icon bg-info-subtle text-info-emphasis"><i class="bi bi-calendar2-check"></i></span>
                </div>
            </div>
            <div class="col-xl-3 col-sm-6">
                <div class="stat-card d-flex justify-content-between align-items-start">
                    <div>
                        <div class="text-secondary small fw-medium mb-1">Registered Users</div>
                        <div class="stat-value"><c:out value="${totalUsers}"/></div>
                        <div class="small text-muted mt-1">Guest accounts</div>
                    </div>
                    <span class="stat-icon bg-success-subtle text-success"><i class="bi bi-people"></i></span>
                </div>
            </div>
            <div class="col-xl-3 col-sm-6">
                <div class="stat-card d-flex justify-content-between align-items-start">
                    <div>
                        <div class="text-secondary small fw-medium mb-1">Confirmed Revenue</div>
                        <div class="stat-value">&#8377;<fmt:formatNumber value="${totalRevenue}" maxFractionDigits="0"/></div>
                        <div class="small text-muted mt-1"><c:out value="${confirmedBookings}"/> confirmed &bull; <c:out value="${cancelledBookings}"/> cancelled</div>
                    </div>
                    <span class="stat-icon bg-warning-subtle text-warning-emphasis"><i class="bi bi-currency-rupee"></i></span>
                </div>
            </div>
        </div>

        <!-- Recent Bookings -->
        <div class="table-card mb-4">
            <div class="d-flex justify-content-between align-items-center p-3 border-bottom bg-white">
                <h5 class="fw-bold mb-0">Recent Bookings</h5>
                <a href="${pageContext.request.contextPath}/admin?action=bookings" class="small text-decoration-none fw-medium">
                    Manage All <i class="bi bi-arrow-right"></i>
                </a>
            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Guest</th>
                        <th>Room</th>
                        <th>Dates</th>
                        <th>Total</th>
                        <th>Status</th>
                        <th class="text-end">Quick Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty recentBookings}">
                            <tr><td colspan="7" class="text-center text-secondary py-4">No bookings found yet.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="b" items="${recentBookings}">
                                <tr>
                                    <td class="fw-semibold">#<c:out value="${b.id}"/></td>
                                    <td>
                                        <div class="fw-medium"><c:out value="${b.userName}"/></div>
                                        <div class="small text-muted"><c:out value="${b.userEmail}"/></div>
                                    </td>
                                    <td>
                                        <div class="fw-medium"><c:out value="${b.roomName}"/></div>
                                        <div class="small text-muted">Room <c:out value="${b.roomNumber}"/></div>
                                    </td>
                                    <td class="small">
                                        <c:out value="${b.checkInDate}"/> &rarr; <c:out value="${b.checkOutDate}"/>
                                        <div class="text-muted"><c:out value="${b.nights}"/> night(s), <c:out value="${b.guests}"/> guest(s)</div>
                                    </td>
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
                                                    <input type="hidden" name="from" value="dashboard">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-success btn-sm" title="Confirm Booking">
                                                        <i class="bi bi-check-lg"></i>
                                                    </button>
                                                </form>
                                            </c:if>
                                            <c:if test="${b.status != 'CANCELLED'}">
                                                <form method="post" action="${pageContext.request.contextPath}/admin" class="d-inline"
                                                      data-confirm="Cancel booking #${b.id}?">
                                                    <input type="hidden" name="action" value="cancelBooking">
                                                    <input type="hidden" name="from" value="dashboard">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm" title="Cancel Booking">
                                                        <i class="bi bi-x-lg"></i>
                                                    </button>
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

        <!-- Registered Users Section -->
        <div class="table-card" id="usersSection">
            <div class="d-flex justify-content-between align-items-center p-3 border-bottom bg-white">
                <h5 class="fw-bold mb-0">Registered Users</h5>
                <span class="badge bg-light text-secondary border"><c:out value="${totalUsers}"/> total</span>
            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Phone</th>
                        <th>Registered</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty users}">
                            <tr><td colspan="5" class="text-center text-secondary py-4">No registered users yet.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="u" items="${users}">
                                <tr>
                                    <td class="text-muted">#<c:out value="${u.id}"/></td>
                                    <td class="fw-medium"><c:out value="${u.fullName}"/></td>
                                    <td><c:out value="${u.email}"/></td>
                                    <td class="small text-secondary"><c:out value="${empty u.phone ? '—' : u.phone}"/></td>
                                    <td class="small text-muted"><fmt:formatDate value="${u.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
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
