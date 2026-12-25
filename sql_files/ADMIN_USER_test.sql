--View all analytics (should work)
SELECT * FROM grading_admin.vw_admin_performance_analytics;

--View all course performance (should work)
SELECT * FROM grading_admin.vw_course_performance;

--Recalculate all statistics (should work)
BEGIN
    grading_admin.calculate_all_statistics;
END;
/

-- Should see ALL data (no VPD filtering for admin)
SELECT COUNT(*) AS total_students FROM grading_admin.students;
SELECT COUNT(*) AS total_grades FROM grading_admin.grades;
SELECT COUNT(*) AS total_audit FROM grading_admin.grade_audit;