<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, com.smartqueue.model.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>SmartQueue – Queue</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css"/>
  <style>
    body { background:#f0f4f8; }
    .status-WAITING     { background:#e3f2fd; color:#1565c0; }
    .status-IN_PROGRESS { background:#fff3e0; color:#e65100; }
    .status-COMPLETED   { background:#e8f5e9; color:#2e7d32; }
    .status-CANCELLED   { background:#ffebee; color:#c62828; }
    .status-badge { padding:3px 10px; border-radius:20px; font-size:.75rem; font-weight:700; }
    .token-num { font-size:1.4rem; font-weight:800; color:#1a73e8; }
  </style>
</head>
<body>
<%@ include file="navbar.jsp" %>

<%
  List<Token>  tokens = (List<Token>)  request.getAttribute("tokens");
  Department   dept   = (Department)   request.getAttribute("dept");
  if (tokens  == null) tokens  = new ArrayList<>();
  if (dept    == null) dept    = new Department();

  long waiting    = tokens.stream().filter(t -> "WAITING".equals(t.getStatus())).count();
  long inProgress = tokens.stream().filter(t -> "IN_PROGRESS".equals(t.getStatus())).count();
  long completed  = tokens.stream().filter(t -> "COMPLETED".equals(t.getStatus())).count();
%>

<div class="container-fluid py-4 px-4">
  <div class="d-flex align-items-center justify-content-between mb-4">
    <div class="d-flex align-items-center">
      <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm me-3"><i class="bi bi-arrow-left"></i></a>
      <div>
        <h5 class="fw-bold mb-0"><%= dept.getDeptName() %></h5>
        <small class="text-muted">Room: <%= dept.getRoomNo() %> &nbsp;|&nbsp; Today's Queue</small>
      </div>
    </div>
    <div class="d-flex gap-2">
      <span class="badge bg-primary fs-6">Waiting: <%= waiting %></span>
      <span class="badge bg-warning text-dark fs-6">In Progress: <%= inProgress %></span>
      <span class="badge bg-success fs-6">Done: <%= completed %></span>
      <a href="${pageContext.request.contextPath}/token?action=new&deptId=<%= dept.getDeptId() %>"
         class="btn btn-primary btn-sm ms-2"><i class="bi bi-plus"></i> New Token</a>
    </div>
  </div>

  <div class="card shadow-sm">
    <div class="card-body p-0">
      <% if (tokens.isEmpty()) { %>
        <div class="text-center py-5 text-muted">
          <i class="bi bi-inbox display-4 d-block mb-2"></i>No tokens for today yet.
        </div>
      <% } else { %>
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead class="table-light">
            <tr>
              <th>Token</th><th>Patient</th><th>Doctor</th><th>Generated</th><th>Status</th><th>Actions</th>
            </tr>
          </thead>
          <tbody>
          <% for (Token t : tokens) { %>
            <tr>
              <td><span class="token-num">#<%= t.getTokenNumber() %></span></td>
              <td>
                <div class="fw-semibold"><%= t.getPatientName() %></div>
                <small class="text-muted"><%= t.getPatientPhone() %></small>
              </td>
              <td><small><%= t.getDoctorName() %></small></td>
              <td><small><%= t.getGeneratedAt() != null ? t.getGeneratedAt().toString().substring(0,16) : "" %></small></td>
              <td>
                <span class="status-badge status-<%= t.getStatus() %>">
                  <%= t.getStatus().replace("_"," ") %>
                </span>
              </td>
              <td>
                <% if ("WAITING".equals(t.getStatus())) { %>
                  <form method="post" action="${pageContext.request.contextPath}/token" class="d-inline">
                    <input type="hidden" name="action"  value="callNext"/>
                    <input type="hidden" name="tokenId" value="<%= t.getTokenId() %>"/>
                    <input type="hidden" name="deptId"  value="<%= t.getDeptId() %>"/>
                    <button class="btn btn-sm btn-success"><i class="bi bi-bell-fill me-1"></i>Call</button>
                  </form>
                  <form method="post" action="${pageContext.request.contextPath}/token" class="d-inline">
                    <input type="hidden" name="action"  value="cancel"/>
                    <input type="hidden" name="tokenId" value="<%= t.getTokenId() %>"/>
                    <input type="hidden" name="deptId"  value="<%= t.getDeptId() %>"/>
                    <button class="btn btn-sm btn-outline-danger"><i class="bi bi-x"></i></button>
                  </form>
                <% } else if ("IN_PROGRESS".equals(t.getStatus())) { %>
                  <form method="post" action="${pageContext.request.contextPath}/token" class="d-inline">
                    <input type="hidden" name="action"  value="complete"/>
                    <input type="hidden" name="tokenId" value="<%= t.getTokenId() %>"/>
                    <input type="hidden" name="deptId"  value="<%= t.getDeptId() %>"/>
                    <button class="btn btn-sm btn-outline-success"><i class="bi bi-check2-all me-1"></i>Done</button>
                  </form>
                <% } else { %>
                  <span class="text-muted small">—</span>
                <% } %>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <% } %>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>setTimeout(() => location.reload(), 30000);</script>
</body>
</html>
