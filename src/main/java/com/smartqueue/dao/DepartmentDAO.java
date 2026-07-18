package com.smartqueue.dao;

import com.smartqueue.model.Department;
import com.smartqueue.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DepartmentDAO {

    public List<Department> getAllActive() throws SQLException {
        String sql = "SELECT dept_id, dept_name, description, room_no, is_active " +
                "FROM departments WHERE is_active = TRUE ORDER BY dept_name";
        List<Department> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(map(rs));
            }
        }
        return list;
    }

    public Department getById(int id) throws SQLException {
        String sql = "SELECT dept_id, dept_name, description, room_no, is_active " +
                "FROM departments WHERE dept_id = ?";
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return map(rs);
            }
        }
        return null;
    }

    private Department map(ResultSet rs) throws SQLException {
        return new Department(
                rs.getInt("dept_id"),
                rs.getString("dept_name"),
                rs.getString("description"),
                rs.getString("room_no"),
                rs.getBoolean("is_active"));
    }
}
