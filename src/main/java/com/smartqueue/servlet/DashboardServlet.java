package com.smartqueue.servlet;

import com.smartqueue.dao.DepartmentDAO;
import com.smartqueue.dao.TokenDAO;
import com.smartqueue.model.AdminUser;
import com.smartqueue.model.Department;
import com.smartqueue.model.Token;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private final TokenDAO tokenDAO = new TokenDAO();
    private final DepartmentDAO deptDAO = new DepartmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        AdminUser user = (AdminUser) req.getSession(false).getAttribute("user");

        try {
            List<Token> waitingTokens = tokenDAO.getTodayWaiting();
            List<Department> departments = deptDAO.getAllActive();
            List<int[]> summary = tokenDAO.getDailySummary();

            // Build a simple stats map: status → count
            Map<String, Integer> stats = new LinkedHashMap<>();
            stats.put("WAITING", 0);
            stats.put("IN_PROGRESS", 0);
            stats.put("COMPLETED", 0);
            stats.put("CANCELLED", 0);
            for (int[] row : summary) {
                String key = switch (row[0]) {
                    case 0 -> "WAITING";
                    case 1 -> "IN_PROGRESS";
                    case 2 -> "COMPLETED";
                    case 3 -> "CANCELLED";
                    default -> "UNKNOWN";
                };
                stats.put(key, row[1]);
            }

            req.setAttribute("waiting", waitingTokens);
            req.setAttribute("departments", departments);
            req.setAttribute("stats", stats);
            req.setAttribute("user", user);

            req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);

        } catch (Exception e) {
            throw new ServletException("Dashboard load failed", e);
        }
    }
}
