package com.smartqueue.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Token {
    private int tokenId;
    private int tokenNumber;
    private int patientId;
    private int deptId;
    private int doctorId;
    private String status; // WAITING | IN_PROGRESS | COMPLETED | CANCELLED
    private Date visitDate;
    private Timestamp generatedAt;
    private Timestamp calledAt;
    private Timestamp completedAt;
    private String notes;

    // ── Denormalised fields from JOINs (read-only) ────────────
    private String patientName;
    private String patientPhone;
    private String deptName;
    private String roomNo;
    private String doctorName;
    private int queuePosition;

    public Token() {
    }

    // ── Core getters / setters ─────────────────────────────────
    public int getTokenId() {
        return tokenId;
    }

    public void setTokenId(int v) {
        tokenId = v;
    }

    public int getTokenNumber() {
        return tokenNumber;
    }

    public void setTokenNumber(int v) {
        tokenNumber = v;
    }

    public int getPatientId() {
        return patientId;
    }

    public void setPatientId(int v) {
        patientId = v;
    }

    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int v) {
        deptId = v;
    }

    public int getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(int v) {
        doctorId = v;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String v) {
        status = v;
    }

    public Date getVisitDate() {
        return visitDate;
    }

    public void setVisitDate(Date v) {
        visitDate = v;
    }

    public Timestamp getGeneratedAt() {
        return generatedAt;
    }

    public void setGeneratedAt(Timestamp v) {
        generatedAt = v;
    }

    public Timestamp getCalledAt() {
        return calledAt;
    }

    public void setCalledAt(Timestamp v) {
        calledAt = v;
    }

    public Timestamp getCompletedAt() {
        return completedAt;
    }

    public void setCompletedAt(Timestamp v) {
        completedAt = v;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String v) {
        notes = v;
    }

    // ── JOIN fields ────────────────────────────────────────────
    public String getPatientName() {
        return patientName;
    }

    public void setPatientName(String v) {
        patientName = v;
    }

    public String getPatientPhone() {
        return patientPhone;
    }

    public void setPatientPhone(String v) {
        patientPhone = v;
    }

    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String v) {
        deptName = v;
    }

    public String getRoomNo() {
        return roomNo;
    }

    public void setRoomNo(String v) {
        roomNo = v;
    }

    public String getDoctorName() {
        return doctorName;
    }

    public void setDoctorName(String v) {
        doctorName = v;
    }

    public int getQueuePosition() {
        return queuePosition;
    }

    public void setQueuePosition(int v) {
        queuePosition = v;
    }
}
