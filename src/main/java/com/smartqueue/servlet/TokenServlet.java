package com.smartqueue.servlet;

import com.smartqueue.dao.*;
import com.smartqueue.model.*;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * Handles all token lifecycle operations:
 * GET /token?action=new&deptId=x → show token-generation form
 * POST /token?action=generate → create new patient + token
 * POST /token?action=callNext → mark IN_PROGRESS
 * POST /token?action=complete → mark COMPLETED
 * POST /token?action=cancel → mark CANCELLED
 * GET /token?action=queue&deptId=x → show queue for dept
 */
@WebServlet("/token")
public class TokenServlet extends HttpServlet {

    private final TokenDAO tokenDAO = new TokenDAO();
    private final PatientDAO patientDAO = new PatientDAO();
    private final DepartmentDAO deptDAO = new DepartmentDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");

        try {
            switch (action == null ? "" : action) {
                case "new" -> showGenerateForm(req, resp);
                case "queue" -> showQueue(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/dashboard");
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");

        try {
            switch (action == null ? "" : action) {
                case "generate" -> generate(req, resp);
                case "callNext" -> updateStatus(req, resp, "call");
                case "complete" -> updateStatus(req, resp, "complete");
                case "cancel" -> updateStatus(req, resp, "cancel");
                default -> resp.sendRedirect(req.getContextPath() + "/dashboard");
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    // ── GET: show blank form ───────────────────────────────────
    private void showGenerateForm(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        req.setAttribute("departments", deptDAO.getAllActive());

        // If deptId is pre-selected, also fetch doctors for that dept
        String deptIdStr = req.getParameter("deptId");
        if (deptIdStr != null && !deptIdStr.isBlank()) {
            int deptId = Integer.parseInt(deptIdStr);
            req.setAttribute("selectedDept", deptId);
            req.setAttribute("doctors", doctorDAO.getByDept(deptId));
        }
        req.getRequestDispatcher("/WEB-INF/views/generate_token.jsp").forward(req, resp);
    }

    // ── GET: show queue for a dept ─────────────────────────────
    private void showQueue(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        int deptId = Integer.parseInt(req.getParameter("deptId"));
        List<Token> tokens = tokenDAO.getTodayByDept(deptId);
        Department dept = deptDAO.getById(deptId);
        req.setAttribute("tokens", tokens);
        req.setAttribute("dept", dept);
        req.getRequestDispatcher("/WEB-INF/views/queue.jsp").forward(req, resp);
    }

    // ── POST: create patient + token ───────────────────────────
    private void generate(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        // Build patient
        Patient p = new Patient();
        p.setName(req.getParameter("patientName").trim());
        p.setAge(Integer.parseInt(req.getParameter("age")));
        p.setGender(req.getParameter("gender"));
        p.setPhone(req.getParameter("phone").trim());
        p.setEmail(req.getParameter("email") != null ? req.getParameter("email").trim() : "");

        int deptId = Integer.parseInt(req.getParameter("deptId"));
        int doctorId = Integer.parseInt(req.getParameter("doctorId"));

        int patientId = patientDAO.insert(p);
        Token token = tokenDAO.generateToken(patientId, deptId, doctorId);

        req.setAttribute("token", token);
        req.getRequestDispatcher("/WEB-INF/views/token_slip.jsp").forward(req, resp);
    }

    // ── POST: status transitions ───────────────────────────────
    private void updateStatus(HttpServletRequest req, HttpServletResponse resp, String op)
            throws Exception {
        int tokenId = Integer.parseInt(req.getParameter("tokenId"));
        int deptId = Integer.parseInt(req.getParameter("deptId"));

        switch (op) {
            case "call" -> tokenDAO.callNext(tokenId);
            case "complete" -> tokenDAO.complete(tokenId);
            case "cancel" -> tokenDAO.cancel(tokenId);
        }
        resp.sendRedirect(req.getContextPath() + "/token?action=queue&deptId=" + deptId);
    }
}
