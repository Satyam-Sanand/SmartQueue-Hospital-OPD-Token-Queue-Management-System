package com.smartqueue.model;

public class Doctor {
    private int doctorId;
    private int deptId;
    private String name;
    private String speciality;
    private boolean available;
    // populated via JOIN – not stored in doctors table
    private String deptName;

    public Doctor() {
    }

    // ── Getters & Setters ──────────────────────────────────────
    public int getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(int v) {
        doctorId = v;
    }

    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int v) {
        deptId = v;
    }

    public String getName() {
        return name;
    }

    public void setName(String v) {
        name = v;
    }

    public String getSpeciality() {
        return speciality;
    }

    public void setSpeciality(String v) {
        speciality = v;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean v) {
        available = v;
    }

    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String v) {
        deptName = v;
    }
}
