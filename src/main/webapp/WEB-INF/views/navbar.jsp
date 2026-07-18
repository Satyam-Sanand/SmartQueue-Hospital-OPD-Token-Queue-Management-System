<%-- navbar.jsp – included via <%@ include %> --%>
<%@ page import="com.smartqueue.model.AdminUser" %>
<%
  AdminUser navUser = (AdminUser) session.getAttribute("user");
  String navUsername = (navUser != null) ? navUser.getUsername() : "?";
  String navRole     = (navUser != null) ? navUser.getRole()     : "";
%>
<nav class="navbar navbar-expand-lg navbar-dark" style="background:#0d1b2a; border-bottom:2px solid #1a73e8;">
  <div class="container-fluid">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/dashboard">
      <i class="bi bi-hospital text-primary me-2"></i>SmartQueue
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="navMenu">
      <ul class="navbar-nav me-auto">
        <li class="nav-item">
          <a class="nav-link" href="${pageContext.request.contextPath}/dashboard"><i class="bi bi-speedometer2 me-1"></i>Dashboard</a>
        </li>
        <li class="nav-item">
          <a class="nav-link" href="${pageContext.request.contextPath}/token?action=new"><i class="bi bi-ticket-perforated me-1"></i>New Token</a>
        </li>
      </ul>
      <ul class="navbar-nav">
        <li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle" href="#" data-bs-toggle="dropdown">
            <i class="bi bi-person-circle me-1"></i><%= navUsername %> <span class="badge bg-primary"><%= navRole %></span>
          </a>
          <ul class="dropdown-menu dropdown-menu-end">
            <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-1"></i>Logout</a></li>
          </ul>
        </li>
      </ul>
    </div>
  </div>
</nav>
