<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<aside class="admin-sidebar">
    <a class="admin-brand" href="${pageContext.request.contextPath}/admin?action=dashboard">
        <span class="brand-mark"><i class="bi bi-building"></i></span>
        <span>Grand Horizon<br><small class="fw-normal text-secondary" style="font-size: 0.7rem;">Admin Panel</small></span>
    </a>

    <nav class="nav flex-column flex-grow-1">
        <a class="nav-link ${param.activePage == 'dashboard' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin?action=dashboard">
            <i class="bi bi-speedometer2"></i> Dashboard
        </a>
        <a class="nav-link ${param.activePage == 'rooms' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin?action=rooms">
            <i class="bi bi-door-open"></i> Manage Rooms
        </a>
        <a class="nav-link ${param.activePage == 'bookings' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin?action=bookings">
            <i class="bi bi-calendar2-check"></i> Manage Bookings
        </a>
        <a class="nav-link" href="${pageContext.request.contextPath}/admin?action=dashboard#usersSection">
            <i class="bi bi-people"></i> Registered Users
        </a>
        <hr class="border-secondary opacity-25 my-3">
        <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp">
            <i class="bi bi-globe"></i> View Website
        </a>
    </nav>

    <div class="pt-3 border-top border-secondary border-opacity-25">
        <div class="small text-light mb-2 px-2">
            <i class="bi bi-shield-check text-primary me-1"></i>
            <c:out value="${sessionScope.loggedInAdmin.fullName}"/>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/logout">
            <input type="hidden" name="role" value="admin">
            <button type="submit" class="btn btn-outline-light btn-sm w-100">
                <i class="bi bi-box-arrow-right me-1"></i>Sign Out
            </button>
        </form>
    </div>
</aside>
