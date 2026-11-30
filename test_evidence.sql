
USE hospital_db;

-- ==========================================
-- Test 1: Insert single admission
-- ==========================================

INSERT INTO admissions
VALUES (101, 'Arun', 1, '2026-11-30');

SELECT * FROM wards;

SELECT * FROM admissions;


-- ==========================================
-- Test 2: Insert multiple admissions
-- General Ward capacity = 3
-- One bed is already occupied
-- Only two beds are available
-- We attempt to insert three patients
-- ==========================================

INSERT INTO admissions
VALUES
(102, 'Priya', 1, '2026-11-30'),
(103, 'Rahul', 1, '2026-11-30'),
(104, 'Divya', 1, '2026-11-30');


-- ==========================================
-- Check whether the multi-row insert worked
-- ==========================================

SELECT * FROM admissions;

SELECT * FROM wards;


-- ==========================================
-- Test 3: Update admission
-- ==========================================

UPDATE admissions
SET patient_name = 'Arun Kumar'
WHERE admission_id = 101;

SELECT * FROM admission_audit;


-- ==========================================
-- Test 4: Delete admission
-- ==========================================

DELETE FROM admissions
WHERE admission_id = 101;

SELECT * FROM admission_audit;

SELECT * FROM wards;


-- ==========================================
-- Test 5: View complete audit history
-- ==========================================

SELECT * FROM admission_audit;
