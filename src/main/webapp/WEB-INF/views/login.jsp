<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>SmartQueue – Login</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css"/>
  <style>
    :root { --sq-blue: #1a73e8; --sq-dark: #0d1b2a; }
    body  { background: var(--sq-dark); min-height:100vh; display:flex; align-items:center; justify-content:center; }
    .login-card { background:#fff; border-radius:16px; box-shadow:0 20px 60px rgba(0,0,0,.5); padding:2.5rem; width:100%; max-width:400px; }
    .brand-icon  { font-size:3rem; color:var(--sq-blue); }
    .btn-primary { background:var(--sq-blue); border:none; }
    .btn-primary:hover { background:#1558b0; }
  </style>
</head>
<body>
  <div class="login-card text-center">
    <div class="brand-icon mb-2"><i class="bi bi-hospital"></i></div>
    <h3 class="fw-bold mb-1">SmartQueue</h3>
    <p class="text-muted mb-4 small">Hospital OPD Queue Management</p>

    <% if (request.getAttribute("error") != null) { %>
      <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle me-1"></i><%= request.getAttribute("error") %></div>
    <% } %>

    <form method="post" action="${pageContext.request.contextPath}/login">
      <div class="mb-3 text-start">
        <label class="form-label fw-semibold">Username</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-person"></i></span>
          <input type="text" name="username" class="form-control" required placeholder="e.g. admin"/>
        </div>
      </div>
      <div class="mb-4 text-start">
        <label class="form-label fw-semibold">Password</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-lock"></i></span>
          <input type="password" name="password" class="form-control" required placeholder="••••••••"/>
        </div>
      </div>
      <button type="submit" class="btn btn-primary w-100 fw-semibold py-2">
        <i class="bi bi-box-arrow-in-right me-1"></i> Sign In
      </button>
    </form>
    <p class="text-muted mt-3 small">Default credentials: admin / admin123</p>
  </div>
</body>
</html>
