-- ============================================
-- FILE: 03_INSERT_ALL_DATA.sql
-- PURPOSE: Insert All Test Data
-- CONNECTION: grading_admin
-- ============================================

SET SERVEROUTPUT ON;

-- ========================
-- SECTION 0: CLEANUP DATA
-- ========================
PROMPT ============================================
PROMPT SECTION 0: CLEANING UP EXISTING DATA
PROMPT ============================================

BEGIN
    -- Delete data in correct order (due to foreign keys)
    DELETE FROM grade_audit;
    DELETE FROM student_statistics;
    DELETE FROM grades;
    DELETE FROM courses;
    DELETE FROM students;
    DELETE FROM teachers;
    DELETE FROM academic_terms;
    DELETE FROM user_mapping;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✅ All existing data cleaned up');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('⚠️  Cleanup error: ' || SQLERRM);
END;
/

-- ========================
-- SECTION 1: ACADEMIC TERMS
-- ========================
PROMPT ============================================
PROMPT SECTION 1: INSERTING ACADEMIC TERMS
PROMPT ============================================

INSERT INTO academic_terms (term_id, term_name, academic_year, start_date, end_date, is_active)
VALUES ('S1-2324', 'Semester 1', '2023-2024', DATE '2023-09-01', DATE '2024-01-31', 'N');

INSERT INTO academic_terms (term_id, term_name, academic_year, start_date, end_date, is_active)
VALUES ('S2-2324', 'Semester 2', '2023-2024', DATE '2024-02-01', DATE '2024-06-30', 'Y');

COMMIT;
PROMPT ✅ Inserted 2 academic terms

-- ========================
-- SECTION 2: TEACHERS (10 Professors)
-- ========================
PROMPT ============================================
PROMPT SECTION 2: INSERTING TEACHERS
PROMPT ============================================

INSERT ALL
INTO teachers VALUES ('TCH001', 'Hadazi', 'Professor', 'hadazi@university.ma', 'Languages', DATE '2015-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH002', 'Meziane', 'Professor', 'meziane@university.ma', 'Languages', DATE '2016-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH003', 'Sadaq', 'Professor', 'sadaq@university.ma', 'Computer Science', DATE '2014-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH004', 'Chakraoui', 'Professor', 'chakraoui@university.ma', 'Computer Science', DATE '2013-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH005', 'Khourdifi', 'Professor', 'khourdifi@university.ma', 'Computer Science', DATE '2015-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH006', 'Bidani', 'Professor', 'bidani@university.ma', 'Computer Science', DATE '2016-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH007', 'Bakouri', 'Professor', 'bakouri@university.ma', 'Computer Science', DATE '2014-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH008', 'El Hamdaoui', 'Professor', 'elhamdaoui@university.ma', 'Computer Science', DATE '2015-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH009', 'Allioui', 'Professor', 'allioui@university.ma', 'Computer Science', DATE '2013-09-01', 'ACTIVE')
INTO teachers VALUES ('TCH010', 'Rostom', 'Professor', 'rostom@university.ma', 'Law and Social Sciences', DATE '2017-09-01', 'ACTIVE')
SELECT * FROM dual;

COMMIT;
PROMPT ✅ Inserted 10 teachers

-- ========================
-- SECTION 3: STUDENTS (41 Students)
-- ========================
PROMPT ============================================
PROMPT SECTION 3: INSERTING STUDENTS (41 total)
PROMPT ============================================

INSERT ALL
INTO students VALUES ('STU001', 'Ibrahim', 'Azher', 'ibrahim.azher@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU002', 'Otman', 'Amal', 'otman.amal@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU003', 'Adda', 'Najwa', 'adda.najwa@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU004', 'Zair', 'Salma', 'zair.salma@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU005', 'Ouardi', 'Salma', 'ouardi.salma@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU006', 'Ennagi', 'Wissal', 'ennagi.wissal@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU007', 'Lebriz', 'Ismahan', 'lebriz.ismahan@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU008', 'Ahmane', 'Hajar', 'ahmane.hajar@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU009', 'Abdelmoiz', 'Azlani', 'abdelmoiz.azlani@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU010', 'Iliass', 'Naoui', 'iliass.naoui@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU011', 'Ayoub', 'Anam', 'ayoub.anam@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU012', 'Youssef', 'Didi', 'youssef.didi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU013', 'Zahira', 'Habyby', 'zahira.habyby@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU014', 'Fatima Zahra', 'Elhossi', 'fatima.elhossi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU015', 'Amine', 'Zinoun', 'amine.zinoun@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU016', 'Achraf', 'Kasmi', 'achraf.kasmi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU017', 'Oussama', 'Chabani', 'oussama.chabani@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU018', 'Moussaif Ahmed', 'Wassim', 'moussaif.wassim@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU019', 'Es-sebbar', 'Saad', 'essebbar.saad@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU020', 'Azlafi', 'Salah Eddine', 'azlafi.salah@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU021', 'Layla', 'Ouyoussef', 'layla.ouyoussef@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU022', 'Fatima Ezzahra', 'Nini', 'fatima.nini@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU023', 'Salma', 'Elfadili', 'salma.elfadili@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU024', 'Salma', 'Atafi', 'salma.atafi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU025', 'Taha', 'El-Atoui', 'taha.elatoui@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU026', 'Hatim', 'Alouani', 'hatim.alouani@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU027', 'Nacir', 'Salima', 'nacir.salima@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU028', 'Hajar', 'Alahyane', 'hajar.alahyane@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU029', 'Adil', 'Chagri', 'adil.chagri@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU030', 'Chouaib', 'Jbel', 'chouaib.jbel@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU031', 'Sara', 'Arroub', 'sara.arroub@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU032', 'Fatima Ezzahraa', 'Daoudi', 'fatima.daoudi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU033', 'Badr', 'Hamza', 'badr.hamza@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU034', 'Mohamed', 'Maadani', 'mohamed.maadani@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU035', 'Mohamed', 'Alaoui', 'mohamed.alaoui@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU036', 'Abidoun', 'Lahcen', 'abidoun.lahcen@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU037', 'Abderahaman', 'Mansir', 'abderahaman.mansir@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU038', 'Yahya', 'Bouchak', 'yahya.bouchak@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU039', 'Nadia', 'Elmahi', 'nadia.elmahi@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU040', 'Oulhanafi', 'Houria', 'oulhanafi.houria@student.ma', DATE '2023-09-01', 'ACTIVE')
INTO students VALUES ('STU041', 'Mohcine', 'Jaad', 'mohcine.jaad@student.ma', DATE '2023-09-01', 'ACTIVE')
SELECT * FROM dual;

COMMIT;
PROMPT ✅ Inserted 41 students

-- ========================
-- SECTION 4: COURSES (16 Courses)
-- ========================
PROMPT ============================================
PROMPT SECTION 4: INSERTING COURSES
PROMPT ============================================

-- Semester 1 Courses
INSERT ALL
INTO courses VALUES ('CRS001', 'ML101', 'Machine Learning', 6, 'TCH004', 'S1-2324', 'Introduction to ML algorithms')
INTO courses VALUES ('CRS002', 'BD101', 'Big Data', 6, 'TCH005', 'S1-2324', 'Big Data processing and analytics')
INTO courses VALUES ('CRS003', 'UML101', 'UML', 4, 'TCH004', 'S1-2324', 'Unified Modeling Language')
INTO courses VALUES ('CRS004', 'NS101', 'NoSQL', 5, 'TCH005', 'S1-2324', 'NoSQL databases')
INTO courses VALUES ('CRS005', 'IOT101', 'Reseaux et IoT', 5, 'TCH006', 'S1-2324', 'Networks and IoT technologies')
INTO courses VALUES ('CRS006', 'CMS101', 'CMS', 4, 'TCH003', 'S1-2324', 'Content Management Systems')
INTO courses VALUES ('CRS007', 'ENG101', 'English', 2, 'TCH002', 'S1-2324', 'Academic English')
INTO courses VALUES ('CRS008', 'FRE101', 'French', 2, 'TCH001', 'S1-2324', 'Professional French')
-- Semester 2 Courses
INTO courses VALUES ('CRS009', 'DL201', 'Deep Learning', 6, 'TCH007', 'S2-2324', 'Neural Networks')
INTO courses VALUES ('CRS010', 'NLP201', 'NLP', 6, 'TCH008', 'S2-2324', 'Natural Language Processing')
INTO courses VALUES ('CRS011', 'OOP201', 'Oriented Object Programming', 5, 'TCH009', 'S2-2324', 'Advanced OOP')
INTO courses VALUES ('CRS012', 'WEB201', 'Advanced Web Programming', 5, 'TCH009', 'S2-2324', 'Modern web development')
INTO courses VALUES ('CRS013', 'MATH201', 'Applied Mathematics in AI', 5, 'TCH004', 'S2-2324', 'Math for AI')
INTO courses VALUES ('CRS014', 'LAW201', 'Law, Civic Duty and Citizenship', 3, 'TCH010', 'S2-2324', 'Legal aspects')
INTO courses VALUES ('CRS015', 'ENG201', 'English', 2, 'TCH002', 'S2-2324', 'Advanced Academic English')
INTO courses VALUES ('CRS016', 'FRE201', 'French', 2, 'TCH001', 'S2-2324', 'Advanced Professional French')
SELECT * FROM dual;

COMMIT;
PROMPT ✅ Inserted 16 courses

-- ========================
-- SECTION 5: GENERATE GRADES
-- ========================
PROMPT ============================================
PROMPT SECTION 5: GENERATING GRADES
PROMPT ============================================

DECLARE
    v_grade NUMBER;
    v_random NUMBER;
    v_grade_letter VARCHAR2(2);
    v_counter NUMBER := 1;
    v_total_students NUMBER;
    v_total_courses NUMBER;
BEGIN
    -- Clear existing grades
    DELETE FROM grades;
    
    -- Get counts
    SELECT COUNT(*) INTO v_total_students FROM students;
    SELECT COUNT(*) INTO v_total_courses FROM courses;
    
    DBMS_OUTPUT.PUT_LINE('Generating grades for ' || v_total_students || ' students across ' || v_total_courses || ' courses...');
    
    -- For each student and course, generate grades
    FOR student_rec IN (SELECT student_id FROM students ORDER BY student_id) LOOP
        FOR course_rec IN (SELECT course_id FROM courses ORDER BY course_id) LOOP
            -- Bell curve distribution
            v_random := DBMS_RANDOM.VALUE(0, 100);
            
            IF v_random < 15 THEN
                v_grade := ROUND(DBMS_RANDOM.VALUE(5, 10), 2);
            ELSIF v_random < 85 THEN
                v_grade := ROUND(DBMS_RANDOM.VALUE(10, 16), 2);
            ELSE
                v_grade := ROUND(DBMS_RANDOM.VALUE(16, 20), 2);
            END IF;
            
            -- Letter grade
            IF v_grade >= 16 THEN
                v_grade_letter := 'A';
            ELSIF v_grade >= 14 THEN
                v_grade_letter := 'B';
            ELSIF v_grade >= 12 THEN
                v_grade_letter := 'C';
            ELSIF v_grade >= 10 THEN
                v_grade_letter := 'D';
            ELSE
                v_grade_letter := 'F';
            END IF;
            
            INSERT INTO grades (
                grade_id, student_id, course_id, grade_value,
                grade_letter, entry_date, modified_date, entered_by, comments
            ) VALUES (
                grade_id_seq.NEXTVAL,
                student_rec.student_id,
                course_rec.course_id,
                v_grade,
                v_grade_letter,
                SYSDATE,
                NULL,
                'SYSTEM',
                NULL
            );
            
            v_counter := v_counter + 1;
            
            -- Commit every 100 records to avoid large rollback segment
            IF MOD(v_counter, 100) = 0 THEN
                COMMIT;
            END IF;
        END LOOP;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✅ Generated ' || (v_counter-1) || ' grade records');
    DBMS_OUTPUT.PUT_LINE('Expected: ' || (v_total_students * v_total_courses) || ' records');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('❌ Error generating grades: ' || SQLERRM);
        RAISE;
END;
/

-- ========================
-- SECTION 6: DATA VERIFICATION (FIXED)
-- ========================
PROMPT ============================================
PROMPT SECTION 6: DATA VERIFICATION
PROMPT ============================================

-- Simple verification without UNION ALL issues
DECLARE
    v_term_count NUMBER;
    v_teacher_count NUMBER;
    v_student_count NUMBER;
    v_course_count NUMBER;
    v_grade_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_term_count FROM academic_terms;
    SELECT COUNT(*) INTO v_teacher_count FROM teachers;
    SELECT COUNT(*) INTO v_student_count FROM students;
    SELECT COUNT(*) INTO v_course_count FROM courses;
    SELECT COUNT(*) INTO v_grade_count FROM grades;
    
    DBMS_OUTPUT.PUT_LINE('📊 DATA VERIFICATION REPORT:');
    DBMS_OUTPUT.PUT_LINE('============================');
    DBMS_OUTPUT.PUT_LINE('Academic Terms: ' || v_term_count);
    DBMS_OUTPUT.PUT_LINE('Teachers: ' || v_teacher_count);
    DBMS_OUTPUT.PUT_LINE('Students: ' || v_student_count);
    DBMS_OUTPUT.PUT_LINE('Courses: ' || v_course_count);
    DBMS_OUTPUT.PUT_LINE('Grades: ' || v_grade_count);
    DBMS_OUTPUT.PUT_LINE('============================');
END;
/

-- Alternative verification using separate SELECTs
PROMPT
PROMPT 📋 DETAILED DATA COUNTS:
PROMPT

PROMPT 1. Academic Terms:
SELECT term_id, term_name, academic_year, is_active FROM academic_terms;

PROMPT 2. Teachers Count:
SELECT 'Total Teachers' AS description, COUNT(*) AS count FROM teachers;

PROMPT 3. Students Count:
SELECT 'Total Students' AS description, COUNT(*) AS count FROM students;

PROMPT 4. Courses Count:
SELECT 'Total Courses' AS description, COUNT(*) AS count FROM courses;

PROMPT 5. Grades Distribution:
SELECT 
    'Total Grades' AS description, 
    COUNT(*) AS count 
FROM grades;

SELECT 
    grade_letter,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM grades), 2) AS percentage
FROM grades
GROUP BY grade_letter
ORDER BY grade_letter;

PROMPT ============================================
PROMPT ✅ ALL DATA INSERTED SUCCESSFULLY!
PROMPT ============================================