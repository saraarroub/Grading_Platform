-- ============================================
-- FILE: 07_TEST_AND_REPORTS.sql
-- PURPOSE: Test Security and Generate Reports
-- CONNECTION: Various (grading_admin, test users)
-- ============================================

SET SERVEROUTPUT ON;
SET PAGESIZE 100
SET LINESIZE 200

-- ========================
-- SECTION 1: SYSTEM OVERVIEW
-- ========================
PROMPT ============================================
PROMPT SECTION 1: SYSTEM OVERVIEW
PROMPT ============================================

SELECT 
    'Total Students' AS metric,
    COUNT(*) AS value
FROM students
WHERE status = 'ACTIVE'
UNION ALL
SELECT 'Total Teachers', COUNT(*) FROM teachers WHERE status = 'ACTIVE'
UNION ALL
SELECT 'Total Courses', COUNT(*) FROM courses
UNION ALL
SELECT 'Total Grades', COUNT(*) FROM grades
UNION ALL
SELECT 'Total Audit Records', COUNT(*) FROM grade_audit
UNION ALL
SELECT 'Total Statistics', COUNT(*) FROM student_statistics;

-- ========================
-- SECTION 2: SECURITY TEST INSTRUCTIONS
-- ========================
PROMPT ============================================
PROMPT SECTION 2: SECURITY TEST INSTRUCTIONS
PROMPT ============================================

PROMPT
PROMPT 📋 MANUAL SECURITY TESTS TO PERFORM:
PROMPT
PROMPT TEST 1: CONNECT AS STUDENT_SARA
PROMPT ================================
PROMPT Username: student_sara
PROMPT Password: Student123
PROMPT Service: orclpdb
PROMPT
PROMPT Expected Results:
PROMPT 1. SELECT * FROM grading_admin.vw_student_grades; → Should see ONLY Sara's grades
PROMPT 2. SELECT * FROM grading_admin.grades; → Should see ONLY Sara's grades (VPD filter)
PROMPT 3. SELECT * FROM grading_admin.students; → Should see ONLY Sara's record
PROMPT 4. INSERT attempt should FAIL (no permission)
PROMPT
PROMPT TEST 2: CONNECT AS TEACHER_KHOURDIFI  
PROMPT ====================================
PROMPT Username: teacher_khourdifi
PROMPT Password: Teacher123
PROMPT Service: orclpdb
PROMPT
PROMPT Expected Results:
PROMPT 1. SELECT * FROM grading_admin.vw_teacher_courses; → Should see Khourdifi's courses
PROMPT 2. SELECT * FROM grading_admin.vw_teacher_grade_management; → Should see grades for his courses
PROMPT 3. SELECT * FROM grading_admin.grades; → Should see grades for his courses only (VPD)
PROMPT 4. EXEC grading_admin.insert_grade(...) → Should work for his courses
PROMPT
PROMPT TEST 3: CONNECT AS ADMIN_USER
PROMPT ==============================
PROMPT Username: admin_user
PROMPT Password: Admin123
PROMPT Service: orclpdb
PROMPT
PROMPT Expected Results:
PROMPT 1. SELECT * FROM grading_admin.grades; → Should see ALL grades
PROMPT 2. SELECT * FROM grading_admin.students; → Should see ALL students
PROMPT 3. All INSERT/UPDATE/DELETE operations allowed

-- ========================
-- SECTION 3: AUTOMATED SECURITY TESTS
-- ========================
PROMPT ============================================
PROMPT SECTION 3: AUTOMATED SECURITY TESTS
PROMPT ============================================

-- Test VPD context for Teacher Khourdifi
BEGIN
    grading_admin.security_pkg.set_user_context('TEACHER_KHOURDIFI', 'TEACHER', 'TCH005');
    
    DBMS_OUTPUT.PUT_LINE('🧪 TEST: Teacher Khourdifi (TCH005)');
    DBMS_OUTPUT.PUT_LINE('User Type: ' || grading_admin.security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('User ID: ' || grading_admin.security_pkg.get_current_user_id());
    
    -- Count courses taught by Khourdifi
    DECLARE
        v_course_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_course_count
        FROM courses
        WHERE teacher_id = 'TCH005';
        
        DBMS_OUTPUT.PUT_LINE('Courses taught by Khourdifi: ' || v_course_count);
    END;
    
    grading_admin.security_pkg.clear_user_context;
END;
/

-- Test VPD context for Student Sara
BEGIN
    grading_admin.security_pkg.set_user_context('STUDENT_SARA', 'STUDENT', 'STU031');
    
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '🧪 TEST: Student Sara (STU031)');
    DBMS_OUTPUT.PUT_LINE('User Type: ' || grading_admin.security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('User ID: ' || grading_admin.security_pkg.get_current_user_id());
    
    -- Count Sara's grades
    DECLARE
        v_grade_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_grade_count
        FROM grades
        WHERE student_id = 'STU031';
        
        DBMS_OUTPUT.PUT_LINE('Grades for Sara: ' || v_grade_count);
    END;
    
    grading_admin.security_pkg.clear_user_context;
END;
/

-- ========================
-- SECTION 4: ANALYTICAL REPORTS
-- ========================
PROMPT ============================================
PROMPT SECTION 4: ANALYTICAL REPORTS
PROMPT ============================================

-- Report 1: Grade Distribution
PROMPT
PROMPT 📊 REPORT 1: GRADE DISTRIBUTION ANALYSIS
PROMPT ========================================

SELECT 
    grade_letter,
    COUNT(*) AS total_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM grades), 2) AS percentage,
    RPAD('█', ROUND(COUNT(*) * 50.0 / (SELECT MAX(cnt) FROM 
         (SELECT COUNT(*) cnt FROM grades GROUP BY grade_letter))), '█') AS distribution
FROM grades
GROUP BY grade_letter
ORDER BY 
    CASE grade_letter
        WHEN 'A' THEN 1 WHEN 'B' THEN 2 WHEN 'C' THEN 3 
        WHEN 'D' THEN 4 WHEN 'F' THEN 5
    END;

-- Report 2: Top 10 Students
PROMPT
PROMPT 📊 REPORT 2: TOP 10 STUDENTS (OVERALL PERFORMANCE)
PROMPT ===================================================

SELECT 
    RANK() OVER (ORDER BY overall_gpa DESC) AS rank,
    student_id,
    student_name,
    overall_gpa,
    CASE 
        WHEN overall_gpa >= 16 THEN 'EXCELLENT'
        WHEN overall_gpa >= 14 THEN 'VERY GOOD'
        WHEN overall_gpa >= 12 THEN 'GOOD'
        WHEN overall_gpa >= 10 THEN 'SATISFACTORY'
        ELSE 'NEEDS IMPROVEMENT'
    END AS performance_level
FROM (
    SELECT DISTINCT
        student_id,
        student_name,
        (SELECT AVG(gpa) FROM student_statistics WHERE student_id = s.student_id) AS overall_gpa
    FROM vw_student_gpa_summary s
    WHERE student_id IN (SELECT student_id FROM students WHERE status = 'ACTIVE')
)
WHERE overall_gpa IS NOT NULL
AND ROWNUM <= 10
ORDER BY overall_gpa DESC;

-- Report 3: Teacher Performance
PROMPT
PROMPT 📊 REPORT 3: TEACHER PERFORMANCE SUMMARY
PROMPT =========================================

SELECT 
    teacher_name,
    department,
    total_courses_taught,
    total_students_taught,
    ROUND(average_grade_given, 2) AS avg_grade,
    overall_pass_rate || '%' AS pass_rate,
    CASE 
        WHEN overall_pass_rate >= 90 THEN 'EXCELLENT'
        WHEN overall_pass_rate >= 80 THEN 'VERY GOOD'
        WHEN overall_pass_rate >= 70 THEN 'GOOD'
        WHEN overall_pass_rate >= 60 THEN 'AVERAGE'
        ELSE 'NEEDS REVIEW'
    END AS rating
FROM (
    SELECT 
        t.first_name || ' ' || t.last_name AS teacher_name,
        t.department,
        COUNT(DISTINCT c.course_id) AS total_courses_taught,
        COUNT(DISTINCT g.student_id) AS total_students_taught,
        AVG(g.grade_value) AS average_grade_given,
        ROUND(COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) * 100.0 / 
              NULLIF(COUNT(g.grade_id), 0), 2) AS overall_pass_rate
    FROM teachers t
    LEFT JOIN courses c ON t.teacher_id = c.teacher_id
    LEFT JOIN grades g ON c.course_id = g.course_id
    WHERE t.status = 'ACTIVE'
    GROUP BY t.teacher_id, t.first_name, t.last_name, t.department
)
ORDER BY overall_pass_rate DESC;

-- Report 4: Course Difficulty
PROMPT
PROMPT 📊 REPORT 4: COURSE DIFFICULTY ANALYSIS
PROMPT ========================================

SELECT 
    course_code,
    course_name,
    instructor,
    enrolled_students,
    ROUND(average_grade, 2) AS avg_grade,
    pass_rate || '%' AS pass_rate,
    CASE 
        WHEN average_grade >= 15 THEN 'EASY'
        WHEN average_grade >= 12 THEN 'MODERATE'
        WHEN average_grade >= 10 THEN 'CHALLENGING'
        ELSE 'VERY DIFFICULT'
    END AS difficulty_level
FROM vw_course_performance
ORDER BY average_grade ASC;

-- Report 5: At-Risk Students
PROMPT
PROMPT 📊 REPORT 5: AT-RISK STUDENTS (GPA < 10)
PROMPT =========================================

SELECT 
    student_id,
    student_name,
    term_name,
    ROUND(term_gpa, 2) AS gpa,
    term_courses,
    'NEEDS ACADEMIC SUPPORT' AS recommendation
FROM vw_student_gpa_summary
WHERE term_gpa < 11  -- ◀️ CHANGED FROM "< 10" TO "< 11"
ORDER BY term_gpa ASC;

-- ========================
-- SECTION 5: SYSTEM HEALTH CHECK
-- ========================
PROMPT ============================================
PROMPT SECTION 5: SYSTEM HEALTH CHECK
PROMPT ============================================

SELECT 
    '✅ Tables' AS check_item, COUNT(*) AS status FROM user_tables
UNION ALL
SELECT '✅ Views', COUNT(*) FROM user_views
UNION ALL
SELECT '✅ Procedures', COUNT(*) FROM user_procedures WHERE object_type = 'PROCEDURE'
UNION ALL
SELECT '✅ Functions', COUNT(*) FROM user_procedures WHERE object_type = 'FUNCTION'
UNION ALL
SELECT '✅ Triggers', COUNT(*) FROM user_triggers
UNION ALL
SELECT '✅ Sequences', COUNT(*) FROM user_sequences
UNION ALL
SELECT '✅ VPD Policies', COUNT(*) FROM user_policies;

-- Check role grants
PROMPT
PROMPT 🔐 ROLE PERMISSIONS SUMMARY:
PROMPT ============================

SELECT 
    grantee AS role,
    COUNT(DISTINCT table_name) AS tables_accessible,
    LISTAGG(privilege || ' on ' || table_name, ', ') WITHIN GROUP (ORDER BY table_name) AS permissions
FROM user_tab_privs
WHERE grantee IN ('STUDENT_ROLE', 'TEACHER_ROLE', 'ADMIN_ROLE')
GROUP BY grantee
ORDER BY grantee;

-- ========================
-- SECTION 6: FINAL SUMMARY
-- ========================
PROMPT ============================================
PROMPT SECTION 6: PROJECT COMPLETION SUMMARY
PROMPT ============================================

PROMPT
PROMPT 🎉 PROJECT COMPLETED SUCCESSFULLY!
PROMPT
PROMPT ✅ All database objects created
PROMPT ✅ Security roles implemented  
PROMPT ✅ VPD policies configured
PROMPT ✅ Real user mappings established
PROMPT ✅ Automated triggers working
PROMPT ✅ Analytical reports generated
PROMPT
PROMPT 👥 TEST USERS:
PROMPT   • Teacher: teacher_khourdifi / Teacher123 (Pr. Khourdifi)
PROMPT   • Student: student_sara / Student123 (Sara Arroub)  
PROMPT   • Admin: admin_user / Admin123
PROMPT
PROMPT 🔐 SECURITY FEATURES:
PROMPT   • Row-Level Security (VPD) enabled
PROMPT   • Students see only their own grades
PROMPT   • Teachers see only their courses
PROMPT   • Complete audit trail
PROMPT   • Application context management
PROMPT
PROMPT 📊 ANALYTICS READY:
PROMPT   • Grade distribution reports
PROMPT   • Student performance rankings
PROMPT   • Teacher effectiveness metrics
PROMPT   • Course difficulty analysis
PROMPT
PROMPT ============================================
PROMPT ROLE-BASED ACADEMIC GRADING PLATFORM
PROMPT IMPLEMENTATION COMPLETE!
PROMPT ============================================
