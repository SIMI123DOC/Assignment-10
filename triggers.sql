
-- ==========================================
-- DAY 10 - SET 3
-- HOSPITAL BED CAPACITY CONTROL
-- MySQL 8.4 LTS
-- ==========================================

-- TASK 1: Create database

CREATE DATABASE hospital_db;

USE hospital_db;


-- ==========================================
-- Create Wards table
-- ==========================================

CREATE TABLE wards (
    ward_id INT PRIMARY KEY,
    ward_name VARCHAR(50),
    capacity INT NOT NULL,
    occupied_beds INT DEFAULT 0,

    CHECK (capacity > 0),
    CHECK (occupied_beds >= 0),
    CHECK (occupied_beds <= capacity)
);


-- ==========================================
-- Create Admissions table
-- ==========================================

CREATE TABLE admissions (
    admission_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    ward_id INT NOT NULL,
    admission_date DATE,

    FOREIGN KEY (ward_id) REFERENCES wards(ward_id)
);


-- ==========================================
-- Create Admission Audit table
-- ==========================================

CREATE TABLE admission_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    admission_id INT,
    action_type VARCHAR(20),

    old_patient_name VARCHAR(100),
    new_patient_name VARCHAR(100),

    old_ward_id INT,
    new_ward_id INT,

    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ==========================================
-- TASK 1:
-- BEFORE INSERT TRIGGER
-- Prevent admission when ward is full
-- ==========================================

DELIMITER $$

CREATE TRIGGER before_admission_insert
BEFORE INSERT ON admissions
FOR EACH ROW
BEGIN

    DECLARE v_capacity INT;
    DECLARE v_occupied INT;

    -- Get ward capacity and occupied beds
    SELECT capacity, occupied_beds
    INTO v_capacity, v_occupied
    FROM wards
    WHERE ward_id = NEW.ward_id
    FOR UPDATE;

    -- Check whether ward is full
    IF v_occupied >= v_capacity THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Admission rejected: Ward is full';

    END IF;

END$$


-- ==========================================
-- TASK 2:
-- AFTER INSERT TRIGGER
-- Record new admission in audit table
-- ==========================================

CREATE TRIGGER after_admission_insert
AFTER INSERT ON admissions
FOR EACH ROW
BEGIN

    -- Increase occupied bed count
    UPDATE wards
    SET occupied_beds = occupied_beds + 1
    WHERE ward_id = NEW.ward_id;

    -- Record admission history
    INSERT INTO admission_audit (
        admission_id,
        action_type,
        new_patient_name,
        new_ward_id,
        changed_by
    )
    VALUES (
        NEW.admission_id,
        'INSERT',
        NEW.patient_name,
        NEW.ward_id,
        USER()
    );

END$$


-- ==========================================
-- TASK 2:
-- AFTER UPDATE TRIGGER
-- Record updated admission details
-- ==========================================

CREATE TRIGGER after_admission_update
AFTER UPDATE ON admissions
FOR EACH ROW
BEGIN

    -- Record old and new values
    INSERT INTO admission_audit (
        admission_id,
        action_type,
        old_patient_name,
        new_patient_name,
        old_ward_id,
        new_ward_id,
        changed_by
    )
    VALUES (
        NEW.admission_id,
        'UPDATE',
        OLD.patient_name,
        NEW.patient_name,
        OLD.ward_id,
        NEW.ward_id,
        USER()
    );

END$$


-- ==========================================
-- TASK 2:
-- AFTER DELETE TRIGGER
-- Record deleted admission
-- ==========================================

CREATE TRIGGER after_admission_delete
AFTER DELETE ON admissions
FOR EACH ROW
BEGIN

    -- Decrease occupied bed count
    UPDATE wards
    SET occupied_beds = occupied_beds - 1
    WHERE ward_id = OLD.ward_id;

    -- Record deleted admission history
    INSERT INTO admission_audit (
        admission_id,
        action_type,
        old_patient_name,
        old_ward_id,
        changed_by
    )
    VALUES (
        OLD.admission_id,
        'DELETE',
        OLD.patient_name,
        OLD.ward_id,
        USER()
    );

END$$

DELIMITER ;


-- ==========================================
-- Insert sample ward details
-- ==========================================

INSERT INTO wards
(ward_id, ward_name, capacity, occupied_beds)
VALUES
(1, 'General Ward', 3, 0),
(2, 'ICU', 2, 0),
(3, 'Emergency Ward', 5, 0);
