<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, com.smartqueue.model.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>SmartQueue – Generate Token</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css"/>
  <style>
    body { background:#f0f4f8; }
    .form-card { background:#fff; border-radius:14px; padding:2rem; box-shadow:0 4px 20px rgba(0,0,0,.07); }
    .section-label { font-size:.75rem; text-transform:uppercase; letter-spacing:.08em; color:#6c757d; font-weight:600; margin-bottom:.75rem; }
  </style>
</head>
<body>
<%@ include file="navbar.jsp" %>

<%
  List<Department> departments = (List<Department>) request.getAttribute("departments");
%>

<div class="container py-4" style="max-width:720px;">
  <div class="d-flex align-items-center mb-4">
    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm me-3"><i class="bi bi-arrow-left"></i></a>
    <h5 class="fw-bold mb-0"><i class="bi bi-ticket-perforated text-primary me-2"></i>Generate OPD Token</h5>
  </div>

  <div class="form-card">
    <form method="post" action="${pageContext.request.contextPath}/token" id="tokenForm">
      <input type="hidden" name="action" value="generate"/>

      <%-- Patient Info --%>
      <p class="section-label"><i class="bi bi-person me-1"></i>Patient Information</p>
      <div class="row g-3 mb-4">
        <div class="col-md-6">
          <label class="form-label">Full Name <span class="text-danger">*</span></label>
          <input type="text" name="patientName" class="form-control" required placeholder="e.g. Ramesh Kumar"/>
        </div>
        <div class="col-md-3">
          <label class="form-label">Age <span class="text-danger">*</span></label>
          <input type="number" name="age" class="form-control" required min="1" max="120" placeholder="25"/>
        </div>
        <div class="col-md-3">
          <label class="form-label">Gender <span class="text-danger">*</span></label>
          <select name="gender" class="form-select" required>
            <option value="">Select</option>
            <option>Male</option><option>Female</option><option>Other</option>
          </select>
        </div>
        <div class="col-md-6">
          <label class="form-label">Phone <span class="text-danger">*</span></label>
          <input type="tel" name="phone" class="form-control" required pattern="[6-9][0-9]{9}" placeholder="10-digit mobile"/>
        </div>
        <div class="col-md-6">
          <label class="form-label">Email <span class="text-muted">(optional)</span></label>
          <input type="email" name="email" class="form-control" placeholder="patient@example.com"/>
        </div>
      </div>

      <hr class="my-3"/>

      <%-- Department & Doctor --%>
      <p class="section-label"><i class="bi bi-building-cross me-1"></i>Appointment Details</p>
      <div class="row g-3">
        <div class="col-md-6">
          <label class="form-label">Department <span class="text-danger">*</span></label>
          <select name="deptId" id="deptSelect" class="form-select" required onchange="loadDoctors(this.value)">
            <option value="">-- Select Department --</option>
            <% for (Department d : departments) { %>
            <option value="<%= d.getDeptId() %>"><%= d.getDeptName() %> (<%= d.getRoomNo() %>)</option>
            <% } %>
          </select>
        </div>
        <div class="col-md-6">
          <label class="form-label">Doctor <span class="text-danger">*</span></label>
          <select name="doctorId" id="doctorSelect" class="form-select" required>
            <option value="">-- Select Department First --</option>
          </select>
        </div>
      </div>

      <div class="d-flex justify-content-end gap-2 mt-4">
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary">Cancel</a>
        <button type="submit" class="btn btn-primary px-4">
          <i class="bi bi-ticket-perforated me-1"></i> Generate Token
        </button>
      </div>
    </form>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
  async function loadDoctors(deptId) {
    const sel = document.getElementById('doctorSelect');
    sel.innerHTML = '<option value="">Loading...</option>';
    if (!deptId) { sel.innerHTML = '<option value="">-- Select Department First --</option>'; return; }
    try {
      const res  = await fetch('${pageContext.request.contextPath}/api/doctors?deptId=' + deptId);
      const docs = await res.json();
      sel.innerHTML = '<option value="">-- Select Doctor --</option>';
      docs.forEach(d => {
        const opt = document.createElement('option');
        opt.value = d.id;
        opt.textContent = d.name + ' – ' + d.speciality;
        sel.appendChild(opt);
      });
    } catch(e) {
      sel.innerHTML = '<option value="">Error loading doctors</option>';
    }
  }
</script>
</body>
</html>
