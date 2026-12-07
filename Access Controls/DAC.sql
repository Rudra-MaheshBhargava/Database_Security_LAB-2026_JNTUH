
-- ==========================================
-- EXPERIMENT: DISCRETIONARY ACCESS CONTROL
-- ==========================================

-- 1. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS DAC_DB;
USE DAC_DB;


-- 2. CREATE USERS

CREATE USER IF NOT EXISTS 'Anil'@'localhost'
IDENTIFIED BY 'Anil@123';

CREATE USER IF NOT EXISTS 'Babu'@'localhost'
IDENTIFIED BY 'Babu@123';

CREATE USER IF NOT EXISTS 'Chetan'@'localhost'
IDENTIFIED BY 'Chetan@123';

CREATE USER IF NOT EXISTS 'Dinesh'@'localhost'
IDENTIFIED BY 'Dinesh@123';


-- 3. CREATE DATA OBJECTS D1 AND D2

CREATE TABLE IF NOT EXISTS D1 (
    ID INT PRIMARY KEY,
    Name VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS D2 (
    ID INT PRIMARY KEY,
    Marks INT
);


-- 4. INSERT SAMPLE DATA

INSERT IGNORE INTO D1 VALUES
(1, 'Ravi'),
(2, 'Kiran');

INSERT IGNORE INTO D2 VALUES
(1, 85),
(2, 90);


-- 5. CREATE PROGRAM OBJECTS P1 AND P2

DROP PROCEDURE IF EXISTS P1;
DROP PROCEDURE IF EXISTS P2;

DELIMITER //

CREATE PROCEDURE P1()
BEGIN
    SELECT * FROM D1;
END //

CREATE PROCEDURE P2()
BEGIN
    SELECT * FROM D2;
END //

DELIMITER ;


-- ==========================================
-- 6. GRANT DAC PERMISSIONS
-- ==========================================

-- ANIL: D1(R,W), D2(R), P1(E)

GRANT SELECT, INSERT, UPDATE, DELETE
ON DAC_DB.D1 TO 'Anil'@'localhost';

GRANT SELECT
ON DAC_DB.D2 TO 'Anil'@'localhost';

GRANT EXECUTE
ON PROCEDURE DAC_DB.P1 TO 'Anil'@'localhost';


-- BABU: D1(R), D2(R), P1(R,E), P2(R,E)

GRANT SELECT
ON DAC_DB.D1 TO 'Babu'@'localhost';

GRANT SELECT
ON DAC_DB.D2 TO 'Babu'@'localhost';

GRANT EXECUTE
ON PROCEDURE DAC_DB.P1 TO 'Babu'@'localhost';

GRANT EXECUTE
ON PROCEDURE DAC_DB.P2 TO 'Babu'@'localhost';


-- CHETAN: D1(-), D2(R,W), P1(-), P2(R,E)

GRANT SELECT, INSERT, UPDATE, DELETE
ON DAC_DB.D2 TO 'Chetan'@'localhost';

GRANT EXECUTE
ON PROCEDURE DAC_DB.P2 TO 'Chetan'@'localhost';


-- DINESH: P1(R,W,E), P2(R,W,E)

GRANT EXECUTE, ALTER ROUTINE
ON PROCEDURE DAC_DB.P1 TO 'Dinesh'@'localhost';

GRANT EXECUTE, ALTER ROUTINE
ON PROCEDURE DAC_DB.P2 TO 'Dinesh'@'localhost';


-- ==========================================
-- 7. DISPLAY USER PRIVILEGES
-- ==========================================

SHOW GRANTS FOR 'Anil'@'localhost';
SHOW GRANTS FOR 'Babu'@'localhost';
SHOW GRANTS FOR 'Chetan'@'localhost';
SHOW GRANTS FOR 'Dinesh'@'localhost';


-- ==========================================
-- 8. DISPLAY TABLE DATA
-- ==========================================

SELECT * FROM D1;
SELECT * FROM D2;

-- ==========================================
-- DAC IMPLEMENTATION COMPLETED
-- ==========================================
