<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, com.smartqueue.model.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>SmartQueue – Dashboard</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css"/>
  <style>
    body { background:#f0f4f8; }
    .stat-card { border-radius:12px; padding:1.25rem 1.5rem; color:#fff; }
    .card-waiting    { background: linear-gradient(135deg,#1a73e8,#0d47a1); }
    .card-progress   { background: linear-gradient(135deg,#fb8c00,#e65100); }
    .card-completed  { background: linear-gradient(135deg,#2e7d32,#1b5e20); }
    .card-cancelled  { background: linear-gradient(135deg,#c62828,#b71c1c); }
    .stat-card .num  { font-size:2.5rem; font-weight:700; line-height:1; }
    .stat-card .lbl  { font-size:.85rem; opacity:.85; margin-top:.25rem; }
    .token-badge     { font-size:1.1rem; font-weight:700; min-width:44px; text-align:center; }
    .dept-pill       { background:#1a73e8; color:#fff; border-radius:20px; padding:2px 12px; font-size:.8rem; }
  </style>
</head>
<body>
<%@ include file="navbar.jsp" %>

<%
  Map<String,Integer> stats = (Map<String,Integer>) request.getAttribute("stats");
  List<Token>         waiting = (List<Token>) request.getAttribute("waiting");
  List<Department>    depts   = (List<Department>) request.getAttribute("departments");
  int w  = stats.getOrDefault("WAITING",0);
  int ip = stats.getOrDefault("IN_PROGRESS",0);
  int c  = stats.getOrDefault("COMPLETED",0);
  int cn = stats.getOrDefault("CANCELLED",0);
%>

<div class="container-fluid py-4 px-4">
  <div class="d-flex justify-content-between align-items-center mb-4">
    <div>
      <h4 class="fw-bold mb-0">Today's Overview</h4>
      <small class="text-muted"><%= new java.util.Date() %></small>
    </div>
    <a href="${pageContext.request.contextPath}/token?action=new" class="btn btn-primary px-4">
      <i class="bi bi-plus-circle me-2"></i>Generate Token
    </a>
  </div>

  <%-- Stats row --%>
  <div class="row g-3 mb-4">
    <div class="col-6 col-md-3"><div class="stat-card card-waiting"><div class="num"><%= w %></div><div class="lbl"><i class="bi bi-hourglass-split me-1"></i>Waiting</div></div></div>
    <div class="col-6 col-md-3"><div class="stat-card card-progress"><div class="num"><%= ip %></div><div class="lbl"><i class="bi bi-activity me-1"></i>In Progress</div></div></div>
    <div class="col-6 col-md-3"><div class="stat-card card-completed"><div class="num"><%= c %></div><div class="lbl"><i class="bi bi-check2-all me-1"></i>Completed</div></div></div>
    <div class="col-6 col-md-3"><div class="stat-card card-cancelled"><div class="num"><%= cn %></div><div class="lbl"><i class="bi bi-x-circle me-1"></i>Cancelled</div></div></div>
  </div>

  <div class="row g-4">
    <%-- Left: Dept quick-links --%>
    <div class="col-md-4">
      <div class="card shadow-sm">
        <div class="card-header fw-semibold bg-white border-0 pt-3">
          <i class="bi bi-grid me-2 text-primary"></i>Departments
        </div>
        <div class="list-group list-group-flush">
          <% for (Department d : depts) { %>
          <a href="${pageContext.request.contextPath}/token?action=queue&deptId=<%= d.getDeptId() %>"
             class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
            <div>
              <div class="fw-semibold"><%= d.getDeptName() %></div>
              <small class="text-muted">Room: <%= d.getRoomNo() %></small>
            </div>
            <i class="bi bi-chevron-right text-muted"></i>
          </a>
          <% } %>
        </div>
      </div>
    </div>

    <%-- Right: Live waiting queue --%>
    <div class="col-md-8">
      <div class="card shadow-sm">
        <div class="card-header fw-semibold bg-white border-0 pt-3 d-flex justify-content-between">
          <span><i class="bi bi-list-ol me-2 text-primary"></i>Live Waiting Queue</span>
          <small class="text-muted align-self-center">Auto-refresh every 30s</small>
        </div>
        <div class="card-body p-0">
          <% if (waiting == null || waiting.isEmpty()) { %>
          <div class="text-center py-5 text-muted">
            <i class="bi bi-inbox display-4 d-block mb-2"></i>No patients currently waiting.
          </div>
          <% } else { %>
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
              <thead class="table-light">
                <tr>
                  <th>#</th><th>Patient</th><th>Department</th><th>Doctor</th><th>Room</th><th></th>
                </tr>
              </thead>
              <tbody>
              <% for (Token t : waiting) { %>
                <tr>
                  <td><span class="badge bg-primary token-badge"><%= t.getTokenNumber() %></span></td>
                  <td>
                    <div class="fw-semibold"><%= t.getPatientName() %></div>
                    <small class="text-muted"><%= t.getPatientPhone() %></small>
                  </td>
                  <td><span class="dept-pill"><%= t.getDeptName() %></span></td>
                  <td><small><%= t.getDoctorName() %></small></td>
                  <td><span class="badge bg-secondary"><%= t.getRoomNo() %></span></td>
                  <td>
                    <form method="post" action="${pageContext.request.contextPath}/token" class="d-inline">
                      <input type="hidden" name="action"  value="callNext"/>
                      <input type="hidden" name="tokenId" value="<%= t.getTokenId() %>"/>
                      <input type="hidden" name="deptId"  value="<%= t.getDeptId() %>"/>
                      <button class="btn btn-sm btn-outline-success"><i class="bi bi-bell"></i> Call</button>
                    </form>
                    <form method="post" action="${pageContext.request.contextPath}/token" class="d-inline">
                      <input type="hidden" name="action"  value="cancel"/>
                      <input type="hidden" name="tokenId" value="<%= t.getTokenId() %>"/>
                      <input type="hidden" name="deptId"  value="<%= t.getDeptId() %>"/>
                      <button class="btn btn-sm btn-outline-danger"><i class="bi bi-x"></i></button>
                    </form>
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
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
  // Auto-refresh every 30 seconds
  setTimeout(() => location.reload(), 30000);
</script>
</body>
</html>
