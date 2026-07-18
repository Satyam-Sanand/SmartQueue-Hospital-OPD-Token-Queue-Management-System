<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.smartqueue.model.Token" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>SmartQueue – Token Slip</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css"/>
  <style>
    body { background:#f0f4f8; }
    .slip-wrapper { max-width:480px; margin:2rem auto; }
    .slip-card {
      background:#fff; border-radius:16px;
      box-shadow:0 4px 24px rgba(0,0,0,.10);
      overflow:hidden;
    }
    .slip-header {
      background:linear-gradient(135deg,#1a73e8,#0d47a1);
      color:#fff; padding:1.5rem; text-align:center;
    }
    .token-number {
      font-size:5rem; font-weight:900; line-height:1;
      letter-spacing:-2px;
    }
    .slip-body { padding:1.5rem; }
    .info-row { display:flex; justify-content:space-between; padding:.4rem 0; border-bottom:1px solid #f0f0f0; font-size:.9rem; }
    .info-row:last-child { border-bottom:none; }
    .info-key { color:#6c757d; }
    .info-val { font-weight:600; }
    @media print {
      body { background:#fff; }
      .no-print { display:none !important; }
      .slip-card { box-shadow:none; border:1px solid #ddd; }
    }
  </style>
</head>
<body>
<%@ include file="navbar.jsp" %>

<%
  Token t = (Token) request.getAttribute("token");
%>

<div class="slip-wrapper">
  <%-- Success banner --%>
  <div class="alert alert-success d-flex align-items-center mb-3 no-print">
    <i class="bi bi-check-circle-fill me-2 fs-5"></i>
    Token generated successfully! Print or note the slip below.
  </div>

  <div class="slip-card">
    <%-- Header --%>
    <div class="slip-header">
      <div class="mb-1"><i class="bi bi-hospital fs-3"></i></div>
      <h5 class="mb-1 fw-bold">SmartQueue Hospital</h5>
      <div class="small opacity-75">OPD Token Slip</div>
      <div class="token-number mt-3"><%= t.getTokenNumber() %></div>
      <div class="small mt-1 opacity-80">Your Token Number</div>
    </div>

    <%-- Details --%>
    <div class="slip-body">
      <div class="info-row"><span class="info-key">Patient Name</span><span class="info-val"><%= t.getPatientName() %></span></div>
      <div class="info-row"><span class="info-key">Department</span><span class="info-val"><%= t.getDeptName() %></span></div>
      <div class="info-row"><span class="info-key">Doctor</span><span class="info-val"><%= t.getDoctorName() %></span></div>
      <div class="info-row"><span class="info-key">Room No.</span><span class="info-val"><%= t.getRoomNo() %></span></div>
      <div class="info-row"><span class="info-key">Date</span><span class="info-val"><%= t.getVisitDate() %></span></div>
      <div class="info-row"><span class="info-key">Generated At</span><span class="info-val"><%= t.getGeneratedAt() %></span></div>
      <div class="info-row"><span class="info-key">Status</span>
        <span class="badge bg-warning text-dark info-val"><%= t.getStatus() %></span>
      </div>
    </div>

    <%-- Footer --%>
    <div class="text-center px-3 pb-3">
      <small class="text-muted">Please wait in the OPD waiting area. You will be called when it is your turn.</small>
    </div>
  </div>

  <%-- Actions --%>
  <div class="d-flex gap-2 mt-3 no-print">
    <button onclick="window.print()" class="btn btn-outline-secondary flex-fill">
      <i class="bi bi-printer me-1"></i>Print Slip
    </button>
    <a href="${pageContext.request.contextPath}/token?action=new" class="btn btn-primary flex-fill">
      <i class="bi bi-plus me-1"></i>New Token
    </a>
    <a href="${pageContext.request.contextPath}/token?action=queue&deptId=<%= t.getDeptId() %>" class="btn btn-outline-primary flex-fill">
      <i class="bi bi-list-ol me-1"></i>View Queue
    </a>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
