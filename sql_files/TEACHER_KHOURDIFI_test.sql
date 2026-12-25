--Should see Khourdifi's courses
SELECT * FROM grading_admin.vw_teacher_courses;

--Should see grades for his courses
SELECT * FROM grading_admin.vw_teacher_grade_management;

--Should see grades for his courses only (VPD)
SELECT * FROM grading_admin.grades;


-- Try a fictional student (will fail with student validation - that's GOOD!)
BEGIN
    grading_admin.insert_grade('STU999', 'CRS002', 15.5, 'TEACHER_KHOURDIFI', 'Test new student');
END;
/