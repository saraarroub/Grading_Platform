-- ============================================
-- FILE: 01_SETUP_INFRASTRUCTURE.sql
-- PURPOSE: Setup Database Container, Tablespace, and Admin User
-- CONNECTION: SYS AS SYSDBA
-- ============================================

-- ========================
-- SECTION 0: CLEANUP EXISTING OBJECTS
-- ========================
PROMPT ============================================
PROMPT SECTION 0: CLEANING UP EXISTING OBJECTS
PROMPT ============================================

-- Drop admin user if exists
BEGIN
    EXECUTE IMMEDIATE 'DROP USER grading_admin CASCADE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1918 THEN  -- User doesn't exist
            RAISE;
        END IF;
END;
/

-- Drop tablespace if exists
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLESPACE grading_system_tbs INCLUDING CONTENTS AND DATAFILES';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -959 THEN  -- Tablespace doesn't exist
            RAISE;
        END IF;
END;
/

PROMPT ✅ Cleanup completed

-- ========================
-- SECTION 1: CONTAINER SETUP
-- ========================
PROMPT ============================================
PROMPT SECTION 1: PLUGGABLE DATABASE SETUP
PROMPT ============================================

-- Show current container
SHOW CON_NAME;

-- Show all PDBs
SELECT name, open_mode FROM v$pdbs;

-- Check if PDB is open, if not then open it
DECLARE
    v_open_mode VARCHAR2(20);
BEGIN
    SELECT open_mode INTO v_open_mode 
    FROM v$pdbs 
    WHERE name = 'ORCLPDB';
    
    IF v_open_mode != 'READ WRITE' THEN
        EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE orclpdb OPEN';
        DBMS_OUTPUT.PUT_LINE('✅ Opened ORCLPDB');
    ELSE
        DBMS_OUTPUT.PUT_LINE('✅ ORCLPDB is already open');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('⚠️  Could not check PDB status: ' || SQLERRM);
END;
/

-- Switch to PDB
ALTER SESSION SET CONTAINER = orclpdb;

-- Verify you're in PDB
SHOW CON_NAME;

-- ========================
-- SECTION 2: TABLESPACE CREATION
-- ========================
PROMPT ============================================
PROMPT SECTION 2: TABLESPACE CREATION
PROMPT ============================================

-- Create tablespace
CREATE TABLESPACE grading_system_tbs
DATAFILE 'grading_system_data.dbf' 
SIZE 100M 
AUTOEXTEND ON 
NEXT 10M 
MAXSIZE 500M
SEGMENT SPACE MANAGEMENT AUTO;

-- Verify tablespace creation
SELECT tablespace_name, status, contents 
FROM dba_tablespaces 
WHERE tablespace_name = 'GRADING_SYSTEM_TBS';

-- ========================
-- SECTION 3: ADMIN USER CREATION
-- ========================
PROMPT ============================================
PROMPT SECTION 3: ADMIN USER CREATION
PROMPT ============================================

-- Create admin user
CREATE USER grading_admin IDENTIFIED BY Admin123456
DEFAULT TABLESPACE grading_system_tbs
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON grading_system_tbs;

-- Grant admin privileges
GRANT CONNECT, RESOURCE TO grading_admin;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE TO grading_admin;
GRANT CREATE TRIGGER, CREATE SEQUENCE, CREATE ROLE TO grading_admin;
GRANT CREATE USER, DROP USER TO grading_admin;
GRANT GRANT ANY ROLE, GRANT ANY PRIVILEGE TO grading_admin;
GRANT SELECT ANY DICTIONARY, UNLIMITED TABLESPACE TO grading_admin;

-- Verify admin user
SELECT username, account_status, default_tablespace 
FROM dba_users 
WHERE username = 'GRADING_ADMIN';

PROMPT ============================================
PROMPT ✅ SETUP COMPLETE - Connect as grading_admin
PROMPT Username: grading_admin
PROMPT Password: Admin123456
PROMPT Service: orclpdb
PROMPT ============================================
SELECT name, open_mode FROM v$pdbs;
ALTER PLUGGABLE DATABASE orclpdb OPEN;
ALTER PLUGGABLE DATABASE orclpdb SAVE STATE;
