-- ============================================
-- FILE: 05_APPLICATION_OBJECTS.sql
-- PURPOSE: Create Procedures, Triggers, Views, and Grants
-- CONNECTION: grading_admin
-- ============================================

SET SERVEROUTPUT ON;

-- ========================
-- SECTION 1: BUSINESS PROCEDURES
-- ========================
PROMPT ============================================
PROMPT SECTION 1: CREATING BUSINESS PROCEDURES
PROMPT ============================================

-- 1. Insert Grade Procedure
CREATE OR REPLACE PROCEDURE insert_grade (
    p_student_id IN VARCHAR2,
    p_course_id IN VARCHAR2,
    p_grade_value IN NUMBER,
    p_entered_by IN VARCHAR2,
    p_comments IN VARCHAR2 DEFAULT NULL
) AS
    v_student_exists NUMBER;
    v_course_exists NUMBER;
    v_grade_exists NUMBER;
    v_grade_letter VARCHAR2(2);
BEGIN
    -- Validate student exists
    SELECT COUNT(*) INTO v_student_exists 
    FROM students 
    WHERE student_id = p_student_id AND status = 'ACTIVE';
    
    IF v_student_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Student does not exist or is not active');
    END IF;
    
    -- Validate course exists
    SELECT COUNT(*) INTO v_course_exists 
    FROM courses 
    WHERE course_id = p_course_id;
    
    IF v_course_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Course does not exist');
    END IF;
    
    -- Validate grade range
    IF p_grade_value < 0 OR p_grade_value > 20 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Grade must be between 0 and 20');
    END IF;
    
    -- Check if grade already exists
    SELECT COUNT(*) INTO v_grade_exists 
    FROM grades 
    WHERE student_id = p_student_id AND course_id = p_course_id;
    
    IF v_grade_exists > 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Grade already exists for this student and course');
    END IF;
    
    -- Calculate letter grade
    IF p_grade_value >= 16 THEN
        v_grade_letter := 'A';
    ELSIF p_grade_value >= 14 THEN
        v_grade_letter := 'B';
    ELSIF p_grade_value >= 12 THEN
        v_grade_letter := 'C';
    ELSIF p_grade_value >= 10 THEN
        v_grade_letter := 'D';
    ELSE
        v_grade_letter := 'F';
    END IF;
    
    -- Insert grade
    INSERT INTO grades (
        grade_id, student_id, course_id, grade_value, 
        grade_letter, entered_by, comments, entry_date
    ) VALUES (
        grade_id_seq.NEXTVAL, p_student_id, p_course_id, p_grade_value,
        v_grade_letter, p_entered_by, p_comments, SYSDATE
    );
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✅ Grade inserted: ' || v_grade_letter || ' (' || p_grade_value || ')');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 2. Update Grade Procedure
CREATE OR REPLACE PROCEDURE update_grade (
    p_student_id IN VARCHAR2,
    p_course_id IN VARCHAR2,
    p_new_grade_value IN NUMBER,
    p_modified_by IN VARCHAR2,
    p_comments IN VARCHAR2 DEFAULT NULL
) AS
    v_grade_exists NUMBER;
    v_new_letter VARCHAR2(2);
BEGIN
    -- Validate grade exists
    SELECT COUNT(*) INTO v_grade_exists 
    FROM grades 
    WHERE student_id = p_student_id AND course_id = p_course_id;
    
    IF v_grade_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Grade does not exist for this student and course');
    END IF;
    
    -- Validate new grade range
    IF p_new_grade_value < 0 OR p_new_grade_value > 20 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Grade must be between 0 and 20');
    END IF;
    
    -- Calculate new letter grade
    IF p_new_grade_value >= 16 THEN
        v_new_letter := 'A';
    ELSIF p_new_grade_value >= 14 THEN
        v_new_letter := 'B';
    ELSIF p_new_grade_value >= 12 THEN
        v_new_letter := 'C';
    ELSIF p_new_grade_value >= 10 THEN
        v_new_letter := 'D';
    ELSE
        v_new_letter := 'F';
    END IF;
    
    -- Update grade
    UPDATE grades
    SET grade_value = p_new_grade_value,
        grade_letter = v_new_letter,
        modified_date = SYSDATE,
        entered_by = p_modified_by,
        comments = NVL(p_comments, comments)
    WHERE student_id = p_student_id AND course_id = p_course_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✅ Grade updated: ' || v_new_letter || ' (' || p_new_grade_value || ')');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 3. Calculate GPA Function
CREATE OR REPLACE FUNCTION calculate_student_gpa (
    p_student_id IN VARCHAR2,
    p_term_id IN VARCHAR2 DEFAULT NULL
) RETURN NUMBER AS
    v_gpa NUMBER(4,2);
    v_total_points NUMBER := 0;
    v_total_credits NUMBER := 0;
BEGIN
    IF p_term_id IS NULL THEN
        SELECT NVL(SUM(g.grade_value * c.credits), 0),
               NVL(SUM(c.credits), 0)
        INTO v_total_points, v_total_credits
        FROM grades g
        JOIN courses c ON g.course_id = c.course_id
        WHERE g.student_id = p_student_id;
    ELSE
        SELECT NVL(SUM(g.grade_value * c.credits), 0),
               NVL(SUM(c.credits), 0)
        INTO v_total_points, v_total_credits
        FROM grades g
        JOIN courses c ON g.course_id = c.course_id
        WHERE g.student_id = p_student_id
        AND c.term_id = p_term_id;
    END IF;
    
    IF v_total_credits > 0 THEN
        v_gpa := ROUND(v_total_points / v_total_credits, 2);
    ELSE
        v_gpa := 0;
    END IF;
    
    RETURN v_gpa;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- 4. Calculate All Statistics Procedure
CREATE OR REPLACE PROCEDURE calculate_all_statistics AS
    v_gpa NUMBER;
    v_total_credits NUMBER;
    v_total_courses NUMBER;
BEGIN
    DELETE FROM student_statistics;
    
    FOR student_rec IN (SELECT student_id FROM students WHERE status = 'ACTIVE') LOOP
        FOR term_rec IN (SELECT term_id FROM academic_terms) LOOP
            SELECT NVL(COUNT(*), 0),
                   NVL(SUM(c.credits), 0)
            INTO v_total_courses, v_total_credits
            FROM grades g
            JOIN courses c ON g.course_id = c.course_id
            WHERE g.student_id = student_rec.student_id
            AND c.term_id = term_rec.term_id;
            
            IF v_total_courses > 0 THEN
                v_gpa := calculate_student_gpa(student_rec.student_id, term_rec.term_id);
                
                INSERT INTO student_statistics VALUES (
                    stat_id_seq.NEXTVAL, student_rec.student_id, term_rec.term_id,
                    v_total_credits, v_gpa, v_total_courses, SYSDATE
                );
            END IF;
        END LOOP;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✅ Statistics calculated for all students');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Test statistics calculation
BEGIN
    calculate_all_statistics;
END;
/

PROMPT ✅ Created business procedures

-- ========================
-- SECTION 2: AUTOMATION TRIGGERS
-- ========================
PROMPT ============================================
PROMPT SECTION 2: CREATING AUTOMATION TRIGGERS
PROMPT ============================================

-- 1. Auto-update Letter Grade
CREATE OR REPLACE TRIGGER trg_auto_letter_grade
BEFORE INSERT OR UPDATE OF grade_value ON grades
FOR EACH ROW
BEGIN
    IF :NEW.grade_value >= 16 THEN
        :NEW.grade_letter := 'A';
    ELSIF :NEW.grade_value >= 14 THEN
        :NEW.grade_letter := 'B';
    ELSIF :NEW.grade_value >= 12 THEN
        :NEW.grade_letter := 'C';
    ELSIF :NEW.grade_value >= 10 THEN
        :NEW.grade_letter := 'D';
    ELSE
        :NEW.grade_letter := 'F';
    END IF;
END;
/

-- 2. Grade Audit Trail
CREATE OR REPLACE TRIGGER trg_audit_grade_changes
AFTER INSERT OR UPDATE OR DELETE ON grades
FOR EACH ROW
DECLARE
    v_action VARCHAR2(20);
BEGIN
    IF INSERTING THEN
        v_action := 'INSERT';
        INSERT INTO grade_audit VALUES (
            audit_id_seq.NEXTVAL, :NEW.grade_id, :NEW.student_id, :NEW.course_id,
            NULL, :NEW.grade_value, v_action, :NEW.entered_by, SYSDATE
        );
    ELSIF UPDATING THEN
        v_action := 'UPDATE';
        INSERT INTO grade_audit VALUES (
            audit_id_seq.NEXTVAL, :NEW.grade_id, :NEW.student_id, :NEW.course_id,
            :OLD.grade_value, :NEW.grade_value, v_action, :NEW.entered_by, SYSDATE
        );
    ELSIF DELETING THEN
        v_action := 'DELETE';
        INSERT INTO grade_audit VALUES (
            audit_id_seq.NEXTVAL, :OLD.grade_id, :OLD.student_id, :OLD.course_id,
            :OLD.grade_value, NULL, v_action, USER, SYSDATE
        );
    END IF;
END;
/

-- 3. Validate Grade Range
CREATE OR REPLACE TRIGGER trg_validate_grade_range
BEFORE INSERT OR UPDATE OF grade_value ON grades
FOR EACH ROW
BEGIN
    IF :NEW.grade_value < 0 OR :NEW.grade_value > 20 THEN
        RAISE_APPLICATION_ERROR(-20010, 
            'Grade must be between 0 and 20. You entered: ' || :NEW.grade_value);
    END IF;
END;
/

PROMPT ✅ Created automation triggers

-- ========================
-- SECTION 3: SECURE VIEWS
-- ========================
PROMPT ============================================
PROMPT SECTION 3: CREATING SECURE VIEWS
PROMPT ============================================

-- 1. Student Grades View
CREATE OR REPLACE VIEW vw_student_grades AS
SELECT 
    g.grade_id,
    s.student_id,
    s.first_name || ' ' || s.last_name AS student_name,
    c.course_id,
    c.course_code,
    c.course_name,
    c.credits,
    t.term_name,
    t.academic_year,
    g.grade_value,
    g.grade_letter,
    g.entry_date,
    g.modified_date,
    CASE 
        WHEN g.grade_value >= 16 THEN 'EXCELLENT'
        WHEN g.grade_value >= 14 THEN 'VERY GOOD'
        WHEN g.grade_value >= 12 THEN 'GOOD'
        WHEN g.grade_value >= 10 THEN 'PASS'
        ELSE 'FAIL'
    END AS performance_level
FROM grades g
JOIN students s ON g.student_id = s.student_id
JOIN courses c ON g.course_id = c.course_id
JOIN academic_terms t ON c.term_id = t.term_id
WHERE s.status = 'ACTIVE';

-- 2. Teacher Courses View
CREATE OR REPLACE VIEW vw_teacher_courses AS
SELECT 
    c.course_id,
    c.course_code,
    c.course_name,
    c.credits,
    c.description,
    t.term_name,
    t.academic_year,
    t.start_date,
    t.end_date,
    COUNT(DISTINCT g.student_id) AS enrolled_students,
    ROUND(AVG(g.grade_value), 2) AS average_grade,
    COUNT(CASE WHEN g.grade_value < 10 THEN 1 END) AS failing_count,
    ROUND(COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(g.grade_id), 0), 2) AS pass_rate
FROM courses c
JOIN academic_terms t ON c.term_id = t.term_id
LEFT JOIN grades g ON c.course_id = g.course_id
GROUP BY c.course_id, c.course_code, c.course_name, c.credits, 
         c.description, t.term_name, t.academic_year, t.start_date, t.end_date;

-- 3. Teacher Grade Management View
CREATE OR REPLACE VIEW vw_teacher_grade_management AS
SELECT 
    g.grade_id,
    s.student_id,
    s.first_name || ' ' || s.last_name AS student_name,
    s.email AS student_email,
    c.course_id,
    c.course_code,
    c.course_name,
    g.grade_value,
    g.grade_letter,
    g.entry_date,
    g.modified_date,
    g.entered_by,
    g.comments,
    CASE 
        WHEN g.grade_value >= 10 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM grades g
JOIN students s ON g.student_id = s.student_id
JOIN courses c ON g.course_id = c.course_id
WHERE s.status = 'ACTIVE';

-- 4. Admin Performance Analytics
CREATE OR REPLACE VIEW vw_admin_performance_analytics AS
SELECT 
    t.term_id,
    t.term_name,
    t.academic_year,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT c.course_id) AS total_courses,
    COUNT(DISTINCT te.teacher_id) AS total_teachers,
    COUNT(g.grade_id) AS total_grades,
    ROUND(AVG(g.grade_value), 2) AS overall_average,
    ROUND(COUNT(CASE WHEN g.grade_value < 10 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(g.grade_id), 0), 2) AS failure_rate
FROM academic_terms t
LEFT JOIN courses c ON t.term_id = c.term_id
LEFT JOIN grades g ON c.course_id = g.course_id
LEFT JOIN students s ON g.student_id = s.student_id
LEFT JOIN teachers te ON c.teacher_id = te.teacher_id
GROUP BY t.term_id, t.term_name, t.academic_year
ORDER BY t.term_id;

-- 5. Student GPA Summary
CREATE OR REPLACE VIEW vw_student_gpa_summary AS
SELECT 
    s.student_id,
    s.first_name || ' ' || s.last_name AS student_name,
    s.email,
    st.term_id,
    at.term_name,
    st.gpa AS term_gpa,
    st.total_credits AS term_credits,
    st.total_courses AS term_courses,
    RANK() OVER (PARTITION BY st.term_id ORDER BY st.gpa DESC NULLS LAST) AS term_rank
FROM students s
LEFT JOIN student_statistics st ON s.student_id = st.student_id
LEFT JOIN academic_terms at ON st.term_id = at.term_id
WHERE s.status IN ('ACTIVE', 'GRADUATED');

-- 6. Course Performance Report
CREATE OR REPLACE VIEW vw_course_performance AS
SELECT 
    c.course_id,
    c.course_code,
    c.course_name,
    c.credits,
    t.first_name || ' ' || t.last_name AS instructor,
    term.term_name,
    term.academic_year,
    COUNT(DISTINCT g.student_id) AS enrolled_students,
    ROUND(AVG(g.grade_value), 2) AS average_grade,
    ROUND(MIN(g.grade_value), 2) AS min_grade,
    ROUND(MAX(g.grade_value), 2) AS max_grade,
    COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) AS pass_count,
    COUNT(CASE WHEN g.grade_value < 10 THEN 1 END) AS fail_count,
    ROUND(COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(g.grade_id), 0), 2) AS pass_rate
FROM courses c
JOIN teachers t ON c.teacher_id = t.teacher_id
JOIN academic_terms term ON c.term_id = term.term_id
LEFT JOIN grades g ON c.course_id = g.course_id
GROUP BY c.course_id, c.course_code, c.course_name, c.credits,
         t.first_name, t.last_name, term.term_name, term.academic_year
ORDER BY c.course_code;

PROMPT ✅ Created 6 secure views

-- ========================
-- SECTION 4: GRANT PERMISSIONS
-- ========================
PROMPT ============================================
PROMPT SECTION 4: GRANTING ROLE-BASED PERMISSIONS
PROMPT ============================================

-- STUDENT ROLE PERMISSIONS
GRANT SELECT ON students TO student_role;  -- ← THIS WAS MISSING
GRANT SELECT ON grades TO student_role;
GRANT SELECT ON vw_student_grades TO student_role;
GRANT SELECT ON vw_student_gpa_summary TO student_role;
GRANT SELECT ON courses TO student_role;
GRANT SELECT ON academic_terms TO student_role;
GRANT SELECT ON teachers TO student_role;
GRANT EXECUTE ON security_pkg TO student_role;

-- TEACHER ROLE PERMISSIONS  
GRANT SELECT, INSERT, UPDATE ON grades TO teacher_role;
GRANT SELECT ON students TO teacher_role;  -- ← THIS WAS MISSING TOO
GRANT SELECT ON vw_teacher_courses TO teacher_role;
GRANT SELECT ON vw_teacher_grade_management TO teacher_role;
GRANT SELECT ON vw_course_performance TO teacher_role;
GRANT SELECT ON courses TO teacher_role;
GRANT SELECT ON academic_terms TO teacher_role;
GRANT SELECT ON teachers TO teacher_role;
GRANT SELECT ON student_statistics TO teacher_role;
GRANT EXECUTE ON insert_grade TO teacher_role;
GRANT EXECUTE ON update_grade TO teacher_role;
GRANT EXECUTE ON calculate_student_gpa TO teacher_role;
GRANT EXECUTE ON security_pkg TO teacher_role;
GRANT SELECT ON grade_id_seq TO teacher_role;

-- ADMIN ROLE PERMISSIONS (already complete)
GRANT SELECT, INSERT, UPDATE, DELETE ON students TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON teachers TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON courses TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON grades TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON academic_terms TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON student_statistics TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON grade_audit TO admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON user_mapping TO admin_role;
GRANT SELECT ON vw_student_grades TO admin_role;
GRANT SELECT ON vw_student_gpa_summary TO admin_role;
GRANT SELECT ON vw_teacher_courses TO admin_role;
GRANT SELECT ON vw_teacher_grade_management TO admin_role;
GRANT SELECT ON vw_admin_performance_analytics TO admin_role;
GRANT SELECT ON vw_course_performance TO admin_role;
GRANT EXECUTE ON insert_grade TO admin_role;
GRANT EXECUTE ON update_grade TO admin_role;
GRANT EXECUTE ON calculate_student_gpa TO admin_role;
GRANT EXECUTE ON calculate_all_statistics TO admin_role;
GRANT EXECUTE ON security_pkg TO admin_role;
GRANT SELECT ON grade_id_seq TO admin_role;
GRANT SELECT ON stat_id_seq TO admin_role;
GRANT SELECT ON audit_id_seq TO admin_role;
GRANT SELECT ON vw_course_performance TO admin_role;

PROMPT ✅ ALL PERMISSIONS GRANTED SUCCESSFULLY!

-- Verification
SELECT 'Student Role' AS role, COUNT(*) AS grants 
FROM user_tab_privs WHERE grantee = 'STUDENT_ROLE'
UNION ALL
SELECT 'Teacher Role', COUNT(*) FROM user_tab_privs WHERE grantee = 'TEACHER_ROLE'
UNION ALL
SELECT 'Admin Role', COUNT(*) FROM user_tab_privs WHERE grantee = 'ADMIN_ROLE';

-- ========================
-- SECTION 5: VERIFICATION
-- ========================
PROMPT ============================================
PROMPT SECTION 5: VERIFICATION
PROMPT ============================================

SELECT 'Procedures' AS object_type, COUNT(*) AS count FROM user_procedures
UNION ALL
SELECT 'Functions', COUNT(*) FROM user_procedures WHERE object_type = 'FUNCTION'
UNION ALL
SELECT 'Triggers', COUNT(*) FROM user_triggers
UNION ALL
SELECT 'Views', COUNT(*) FROM user_views
UNION ALL
SELECT 'Package Specs', COUNT(*) FROM user_objects WHERE object_type = 'PACKAGE'
UNION ALL
SELECT 'Package Bodies', COUNT(*) FROM user_objects WHERE object_type = 'PACKAGE BODY';

PROMPT ✅ APPLICATION OBJECTS CREATION COMPLETE!