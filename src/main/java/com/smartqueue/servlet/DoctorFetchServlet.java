package com.smartqueue.servlet;

import com.smartqueue.dao.DoctorDAO;
import com.smartqueue.model.Doctor;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * Returns a JSON array of doctors for a given deptId.
 * Called via fetch() from the token-generation form to populate
 * the doctor dropdown dynamically (no JS framework needed).
 *
 * URL: GET /api/doctors?deptId=2
 */
@WebServlet("/api/doctors")
public class DoctorFetchServlet extends HttpServlet {

    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");

        String deptIdStr = req.getParameter("deptId");
        if (deptIdStr == null || deptIdStr.isBlank()) {
            resp.getWriter().write("[]");
            return;
        }

        try {
            int deptId = Integer.parseInt(deptIdStr);
            List<Doctor> docs = doctorDAO.getByDept(deptId);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < docs.size(); i++) {
                Doctor d = docs.get(i);
                if (i > 0)
                    json.append(",");
                json.append("{\"id\":").append(d.getDoctorId())
                        .append(",\"name\":\"").append(escape(d.getName())).append("\"")
                        .append(",\"speciality\":\"").append(escape(d.getSpeciality())).append("\"")
                        .append("}");
            }
            json.append("]");

            PrintWriter out = resp.getWriter();
            out.write(json.toString());

        } catch (Exception e) {
            resp.setStatus(500);
            resp.getWriter().write("{\"error\":\"" + escape(e.getMessage()) + "\"}");
        }
    }

    /** Minimal JSON string escaping */
    private String escape(String s) {
        if (s == null)
            return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
