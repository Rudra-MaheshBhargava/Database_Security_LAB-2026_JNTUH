-- Assignment - 2.a
USE university;

-- 1. Find the number of instructors who have never taught any course.
-- All 5 existing instructors (20001-20005) currently teach, so we insert one who has not taught.
INSERT INTO instructor (ID, name, dept_name, salary)
VALUES ('20006', 'Ramesh', 'CSE', 60000);

SELECT COUNT(*) AS num_instructors_never_taught
FROM instructor
WHERE ID NOT IN (SELECT ID FROM teaches);

-- 2. Find the total capacity of every building in the university.
SELECT building, SUM(capacity) AS total_capacity
FROM classroom
GROUP BY building;

-- 3. Find the maximum number of teachers for any single course section.
SELECT MAX(instructor_count) AS max_teachers_per_section
FROM (
    SELECT COUNT(ID) AS instructor_count
    FROM teaches
    GROUP BY course_id, sec_id, semester, year
) AS section_counts;

-- 4. Find all departments that have at least one instructor, ordered descending by count.
SELECT dept_name, COUNT(ID) AS num_instructors
FROM instructor
GROUP BY dept_name
ORDER BY num_instructors DESC;

-- 5. Include departments even if they do not have any instructor, with the count as 0.
SELECT d.dept_name, COUNT(i.ID) AS num_instructors
FROM department d
LEFT JOIN instructor i ON d.dept_name = i.dept_name
GROUP BY d.dept_name
ORDER BY num_instructors DESC;

-- 6. For each student, compute the total credits successfully completed (non-null grade other than 'F').
-- Adding a valid 'F' grade record using existing student '10002' and section ('CS101', 'B', '2', 2025).
INSERT INTO takes (ID, course_id, sec_id, semester, year, grade)
VALUES ('10002', 'CS101', 'B', '2', 2025, 'F');

SELECT s.ID, s.name, COALESCE(SUM(c.credits), 0) AS total_credits_completed
FROM student s
LEFT JOIN takes t ON s.ID = t.ID AND t.grade IS NOT NULL AND t.grade <> 'F'
LEFT JOIN course c ON t.course_id = c.course_id
GROUP BY s.ID, s.name;

-- 7. Find the number of students taught (at any time) by an instructor named 'Shravani' (replaces 'Srinivasan').
SELECT COUNT(DISTINCT tk.ID) AS student_count
FROM instructor i
JOIN teaches tc ON i.ID = tc.ID
JOIN takes tk ON tc.course_id = tk.course_id 
              AND tc.sec_id = tk.sec_id 
              AND tc.semester = tk.semester 
              AND tc.year = tk.year
WHERE i.name = 'Shravani';

-- (Optional)
-- 8. Find the name of all instructors who get the highest salary in their department.
SELECT name, dept_name, salary
FROM instructor i
WHERE salary = (
    SELECT MAX(salary)
    FROM instructor
    WHERE dept_name = i.dept_name
);

-- 9. Find students who have taken all courses taught by 'Shravani' (replaces 'Srinivasan').
SELECT s.ID, s.name
FROM student s
JOIN takes tk ON s.ID = tk.ID
JOIN teaches tc ON tk.course_id = tc.course_id
JOIN instructor i ON tc.ID = i.ID
WHERE i.name = 'Shravani'
GROUP BY s.ID, s.name
HAVING COUNT(DISTINCT tk.course_id) = (
    SELECT COUNT(DISTINCT tc2.course_id)
    FROM teaches tc2
    JOIN instructor i2 ON tc2.ID = i2.ID
    WHERE i2.name = 'Shravani'
);

-- 10. Find the total money spent by each department for salaries of instructors.
SELECT d.dept_name, COALESCE(SUM(i.salary), 0) AS total_salary_budget
FROM department d
LEFT JOIN instructor i ON d.dept_name = i.dept_name
GROUP BY d.dept_name;

-- 11. Find the names of all students whose advisor has taught the maximum number of distinct courses.
WITH advisor_course_counts AS (
    SELECT ID AS advisor_id, COUNT(DISTINCT course_id) AS distinct_course_count
    FROM teaches
    GROUP BY ID
),
max_courses AS (
    SELECT MAX(distinct_course_count) AS max_count
    FROM advisor_course_counts
)
SELECT s.name AS student_name
FROM advisor a
JOIN student s ON a.s_id = s.ID
JOIN advisor_course_counts acc ON a.i_id = acc.advisor_id
JOIN max_courses mc ON acc.distinct_course_count = mc.max_count;