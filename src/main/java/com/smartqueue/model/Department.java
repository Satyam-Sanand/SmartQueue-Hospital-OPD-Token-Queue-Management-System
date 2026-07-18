package com.smartqueue.model;

public class Department {
    private int deptId;
    private String deptName;
    private String description;
    private String roomNo;
    private boolean active;

    public Department() {
    }

    public Department(int deptId, String deptName, String description, String roomNo, boolean active) {
        this.deptId = deptId;
        this.deptName = deptName;
        this.description = description;
        this.roomNo = roomNo;
        this.active = active;
    }

    // ── Getters & Setters ──────────────────────────────────────
    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int v) {
        deptId = v;
    }

    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String v) {
        deptName = v;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String v) {
        description = v;
    }

    public String getRoomNo() {
        return roomNo;
    }

    public void setRoomNo(String v) {
        roomNo = v;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean v) {
        active = v;
    }

    @Override
    public String toString() {
        return "Department{id=" + deptId + ", name='" + deptName + "', room=" + roomNo + "}";
    }
}
