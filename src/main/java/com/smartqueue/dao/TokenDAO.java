package com.smartqueue.dao;

import com.smartqueue.model.Token;
import com.smartqueue.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * TokenDAO – handles all queue/token operations.
 *
 * Key design decision: token numbers are scoped per department per day
 * (reset every midnight). We use a separate daily_counter table with
 * SELECT ... FOR UPDATE to avoid race conditions if multiple
 * receptionists generate tokens simultaneously.
 */
public class TokenDAO {

    // ── Token Generation ──────────────────────────────────────

    /**
     * Atomically generates the next token number for the dept/date pair,
     * then inserts the new Token row. Returns the populated Token.
     */
    public Token generateToken(int patientId, int deptId, int doctorId) throws SQLException {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // manual transaction

            Date today = new Date(System.currentTimeMillis());

            // 1. Upsert daily_counter; lock the row for this dept+date
            String upsert = "INSERT INTO daily_counter (dept_id, visit_date, last_token) " +
                    "VALUES (?, ?, 1) " +
                    "ON DUPLICATE KEY UPDATE last_token = last_token + 1";
            try (PreparedStatement ps = con.prepareStatement(upsert)) {
                ps.setInt(1, deptId);
                ps.setDate(2, today);
                ps.executeUpdate();
            }

            // 2. Read back the current counter (the one we just incremented)
            int tokenNumber;
            String fetchCounter = "SELECT last_token FROM daily_counter " +
                    "WHERE dept_id = ? AND visit_date = ?";
            try (PreparedStatement ps = con.prepareStatement(fetchCounter)) {
                ps.setInt(1, deptId);
                ps.setDate(2, today);
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    tokenNumber = rs.getInt("last_token");
                }
            }

            // 3. Insert the token row
            String insert = "INSERT INTO tokens (token_number, patient_id, dept_id, doctor_id, " +
                    "                    status, visit_date) " +
                    "VALUES (?, ?, ?, ?, 'WAITING', ?)";
            int tokenId;
            try (PreparedStatement ps = con.prepareStatement(insert, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, tokenNumber);
                ps.setInt(2, patientId);
                ps.setInt(3, deptId);
                ps.setInt(4, doctorId);
                ps.setDate(5, today);
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    rs.next();
                    tokenId = rs.getInt(1);
                }
            }

            con.commit();
            return getById(tokenId, con); // re-fetch with JOINs

        } catch (SQLException e) {
            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ignore) {
                }
            }
            throw e;
        } finally {
            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException ignore) {
                }
            }
        }
    }

    // ── Queue Queries ─────────────────────────────────────────

    /** All WAITING tokens for today's queue across all depts */
    public List<Token> getTodayWaiting() throws SQLException {
        String sql = buildJoinSql() +
                "WHERE t.status = 'WAITING' AND t.visit_date = CURDATE() " +
                "ORDER BY t.dept_id, t.token_number";
        return queryList(sql);
    }

    /** All tokens (any status) for a dept today */
    public List<Token> getTodayByDept(int deptId) throws SQLException {
        String sql = buildJoinSql() +
                "WHERE t.dept_id = ? AND t.visit_date = CURDATE() " +
                "ORDER BY t.token_number";
        return queryList(sql, deptId);
    }

    /** Full history – last 100 tokens across all depts */
    public List<Token> getRecentHistory() throws SQLException {
        String sql = buildJoinSql() +
                "ORDER BY t.generated_at DESC LIMIT 100";
        return queryList(sql);
    }

    /** Tokens for a specific patient (all time) */
    public List<Token> getByPatient(int patientId) throws SQLException {
        String sql = buildJoinSql() +
                "WHERE t.patient_id = ? ORDER BY t.generated_at DESC";
        return queryList(sql, patientId);
    }

    // ── Status Updates ────────────────────────────────────────

    /** Mark token as IN_PROGRESS (patient called in) */
    public boolean callNext(int tokenId) throws SQLException {
        String sql = "UPDATE tokens SET status='IN_PROGRESS', called_at=NOW() " +
                "WHERE token_id = ? AND status='WAITING'";
        return execute(sql, tokenId);
    }

    /** Mark token as COMPLETED */
    public boolean complete(int tokenId) throws SQLException {
        String sql = "UPDATE tokens SET status='COMPLETED', completed_at=NOW() " +
                "WHERE token_id = ? AND status='IN_PROGRESS'";
        return execute(sql, tokenId);
    }

    /** Cancel a token (before being called) */
    public boolean cancel(int tokenId) throws SQLException {
        String sql = "UPDATE tokens SET status='CANCELLED' " +
                "WHERE token_id = ? AND status IN ('WAITING','IN_PROGRESS')";
        return execute(sql, tokenId);
    }

    // ── Stats for Dashboard ───────────────────────────────────

    /** Returns count of tokens per status for today */
    public List<int[]> getDailySummary() throws SQLException {
        // returns rows: [status_index, count] – mapped as plain arrays for simplicity
        String sql = "SELECT status, COUNT(*) AS cnt FROM tokens " +
                "WHERE visit_date = CURDATE() GROUP BY status";
        List<int[]> result = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.add(new int[] { statusIndex(rs.getString("status")), rs.getInt("cnt") });
            }
        }
        return result;
    }

    // ── Internal helpers ──────────────────────────────────────

    private Token getById(int tokenId, Connection con) throws SQLException {
        String sql = buildJoinSql() + "WHERE t.token_id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, tokenId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return mapFull(rs);
            }
        }
        return null;
    }

    private List<Token> queryList(String sql, int... params) throws SQLException {
        List<Token> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++)
                ps.setInt(i + 1, params[i]);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapFull(rs));
            }
        }
        return list;
    }

    private boolean execute(String sql, int param) throws SQLException {
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, param);
            return ps.executeUpdate() > 0;
        }
    }

    private String buildJoinSql() {
        return "SELECT t.token_id, t.token_number, t.patient_id, t.dept_id, t.doctor_id, " +
                "       t.status, t.visit_date, t.generated_at, t.called_at, " +
                "       t.completed_at, t.notes, " +
                "       p.name AS patient_name, p.phone AS patient_phone, " +
                "       d.dept_name, d.room_no, " +
                "       dr.name AS doctor_name " +
                "FROM tokens t " +
                "JOIN patients    p  ON t.patient_id = p.patient_id " +
                "JOIN departments d  ON t.dept_id    = d.dept_id " +
                "JOIN doctors     dr ON t.doctor_id  = dr.doctor_id ";
    }

    private Token mapFull(ResultSet rs) throws SQLException {
        Token t = new Token();
        t.setTokenId(rs.getInt("token_id"));
        t.setTokenNumber(rs.getInt("token_number"));
        t.setPatientId(rs.getInt("patient_id"));
        t.setDeptId(rs.getInt("dept_id"));
        t.setDoctorId(rs.getInt("doctor_id"));
        t.setStatus(rs.getString("status"));
        t.setVisitDate(rs.getDate("visit_date"));
        t.setGeneratedAt(rs.getTimestamp("generated_at"));
        t.setCalledAt(rs.getTimestamp("called_at"));
        t.setCompletedAt(rs.getTimestamp("completed_at"));
        t.setNotes(rs.getString("notes"));
        t.setPatientName(rs.getString("patient_name"));
        t.setPatientPhone(rs.getString("patient_phone"));
        t.setDeptName(rs.getString("dept_name"));
        t.setRoomNo(rs.getString("room_no"));
        t.setDoctorName(rs.getString("doctor_name"));
        return t;
    }

    private int statusIndex(String s) {
        return switch (s) {
            case "WAITING" -> 0;
            case "IN_PROGRESS" -> 1;
            case "COMPLETED" -> 2;
            case "CANCELLED" -> 3;
            default -> -1;
        };
    }
}
