<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<nav class="navbar navbar-expand-lg site-navbar sticky-top">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/index.jsp">
            <span class="brand-mark"><i class="bi bi-building"></i></span>
            <span>Grand Horizon</span>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNavbar"
                aria-controls="mainNavbar" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="mainNavbar">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 ms-lg-3 gap-lg-1">
                <li class="nav-item">
                    <a class="nav-link ${param.activePage == 'home' ? 'active' : ''}"
                       href="${pageContext.request.contextPath}/index.jsp">Home</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link ${param.activePage == 'rooms' ? 'active' : ''}"
                       href="${pageContext.request.contextPath}/rooms">Rooms</a>
                </li>
                <c:if test="${not empty sessionScope.loggedInUser}">
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage == 'myBookings' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/myBookings">My Bookings</a>
                    </li>
                </c:if>
            </ul>

            <div class="d-flex align-items-center flex-wrap gap-2">
                <c:choose>
                    <c:when test="${not empty sessionScope.loggedInUser}">
                        <span class="text-secondary small me-1">
                            <i class="bi bi-person-circle text-primary me-1"></i>
                            <c:out value="${sessionScope.loggedInUser.fullName}"/>
                        </span>
                        <form method="post" action="${pageContext.request.contextPath}/logout" class="m-0">
                            <input type="hidden" name="role" value="user">
                            <button type="submit" class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-box-arrow-right me-1"></i>Logout
                            </button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-outline-primary btn-sm px-3">
                            Login
                        </a>
                        <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-primary btn-sm px-3">
                            Register
                        </a>
                    </c:otherwise>
                </c:choose>
                <a href="${pageContext.request.contextPath}/admin?action=dashboard"
                   class="btn btn-light btn-sm border text-secondary ms-lg-1" title="Admin Portal">
                    <i class="bi bi-shield-lock me-1"></i>Admin
                </a>
            </div>
        </div>
    </div>
</nav>
