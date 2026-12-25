-- ============================================
-- FILE: 02_CREATE_SCHEMA.sql
-- PURPOSE: Create All Database Objects (Tables, Sequences)
-- CONNECTION: grading_admin
-- ============================================

-- ========================
-- SECTION 0: FULL CLEANUP
-- ========================
PROMPT ============================================
PROMPT SECTION 0: FULL CLEANUP OF EXISTING OBJECTS
PROMPT ============================================

SET SERVEROUTPUT ON;

BEGIN
    -- Drop all triggers
    FOR t IN (SELECT trigger_name FROM user_triggers) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TRIGGER ' || t.trigger_name;
            DBMS_OUTPUT.PUT_LINE('Dropped trigger: ' || t.trigger_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    -- Drop all views
    FOR v IN (SELECT view_name FROM user_views) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP VIEW ' || v.view_name;
            DBMS_OUTPUT.PUT_LINE('Dropped view: ' || v.view_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    -- Drop all procedures/functions
    FOR p IN (SELECT object_name, object_type FROM user_objects 
              WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP ' || p.object_type || ' ' || p.object_name;
            DBMS_OUTPUT.PUT_LINE('Dropped ' || p.object_type || ': ' || p.object_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    -- Drop all tables with CASCADE CONSTRAINTS
    FOR t IN (SELECT table_name FROM user_tables ORDER BY table_name) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
            DBMS_OUTPUT.PUT_LINE('Dropped table: ' || t.table_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    -- Drop all sequences
    FOR s IN (SELECT sequence_name FROM user_sequences) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
            DBMS_OUTPUT.PUT_LINE('Dropped sequence: ' || s.sequence_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '✅ CLEANUP COMPLETED SUCCESSFULLY!');
END;
/

-- ========================
-- SECTION 1: CREATE CORE TABLES
-- ========================
PROMPT ============================================
PROMPT SECTION 1: CREATING CORE TABLES
PROMPT ============================================

-- 1. Academic Terms
CREATE TABLE academic_terms (
    term_id VARCHAR2(10) PRIMARY KEY,
    term_name VARCHAR2(50) NOT NULL,
    academic_year VARCHAR2(10) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N'))
);
PROMPT ✅ Created: academic_terms

-- 2. Teachers
CREATE TABLE teachers (
    teacher_id VARCHAR2(10) PRIMARY KEY,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    department VARCHAR2(100),
    hire_date DATE DEFAULT SYSDATE,
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE'))
);
PROMPT ✅ Created: teachers

-- 3. Students
CREATE TABLE students (
    student_id VARCHAR2(10) PRIMARY KEY,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    enrollment_date DATE DEFAULT SYSDATE,
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'GRADUATED'))
);
PROMPT ✅ Created: students

-- 4. Courses
CREATE TABLE courses (
    course_id VARCHAR2(10) PRIMARY KEY,
    course_code VARCHAR2(20) UNIQUE NOT NULL,
    course_name VARCHAR2(100) NOT NULL,
    credits NUMBER(2) NOT NULL CHECK (credits > 0),
    teacher_id VARCHAR2(10),
    term_id VARCHAR2(10),
    description VARCHAR2(500),
    CONSTRAINT fk_course_teacher FOREIGN KEY (teacher_id) 
        REFERENCES teachers(teacher_id) ON DELETE SET NULL,
    CONSTRAINT fk_course_term FOREIGN KEY (term_id) 
        REFERENCES academic_terms(term_id) ON DELETE SET NULL
);
PROMPT ✅ Created: courses

-- 5. Grades (Main Table)
CREATE TABLE grades (
    grade_id NUMBER PRIMARY KEY,
    student_id VARCHAR2(10) NOT NULL,
    course_id VARCHAR2(10) NOT NULL,
    grade_value NUMBER(5,2) CHECK (grade_value >= 0 AND grade_value <= 20),
    grade_letter VARCHAR2(2),
    entry_date DATE DEFAULT SYSDATE,
    modified_date DATE,
    entered_by VARCHAR2(50),
    comments VARCHAR2(500),
    CONSTRAINT fk_grade_student FOREIGN KEY (student_id) 
        REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_grade_course FOREIGN KEY (course_id) 
        REFERENCES courses(course_id) ON DELETE CASCADE,
    CONSTRAINT uk_student_course UNIQUE (student_id, course_id)
);
PROMPT ✅ Created: grades

-- 6. Student Statistics
CREATE TABLE student_statistics (
    stat_id NUMBER PRIMARY KEY,
    student_id VARCHAR2(10) NOT NULL,
    term_id VARCHAR2(10),
    total_credits NUMBER(3),
    gpa NUMBER(4,2),
    total_courses NUMBER(3),
    calculation_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_stat_student FOREIGN KEY (student_id) 
        REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_stat_term FOREIGN KEY (term_id) 
        REFERENCES academic_terms(term_id) ON DELETE CASCADE,
    CONSTRAINT uk_student_term UNIQUE (student_id, term_id)
);
PROMPT ✅ Created: student_statistics

-- 7. Grade Audit Trail
CREATE TABLE grade_audit (
    audit_id NUMBER PRIMARY KEY,
    grade_id NUMBER,
    student_id VARCHAR2(10),
    course_id VARCHAR2(10),
    old_grade NUMBER(5,2),
    new_grade NUMBER(5,2),
    action_type VARCHAR2(20) CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE')),
    action_date DATE DEFAULT SYSDATE,
    action_by VARCHAR2(50)
);
PROMPT ✅ Created: grade_audit

-- 8. User Mapping (for VPD Security)
CREATE TABLE user_mapping (
    db_username VARCHAR2(30) PRIMARY KEY,
    user_type VARCHAR2(20) NOT NULL CHECK (user_type IN ('STUDENT', 'TEACHER', 'ADMIN')),
    actual_user_id VARCHAR2(10) NOT NULL,
    created_date DATE DEFAULT SYSDATE,
    last_access DATE
);
PROMPT ✅ Created: user_mapping

-- ========================
-- SECTION 2: CREATE SEQUENCES
-- ========================
PROMPT ============================================
PROMPT SECTION 2: CREATING SEQUENCES
PROMPT ============================================

CREATE SEQUENCE grade_id_seq START WITH 1 INCREMENT BY 1 NOCACHE;
PROMPT ✅ Created: grade_id_seq

CREATE SEQUENCE stat_id_seq START WITH 1 INCREMENT BY 1 NOCACHE;
PROMPT ✅ Created: stat_id_seq

CREATE SEQUENCE audit_id_seq START WITH 1 INCREMENT BY 1 NOCACHE;
PROMPT ✅ Created: audit_id_seq

-- ========================
-- SECTION 3: VERIFICATION
-- ========================
PROMPT ============================================
PROMPT SECTION 3: VERIFICATION
PROMPT ============================================

SELECT 'Tables' AS object_type, COUNT(*) AS count FROM user_tables
UNION ALL
SELECT 'Sequences', COUNT(*) FROM user_sequences;

SELECT table_name AS "Created Tables" FROM user_tables ORDER BY table_name;
SELECT sequence_name AS "Created Sequences" FROM user_sequences ORDER BY sequence_name;

PROMPT ============================================
PROMPT ✅ SCHEMA CREATION COMPLETE!
PROMPT ============================================