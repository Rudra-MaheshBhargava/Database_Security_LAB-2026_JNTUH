-- Assignment - 2.b (Complete Code)
USE university;

-- Disable safe update mode for this session
SET SQL_SAFE_UPDATES = 0;

-- 1. Find the id and title of all courses which do not require any prerequisites.
SELECT course_id, title 
FROM course 
WHERE course_id NOT IN (SELECT course_id FROM prereq);

-- 2. Find the names of students who have not taken any CSE dept courses.
SELECT name 
FROM student 
WHERE ID NOT IN (
    SELECT t.ID 
    FROM takes t 
    JOIN course c ON t.course_id = c.course_id 
    WHERE c.dept_name = 'CSE'
);

-- 3. Write SQL update queries to perform the following:

-- (i) Give a 10% hike to all instructors.
UPDATE instructor 
SET salary = salary * 1.10
WHERE ID IS NOT NULL;

SELECT * FROM instructor;

-- (ii) Increase the tot_cred of all students who have taken 'Data Structures'
-- by the number of credits associated with that course.
UPDATE student s
SET s.tot_cred = s.tot_cred + (
    SELECT DISTINCT c.credits 
    FROM takes t 
    JOIN course c ON t.course_id = c.course_id 
    WHERE t.ID = s.ID AND c.title = 'Data Structures'
)
WHERE s.ID IN (
    SELECT t.ID 
    FROM takes t 
    JOIN course c ON t.course_id = c.course_id 
    WHERE c.title = 'Data Structures'
);

SELECT * FROM student;

-- (iii) For all instructors who are advisors of at least 2 students, increase their salary by 50000.
UPDATE instructor 
SET salary = salary + 50000 
WHERE ID IN (
    SELECT i_id 
    FROM advisor 
    GROUP BY i_id 
    HAVING COUNT(s_id) >= 2
);

SELECT * FROM instructor;

-- (iv) Set the credits to 2 for all courses which have less than 5 students taking them.
UPDATE course 
SET credits = 2 
WHERE course_id IN (
    SELECT course_id FROM (
        SELECT c.course_id 
        FROM course c 
        LEFT JOIN takes t ON c.course_id = t.course_id 
        GROUP BY c.course_id 
        HAVING COUNT(t.ID) < 5
    ) AS low_enrollment_courses
);

SELECT * FROM course;

-- Re-enable safe update mode
SET SQL_SAFE_UPDATES = 1;
