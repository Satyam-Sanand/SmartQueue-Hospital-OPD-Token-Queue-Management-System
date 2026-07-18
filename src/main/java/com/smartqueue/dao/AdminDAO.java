package com.smartqueue.dao;

import com.smartqueue.model.AdminUser;
import com.smartqueue.util.DBConnection;
import com.smartqueue.util.PasswordUtil;

import java.sql.*;

public class AdminDAO {

    /** Returns the user if credentials match, else null */
    public AdminUser authenticate(String username, String password) throws SQLException {
        String hashed = PasswordUtil.sha256(password);
        String sql = "SELECT user_id, username, role, is_active " +
                "FROM admin_users WHERE username = ? AND password_hash = ? AND is_active = TRUE";
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, hashed);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    AdminUser u = new AdminUser();
                    u.setUserId(rs.getInt("user_id"));
                    u.setUsername(rs.getString("username"));
                    u.setRole(rs.getString("role"));
                    u.setActive(true);
                    return u;
                }
            }
        }
        return null;
    }
}
