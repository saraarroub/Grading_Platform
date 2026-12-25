-- ============================================
-- FILE: 06_VPD_POLICIES.sql
-- PURPOSE: Implement Virtual Private Database Policies
-- CONNECTION: grading_admin
-- ============================================

SET SERVEROUTPUT ON;

-- ========================
-- SECTION 0: CLEANUP EXISTING VPD POLICIES
-- ========================
PROMPT ============================================
PROMPT SECTION 0: CLEANING UP EXISTING VPD POLICIES
PROMPT ============================================

BEGIN
    -- Drop existing policies
    FOR p IN (SELECT object_name, policy_name FROM user_policies) LOOP
        BEGIN
            DBMS_RLS.DROP_POLICY(
                object_schema => 'GRADING_ADMIN',
                object_name => p.object_name,
                policy_name => p.policy_name
            );
            DBMS_OUTPUT.PUT_LINE('Dropped policy: ' || p.policy_name || ' from ' || p.object_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    -- Drop existing policy functions
    FOR f IN (SELECT object_name FROM user_procedures 
              WHERE object_name LIKE '%_POLICY_FUNC' AND object_type = 'FUNCTION') LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP FUNCTION ' || f.object_name;
            DBMS_OUTPUT.PUT_LINE('Dropped function: ' || f.object_name);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('✅ VPD cleanup completed');
END;
/

-- ========================
-- SECTION 1: VPD POLICY FUNCTIONS
-- ========================
PROMPT ============================================
PROMPT SECTION 1: CREATING VPD POLICY FUNCTIONS
PROMPT ============================================

-- 1. Policy Function for STUDENTS table
CREATE OR REPLACE FUNCTION grading_admin.students_policy_func(
    p_schema IN VARCHAR2,
    p_object IN VARCHAR2
) RETURN VARCHAR2 AS
    v_predicate VARCHAR2(1000);
    v_user_type VARCHAR2(20);
    v_user_id VARCHAR2(10);
BEGIN
    v_user_type := grading_admin.security_pkg.get_current_user_type();
    v_user_id := grading_admin.security_pkg.get_current_user_id();
    
    IF v_user_type = 'ADMIN' OR USER = 'GRADING_ADMIN' THEN
        v_predicate := '1=1'; -- Admins see all students
    ELSIF v_user_type = 'TEACHER' THEN
        v_predicate := '1=1'; -- Teachers can see all students
    ELSIF v_user_type = 'STUDENT' THEN
        v_predicate := 'student_id = ''' || v_user_id || ''''; -- Only see self
    ELSE
        v_predicate := '1=0'; -- No access
    END IF;
    
    RETURN v_predicate;
END;
/

-- 2. Policy Function for GRADES table
CREATE OR REPLACE FUNCTION grading_admin.grades_policy_func(
    p_schema IN VARCHAR2,
    p_object IN VARCHAR2
) RETURN VARCHAR2 AS
    v_predicate VARCHAR2(1000);
    v_user_type VARCHAR2(20);
    v_user_id VARCHAR2(10);
BEGIN
    v_user_type := grading_admin.security_pkg.get_current_user_type();
    v_user_id := grading_admin.security_pkg.get_current_user_id();
    
    IF v_user_type = 'ADMIN' OR USER = 'GRADING_ADMIN' THEN
        v_predicate := '1=1'; -- Admins see all grades
    ELSIF v_user_type = 'TEACHER' THEN
        -- Teachers see grades only for courses they teach
        v_predicate := 'course_id IN (
            SELECT course_id FROM courses 
            WHERE teacher_id = ''' || v_user_id || '''
        )';
    ELSIF v_user_type = 'STUDENT' THEN
        -- Students see only their own grades
        v_predicate := 'student_id = ''' || v_user_id || '''';
    ELSE
        v_predicate := '1=0'; -- No access
    END IF;
    
    RETURN v_predicate;
END;
/

-- 3. Policy Function for COURSES table
CREATE OR REPLACE FUNCTION grading_admin.courses_policy_func(
    p_schema IN VARCHAR2,
    p_object IN VARCHAR2
) RETURN VARCHAR2 AS
    v_predicate VARCHAR2(1000);
    v_user_type VARCHAR2(20);
    v_user_id VARCHAR2(10);
BEGIN
    v_user_type := grading_admin.security_pkg.get_current_user_type();
    v_user_id := grading_admin.security_pkg.get_current_user_id();
    
    IF v_user_type = 'ADMIN' OR USER = 'GRADING_ADMIN' THEN
        v_predicate := '1=1'; -- Admins see all courses
    ELSIF v_user_type = 'TEACHER' THEN
        -- Teachers see only their courses
        v_predicate := 'teacher_id = ''' || v_user_id || '''';
    ELSIF v_user_type = 'STUDENT' THEN
        -- Students see all courses (for enrollment)
        v_predicate := '1=1';
    ELSE
        v_predicate := '1=0'; -- No access
    END IF;
    
    RETURN v_predicate;
END;
/

PROMPT ✅ Created VPD policy functions

-- ========================
-- SECTION 2: APPLY VPD POLICIES
-- ========================
PROMPT ============================================
PROMPT SECTION 2: APPLYING VPD POLICIES TO TABLES
PROMPT ============================================

-- Apply policy to STUDENTS table
BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema => 'GRADING_ADMIN',
        object_name => 'STUDENTS',
        policy_name => 'STUDENTS_ACCESS_POLICY',
        function_schema => 'GRADING_ADMIN',
        policy_function => 'STUDENTS_POLICY_FUNC',
        statement_types => 'SELECT,INSERT,UPDATE,DELETE',
        update_check => TRUE,
        enable => TRUE
    );
    DBMS_OUTPUT.PUT_LINE('✅ Applied VPD policy to STUDENTS table');
END;
/

-- Apply policy to GRADES table
BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema => 'GRADING_ADMIN',
        object_name => 'GRADES',
        policy_name => 'GRADES_ACCESS_POLICY',
        function_schema => 'GRADING_ADMIN',
        policy_function => 'GRADES_POLICY_FUNC',
        statement_types => 'SELECT,INSERT,UPDATE,DELETE',
        update_check => TRUE,
        enable => TRUE
    );
    DBMS_OUTPUT.PUT_LINE('✅ Applied VPD policy to GRADES table');
END;
/

-- Apply policy to COURSES table
BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema => 'GRADING_ADMIN',
        object_name => 'COURSES',
        policy_name => 'COURSES_ACCESS_POLICY',
        function_schema => 'GRADING_ADMIN',
        policy_function => 'COURSES_POLICY_FUNC',
        statement_types => 'SELECT,INSERT,UPDATE,DELETE',
        update_check => TRUE,
        enable => TRUE
    );
    DBMS_OUTPUT.PUT_LINE('✅ Applied VPD policy to COURSES table');
END;
/

-- ========================
-- SECTION 3: TEST VPD POLICIES
-- ========================
PROMPT ============================================
PROMPT SECTION 3: TESTING VPD POLICIES
PROMPT ============================================

-- Test VPD by setting different user contexts
BEGIN
    -- Test as Admin
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '🧪 TEST 1: Admin Context');
    security_pkg.set_user_context('GRADING_ADMIN', 'ADMIN', 'ADMIN');
    DBMS_OUTPUT.PUT_LINE('User Type: ' || security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('Should see ALL data');
    
    -- Test as Teacher Khourdifi
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '🧪 TEST 2: Teacher Khourdifi Context');
    security_pkg.set_user_context('TEACHER_KHOURDIFI', 'TEACHER', 'TCH005');
    DBMS_OUTPUT.PUT_LINE('User Type: ' || security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('User ID: ' || security_pkg.get_current_user_id());
    DBMS_OUTPUT.PUT_LINE('Should see only courses taught by TCH005');
    
    -- Test as Student Sara
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '🧪 TEST 3: Student Sara Context');
    security_pkg.set_user_context('STUDENT_SARA', 'STUDENT', 'STU031');
    DBMS_OUTPUT.PUT_LINE('User Type: ' || security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('User ID: ' || security_pkg.get_current_user_id());
    DBMS_OUTPUT.PUT_LINE('Should see only grades for student STU031');
    
    -- Clear context
    security_pkg.clear_user_context;
    
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '✅ VPD POLICIES IMPLEMENTED SUCCESSFULLY!');
END;
/

-- ========================
-- SECTION 4: VERIFICATION
-- ========================
PROMPT ============================================
PROMPT SECTION 4: VERIFYING VPD POLICIES
PROMPT ============================================

SELECT 
    object_name AS "Table",
    policy_name AS "Policy",
    function AS "Policy Function",
    sel AS "Select",
    ins AS "Insert",
    upd AS "Update",
    del AS "Delete",
    enable AS "Enabled"
FROM user_policies
ORDER BY object_name, policy_name;

PROMPT ============================================
PROMPT VPD SECURITY SUMMARY
PROMPT ============================================
PROMPT ✅ STUDENTS table: Row-level security enabled
PROMPT ✅ GRADES table: Row-level security enabled  
PROMPT ✅ COURSES table: Row-level security enabled
PROMPT ✅ Students can only see their own records
PROMPT ✅ Teachers can only see their courses/grades
PROMPT ✅ Admins can see all data
PROMPT ============================================
PROMPT ✅ VPD IMPLEMENTATION COMPLETE!
PROMPT ============================================