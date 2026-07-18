-- ============================================================
--  SmartQueue: Hospital OPD Token & Queue Management System
--  Database: MySQL 8.x
--  Run this file once to set up the full schema + seed data
-- ============================================================

CREATE DATABASE IF NOT EXISTS smartqueue_db;
USE smartqueue_db;

-- ── Departments ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS departments (
    dept_id      INT          AUTO_INCREMENT PRIMARY KEY,
    dept_name    VARCHAR(100) NOT NULL,
    description  VARCHAR(255),
    room_no      VARCHAR(20),
    is_active    BOOLEAN      DEFAULT TRUE,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ── Doctors ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS doctors (
    doctor_id    INT          AUTO_INCREMENT PRIMARY KEY,
    dept_id      INT          NOT NULL,
    name         VARCHAR(100) NOT NULL,
    speciality   VARCHAR(100),
    available    BOOLEAN      DEFAULT TRUE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- ── Patients ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS patients (
    patient_id   INT          AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    age          INT          NOT NULL,
    gender       ENUM('Male','Female','Other') NOT NULL,
    phone        VARCHAR(15)  NOT NULL,
    email        VARCHAR(100),
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ── Tokens ───────────────────────────────────────────────────
-- Each row = one OPD visit / queue entry
CREATE TABLE IF NOT EXISTS tokens (
    token_id       INT          AUTO_INCREMENT PRIMARY KEY,
    token_number   INT          NOT NULL,           -- e.g. 1, 2, 3 per dept per day
    patient_id     INT          NOT NULL,
    dept_id        INT          NOT NULL,
    doctor_id      INT          NOT NULL,
    status         ENUM('WAITING','IN_PROGRESS','COMPLETED','CANCELLED')
                                DEFAULT 'WAITING',
    visit_date     DATE         NOT NULL,
    generated_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    called_at      TIMESTAMP    NULL,
    completed_at   TIMESTAMP    NULL,
    notes          TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (dept_id)    REFERENCES departments(dept_id),
    FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id)
);

-- ── Daily Counter (resets each day per dept) ─────────────────
CREATE TABLE IF NOT EXISTS daily_counter (
    counter_id   INT  AUTO_INCREMENT PRIMARY KEY,
    dept_id      INT  NOT NULL,
    visit_date   DATE NOT NULL,
    last_token   INT  DEFAULT 0,
    UNIQUE KEY uq_dept_date (dept_id, visit_date),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- ── Admin Users ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS admin_users (
    user_id      INT          AUTO_INCREMENT PRIMARY KEY,
    username     VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(64) NOT NULL,   -- SHA-256 hex
    role         ENUM('RECEPTIONIST','DOCTOR','ADMIN') DEFAULT 'RECEPTIONIST',
    is_active    BOOLEAN      DEFAULT TRUE
);

-- ── Seed Data ─────────────────────────────────────────────────
INSERT INTO departments (dept_name, description, room_no) VALUES
('General Medicine',   'Common illnesses, fever, cold',          'OPD-1'),
('Cardiology',         'Heart & cardiovascular conditions',       'OPD-2'),
('Orthopaedics',       'Bone, joint & muscle issues',            'OPD-3'),
('Ophthalmology',      'Eye care & vision problems',             'OPD-4'),
('Dermatology',        'Skin, hair & nail conditions',           'OPD-5');

INSERT INTO doctors (dept_id, name, speciality) VALUES
(1, 'Dr. Anita Sharma',   'General Physician'),
(1, 'Dr. Rajesh Gupta',   'Internal Medicine'),
(2, 'Dr. Priya Nair',     'Cardiologist'),
(3, 'Dr. Sunil Mehta',    'Orthopaedic Surgeon'),
(4, 'Dr. Meena Iyer',     'Ophthalmologist'),
(5, 'Dr. Arjun Das',      'Dermatologist');

-- Default admin  (password: admin123  → SHA-256)
INSERT INTO admin_users (username, password_hash, role) VALUES
('admin',       '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a', 'ADMIN'),
('receptionist','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a', 'RECEPTIONIST');

-- ── Useful Views ──────────────────────────────────────────────
CREATE OR REPLACE VIEW v_queue_status AS
SELECT
    t.token_id,
    t.token_number,
    t.visit_date,
    p.name          AS patient_name,
    p.phone,
    d.dept_name,
    d.room_no,
    dr.name         AS doctor_name,
    t.status,
    t.generated_at,
    t.called_at,
    -- position in current waiting queue for that dept
    ROW_NUMBER() OVER (
        PARTITION BY t.dept_id, t.visit_date, t.status
        ORDER BY t.token_number
    ) AS queue_position
FROM tokens t
JOIN patients    p  ON t.patient_id = p.patient_id
JOIN departments d  ON t.dept_id    = d.dept_id
JOIN doctors     dr ON t.doctor_id  = dr.doctor_id;
