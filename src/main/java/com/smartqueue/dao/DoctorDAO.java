package com.smartqueue.dao;

import com.smartqueue.model.Doctor;
import com.smartqueue.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DoctorDAO {

    public List<Doctor> getByDept(int deptId) throws SQLException {
        String sql = "SELECT d.doctor_id, d.dept_id, d.name, d.speciality, d.available, " +
                "       dep.dept_name " +
                "FROM doctors d " +
                "JOIN departments dep ON d.dept_id = dep.dept_id " +
                "WHERE d.dept_id = ? AND d.available = TRUE";
        List<Doctor> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(map(rs));
            }
        }
        return list;
    }

    public Doctor getById(int id) throws SQLException {
        String sql = "SELECT d.doctor_id, d.dept_id, d.name, d.speciality, d.available, " +
                "       dep.dept_name " +
                "FROM doctors d " +
                "JOIN departments dep ON d.dept_id = dep.dept_id " +
                "WHERE d.doctor_id = ?";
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

    private Doctor map(ResultSet rs) throws SQLException {
        Doctor doc = new Doctor();
        doc.setDoctorId(rs.getInt("doctor_id"));
        doc.setDeptId(rs.getInt("dept_id"));
        doc.setName(rs.getString("name"));
        doc.setSpeciality(rs.getString("speciality"));
        doc.setAvailable(rs.getBoolean("available"));
        doc.setDeptName(rs.getString("dept_name"));
        return doc;
    }
}
