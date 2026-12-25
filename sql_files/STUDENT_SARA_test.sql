-- TEST 1.1: View own grades through view (should work)
SELECT * FROM grading_admin.vw_student_grades;

-- TEST 1.2: Try to view ALL grades directly (should show ONLY Sara's)
SELECT * FROM grading_admin.grades;

-- TEST 1.3: Try to view ALL students (should show ONLY Sara)
SELECT * FROM grading_admin.students;

-- TEST 1.4: Try to insert a grade (should FAIL)
INSERT INTO grading_admin.grades (grade_id, student_id, course_id, grade_value) 
VALUES (9999, 'STU001', 'CRS001', 15);