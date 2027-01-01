<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | Grand Horizon Hotel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/includes/navbar.jsp">
    <jsp:param name="activePage" value="register"/>
</jsp:include>

<main class="auth-wrapper">
    <div class="container">
        <div class="auth-card" style="max-width: 520px;">
            <div class="text-center mb-4">
                <div class="feature-icon mx-auto mb-3"><i class="bi bi-person-plus"></i></div>
                <h3 class="fw-bold mb-1">Create Guest Account</h3>
                <p class="text-secondary small mb-0">Register once to book rooms and track your stays.</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger small"><i class="bi bi-x-circle me-1"></i><c:out value="${error}"/></div>
            </c:if>
            <div id="registerClientError" class="alert alert-danger small d-none"></div>

            <form id="registerForm" method="post" action="${pageContext.request.contextPath}/register">
                <div class="mb-3">
                    <label for="fullName" class="form-label fw-medium">Full Name</label>
                    <input type="text" class="form-control" id="fullName" name="fullName"
                           value="<c:out value='${fullName}'/>" placeholder="Jane Doe" required minlength="2" maxlength="100">
                </div>

                <div class="mb-3">
                    <label for="email" class="form-label fw-medium">Email Address</label>
                    <input type="email" class="form-control" id="email" name="email"
                           value="<c:out value='${email}'/>" placeholder="jane@example.com" required>
                </div>

                <div class="mb-3">
                    <label for="phone" class="form-label fw-medium">Phone Number <span class="text-muted fw-normal">(Optional)</span></label>
                    <input type="tel" class="form-control" id="phone" name="phone"
                           value="<c:out value='${phone}'/>" placeholder="+1 555 123 4567" maxlength="20">
                </div>

                <div class="row g-3 mb-4">
                    <div class="col-sm-6">
                        <label for="password" class="form-label fw-medium">Password</label>
                        <input type="password" class="form-control" id="password" name="password"
                               placeholder="Min. 6 characters" required minlength="6">
                    </div>
                    <div class="col-sm-6">
                        <label for="confirmPassword" class="form-label fw-medium">Confirm Password</label>
                        <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                               placeholder="Repeat password" required minlength="6">
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2">
                    <i class="bi bi-check2-circle me-1"></i>Create Account
                </button>
            </form>

            <div class="text-center mt-4 pt-3 border-top small">
                <span class="text-secondary">Already have an account?</span>
                <a href="${pageContext.request.contextPath}/login.jsp" class="fw-semibold text-decoration-none">Sign in</a>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/includes/footer.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
