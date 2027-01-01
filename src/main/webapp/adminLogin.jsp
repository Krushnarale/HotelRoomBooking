<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login | Grand Horizon Hotel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/includes/navbar.jsp"/>

<main class="auth-wrapper">
    <div class="container">
        <div class="auth-card auth-card-admin">
            <div class="text-center mb-4">
                <div class="feature-icon mx-auto mb-3"><i class="bi bi-shield-lock"></i></div>
                <h3 class="fw-bold mb-1">Admin Portal</h3>
                <p class="text-secondary small mb-0">Authorized hotel staff sign-in.</p>
            </div>

            <c:if test="${not empty sessionScope.flashSuccess}">
                <div class="alert alert-success small"><c:out value="${sessionScope.flashSuccess}"/></div>
                <c:remove var="flashSuccess" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.flashError}">
                <div class="alert alert-warning small"><c:out value="${sessionScope.flashError}"/></div>
                <c:remove var="flashError" scope="session"/>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-danger small"><i class="bi bi-x-circle me-1"></i><c:out value="${error}"/></div>
            </c:if>

            <form method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="action" value="login">

                <div class="mb-3">
                    <label for="email" class="form-label fw-medium">Admin Email</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light"><i class="bi bi-person-badge text-secondary"></i></span>
                        <input type="email" class="form-control" id="email" name="email"
                               value="<c:out value='${email}'/>" placeholder="admin@grandhorizon.com" required autofocus>
                    </div>
                </div>

                <div class="mb-4">
                    <label for="password" class="form-label fw-medium">Password</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light"><i class="bi bi-key text-secondary"></i></span>
                        <input type="password" class="form-control" id="password" name="password"
                               placeholder="Enter administrator password" required>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2">
                    <i class="bi bi-shield-check me-1"></i>Sign In to Dashboard
                </button>
            </form>

            <div class="text-center mt-4 pt-3 border-top small text-muted">
                Default admin: <code>admin@grandhorizon.com</code> / <code>Admin@123</code>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/includes/footer.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
