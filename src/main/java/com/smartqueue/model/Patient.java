package com.smartqueue.model;

import java.sql.Timestamp;

public class Patient {
    private int patientId;
    private String name;
    private int age;
    private String gender;
    private String phone;
    private String email;
    private Timestamp createdAt;

    public Patient() {
    }

    // ── Getters & Setters ──────────────────────────────────────
    public int getPatientId() {
        return patientId;
    }

    public void setPatientId(int v) {
        patientId = v;
    }

    public String getName() {
        return name;
    }

    public void setName(String v) {
        name = v;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int v) {
        age = v;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String v) {
        gender = v;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String v) {
        phone = v;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String v) {
        email = v;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp v) {
        createdAt = v;
    }
}
