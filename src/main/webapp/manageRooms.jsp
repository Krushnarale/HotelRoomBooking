<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty sessionScope.loggedInAdmin}">
    <c:redirect url="/adminLogin.jsp"/>
</c:if>
<c:if test="${rooms == null}">
    <c:redirect url="/admin?action=rooms"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Rooms | Grand Horizon Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<div class="admin-shell">
    <jsp:include page="/WEB-INF/includes/adminSidebar.jsp">
        <jsp:param name="activePage" value="rooms"/>
    </jsp:include>

    <main class="admin-main">
        <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 mb-4">
            <div>
                <h1 class="h3 fw-bold mb-1">Manage Rooms</h1>
                <p class="text-secondary small mb-0">Add new rooms, update details and prices, toggle availability, or remove unused rooms.</p>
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

        <!-- Add / Edit Room Form -->
        <div class="card border rounded-4 shadow-sm p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="fw-bold mb-0">
                    <c:choose>
                        <c:when test="${not empty editRoom}">
                            <i class="bi bi-pencil-square text-primary me-2"></i>Edit Room #<c:out value="${editRoom.roomNumber}"/>
                        </c:when>
                        <c:otherwise>
                            <i class="bi bi-plus-circle text-primary me-2"></i>Add New Room
                        </c:otherwise>
                    </c:choose>
                </h5>
                <c:if test="${not empty editRoom}">
                    <a href="${pageContext.request.contextPath}/admin?action=rooms" class="btn btn-outline-secondary btn-sm">
                        Cancel Edit
                    </a>
                </c:if>
            </div>

            <form method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="action" value="${not empty editRoom ? 'updateRoom' : 'addRoom'}">
                <c:if test="${not empty editRoom}">
                    <input type="hidden" name="roomId" value="${editRoom.id}">
                </c:if>

                <div class="row g-3">
                    <div class="col-md-2 col-sm-6">
                        <label for="roomNumber" class="form-label fw-medium small">Room Number</label>
                        <input type="text" id="roomNumber" name="roomNumber" class="form-control"
                               value="<c:out value='${editRoom.roomNumber}'/>" placeholder="e.g. 305" required maxlength="20">
                    </div>
                    <div class="col-md-4 col-sm-6">
                        <label for="roomName" class="form-label fw-medium small">Room Name</label>
                        <input type="text" id="roomName" name="roomName" class="form-control"
                               value="<c:out value='${editRoom.roomName}'/>" placeholder="Deluxe Ocean View" required maxlength="100">
                    </div>
                    <div class="col-md-2 col-sm-4">
                        <label for="category" class="form-label fw-medium small">Category</label>
                        <select id="category" name="category" class="form-select" required>
                            <option value="Standard" ${editRoom.category == 'Standard' ? 'selected' : ''}>Standard</option>
                            <option value="Deluxe" ${editRoom.category == 'Deluxe' ? 'selected' : ''}>Deluxe</option>
                            <option value="Executive" ${editRoom.category == 'Executive' ? 'selected' : ''}>Executive</option>
                            <option value="Family" ${editRoom.category == 'Family' ? 'selected' : ''}>Family</option>
                            <option value="Suite" ${editRoom.category == 'Suite' ? 'selected' : ''}>Suite</option>
                        </select>
                    </div>
                    <div class="col-md-2 col-sm-4">
                        <label for="pricePerNight" class="form-label fw-medium small">Price / Night (&#8377;)</label>
                        <input type="number" id="pricePerNight" name="pricePerNight" class="form-control"
                               step="0.01" min="1" value="<c:out value='${editRoom.pricePerNight}'/>" placeholder="3999.00" required>
                    </div>
                    <div class="col-md-2 col-sm-4">
                        <label for="capacity" class="form-label fw-medium small">Max Guests</label>
                        <input type="number" id="capacity" name="capacity" class="form-control"
                               min="1" max="20" value="<c:out value='${empty editRoom ? 2 : editRoom.capacity}'/>" required>
                    </div>

                    <div class="col-md-4">
                        <label for="imageUrl" class="form-label fw-medium small">Room Image</label>
                        <select id="imageUrl" name="imageUrl" class="form-select">
                            <option value="images/room-standard.jpg" ${editRoom.imageUrl == 'images/room-standard.jpg' ? 'selected' : ''}>Standard Room Photo</option>
                            <option value="images/room-deluxe-twin.jpg" ${editRoom.imageUrl == 'images/room-deluxe-twin.jpg' ? 'selected' : ''}>Deluxe Twin Photo</option>
                            <option value="images/room-deluxe-queen.jpg" ${editRoom.imageUrl == 'images/room-deluxe-queen.jpg' ? 'selected' : ''}>Deluxe Queen Photo</option>
                            <option value="images/room-executive.jpg" ${editRoom.imageUrl == 'images/room-executive.jpg' ? 'selected' : ''}>Executive King Photo</option>
                            <option value="images/room-family.jpg" ${editRoom.imageUrl == 'images/room-family.jpg' ? 'selected' : ''}>Family Suite Photo</option>
                            <option value="images/hero-hotel.jpg" ${editRoom.imageUrl == 'images/hero-hotel.jpg' ? 'selected' : ''}>Pool Suite Photo</option>
                        </select>
                    </div>
                    <div class="col-md-5">
                        <label for="amenities" class="form-label fw-medium small">Amenities (comma-separated)</label>
                        <input type="text" id="amenities" name="amenities" class="form-control"
                               value="<c:out value='${editRoom.amenities}'/>" placeholder="Free Wi-Fi, Smart TV, Air Conditioning, Breakfast">
                    </div>
                    <div class="col-md-3 d-flex align-items-end pb-1">
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" id="isAvailable" name="isAvailable" value="true"
                                   ${empty editRoom || editRoom.available ? 'checked' : ''}>
                            <label class="form-check-label fw-medium small" for="isAvailable">Available for Booking</label>
                        </div>
                    </div>

                    <div class="col-12">
                        <label for="description" class="form-label fw-medium small">Description</label>
                        <textarea id="description" name="description" class="form-control" rows="2"
                                  placeholder="Highlight room size, bed type, view, and key comforts..."><c:out value="${editRoom.description}"/></textarea>
                    </div>

                    <div class="col-12">
                        <button type="submit" class="btn btn-primary px-4">
                            <i class="bi bi-save me-1"></i>${not empty editRoom ? 'Update Room' : 'Add Room'}
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Rooms Inventory Table -->
        <div class="table-card">
            <div class="p-3 border-bottom bg-white d-flex justify-content-between align-items-center">
                <h5 class="fw-bold mb-0">All Hotel Rooms</h5>
            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th>Room</th>
                        <th>Category</th>
                        <th>Rate / Night</th>
                        <th>Capacity</th>
                        <th>Availability</th>
                        <th class="text-end">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty rooms}">
                            <tr><td colspan="6" class="text-center py-4 text-secondary">No rooms added yet.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="r" items="${rooms}">
                                <tr>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <img src="${pageContext.request.contextPath}/${r.imageUrl}"
                                                 alt="" class="room-thumb-sm"
                                                 onerror="this.src='${pageContext.request.contextPath}/images/hero-hotel.jpg'">
                                            <div>
                                                <div class="fw-semibold"><c:out value="${r.roomName}"/></div>
                                                <div class="small text-muted">Room #<c:out value="${r.roomNumber}"/></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td><span class="badge bg-light text-dark border"><c:out value="${r.category}"/></span></td>
                                    <td class="fw-semibold">&#8377;<fmt:formatNumber value="${r.pricePerNight}" minFractionDigits="2"/></td>
                                    <td class="small"><c:out value="${r.capacity}"/> guests</td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/admin" class="d-inline">
                                            <input type="hidden" name="action" value="toggleAvailability">
                                            <input type="hidden" name="roomId" value="${r.id}">
                                            <input type="hidden" name="available" value="${!r.available}">
                                            <button type="submit"
                                                    class="btn btn-sm ${r.available ? 'btn-success' : 'btn-secondary'} rounded-pill px-3"
                                                    title="Click to toggle availability">
                                                ${r.available ? 'Available' : 'Unavailable'}
                                            </button>
                                        </form>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-inline-flex gap-1">
                                            <a href="${pageContext.request.contextPath}/admin?action=editRoom&roomId=${r.id}"
                                               class="btn btn-outline-primary btn-sm" title="Edit Room">
                                                <i class="bi bi-pencil"></i>
                                            </a>
                                            <form method="post" action="${pageContext.request.contextPath}/admin" class="d-inline"
                                                  data-confirm="Delete room #${r.roomNumber} (${r.roomName})? Rooms with existing bookings cannot be deleted.">
                                                <input type="hidden" name="action" value="deleteRoom">
                                                <input type="hidden" name="roomId" value="${r.id}">
                                                <button type="submit" class="btn btn-outline-danger btn-sm" title="Delete Room">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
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
