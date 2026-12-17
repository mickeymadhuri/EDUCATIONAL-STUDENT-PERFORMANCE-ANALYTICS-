CREATE DATABASE Education_Analytics_DB;

USE Education_Analytics_DB;
CREATE TABLE student_staging (
    Student_ID VARCHAR(50),
    Student_Name VARCHAR(100),
    Age VARCHAR(50),
    Gender VARCHAR(50),
    Department VARCHAR(100),
    Course VARCHAR(100),
    Location VARCHAR(100),
    Enrollment_Date VARCHAR(50),
    Attendance_Percentage VARCHAR(50),
    Study_Hours_Per_Day VARCHAR(50),
    Assignment_Score VARCHAR(50),
    Exam_Score VARCHAR(50),
    Final_Score VARCHAR(50),
    Final_Grade VARCHAR(50),
    Pass_Status VARCHAR(50),
    Total_Fees VARCHAR(50),
    Fees_Paid VARCHAR(50),
    Fees_Pending VARCHAR(50),
    Scholarship VARCHAR(50),
    Extracurricular_Activities VARCHAR(50)
);
DESCRIBE student_staging;
SELECT COUNT(*) AS Total_Students
FROM student_staging;
SELECT *
FROM student_staging
LIMIT 10;
SELECT COUNT(*) AS Total_Students
FROM student_staging;
USE Education_Analytics_DB;

CREATE TABLE student_working AS
SELECT *
FROM student_staging;
SELECT COUNT(*) AS Total_Records
FROM student_working;
SELECT
    Student_ID,
    COUNT(*) AS Duplicate_Count
FROM student_working
GROUP BY Student_ID
HAVING COUNT(*) > 1;
SELECT
    Student_ID,
    Student_Name,
    Age,
    Gender,
    Department,
    Course,
    Location,
    Enrollment_Date,
    Attendance_Percentage,
    Study_Hours_Per_Day,
    Assignment_Score,
    Exam_Score,
    Final_Score,
    Final_Grade,
    Pass_Status,
    Total_Fees,
    Fees_Paid,
    Fees_Pending,
    Scholarship,
    Extracurricular_Activities,
    COUNT(*) AS Duplicate_Count
FROM student_working
GROUP BY
    Student_ID,
    Student_Name,
    Age,
    Gender,
    Department,
    Course,
    Location,
    Enrollment_Date,
    Attendance_Percentage,
    Study_Hours_Per_Day,
    Assignment_Score,
    Exam_Score,
    Final_Score,
    Final_Grade,
    Pass_Status,
    Total_Fees,
    Fees_Paid,
    Fees_Pending,
    Scholarship,
    Extracurricular_Activities
HAVING COUNT(*) > 1;
CREATE TABLE student_deduplicated AS
SELECT DISTINCT *
FROM student_working;
SELECT 'Original' AS Table_Name, COUNT(*) AS Total_Records
FROM student_staging

UNION ALL

SELECT 'Working', COUNT(*)
FROM student_working

UNION ALL

SELECT 'Deduplicated', COUNT(*)
FROM student_deduplicated;
USE Education_Analytics_DB;

CREATE TABLE student_cleaning AS
SELECT *
FROM student_deduplicated;
SELECT
    COUNT(*) AS Total_Records,
    SUM(Gender IS NULL OR TRIM(Gender) = '') AS Missing_Gender,
    SUM(Department IS NULL OR TRIM(Department) = '') AS Missing_Department,
    SUM(Attendance_Percentage IS NULL OR TRIM(Attendance_Percentage) = '') AS Missing_Attendance,
    SUM(Study_Hours_Per_Day IS NULL OR TRIM(Study_Hours_Per_Day) = '') AS Missing_Study_Hours,
    SUM(Exam_Score IS NULL OR TRIM(Exam_Score) = '') AS Missing_Exam_Score,
    SUM(Fees_Paid IS NULL OR TRIM(Fees_Paid) = '') AS Missing_Fees_Paid
FROM student_cleaning;
SELECT Gender, COUNT(*) AS Student_Count
FROM student_cleaning
GROUP BY Gender;
SELECT * 
FROM student_cleaning
LIMIT 5;
SHOW COLUMNS FROM student_cleaning;
SET SQL_SAFE_UPDATES = 0;
UPDATE student_cleaning
SET Department = UPPER(TRIM(Department));
UPDATE student_cleaning
SET Scholarship = CASE
    WHEN LOWER(TRIM(Scholarship)) IN ('y', 'yes') THEN 'Yes'
    WHEN LOWER(TRIM(Scholarship)) IN ('n', 'no') THEN 'No'
    ELSE NULLIF(TRIM(Scholarship), '')
END;
SELECT Scholarship, COUNT(*) AS Student_Count
FROM student_cleaning
GROUP BY Scholarship;
UPDATE student_cleaning
SET Pass_Status = CASE
    WHEN LOWER(TRIM(Pass_Status)) IN ('pass', 'p') THEN 'Pass'
    WHEN LOWER(TRIM(Pass_Status)) IN ('fail', 'f') THEN 'Fail'
    ELSE NULLIF(TRIM(Pass_Status), '')
END;
SELECT Student_ID, Student_Name, Age
FROM student_cleaning
WHERE Age IS NOT NULL
AND TRIM(Age) <> ''
AND (
    Age NOT REGEXP '^[0-9]+$'
    OR CAST(Age AS UNSIGNED) < 18
    OR CAST(Age AS UNSIGNED) > 60
);
SELECT COUNT(*) AS Invalid_Age_Count
FROM student_cleaning
WHERE Age IS NOT NULL
AND TRIM(Age) <> ''
AND (
    Age NOT REGEXP '^[0-9]+$'
    OR CAST(Age AS UNSIGNED) < 18
    OR CAST(Age AS UNSIGNED) > 60
);
UPDATE student_cleaning
SET Age = NULL
WHERE Age IS NOT NULL
AND TRIM(Age) <> ''
AND (
    Age NOT REGEXP '^[0-9]+$'
    OR CAST(Age AS UNSIGNED) < 18
    OR CAST(Age AS UNSIGNED) > 60
);
SELECT Student_ID, Student_Name, Attendance_Percentage
FROM student_cleaning
WHERE Attendance_Percentage IS NOT NULL
AND TRIM(Attendance_Percentage) <> ''
AND (
    Attendance_Percentage NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) < 0
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) > 100
);
SELECT COUNT(*) AS Invalid_Attendance_Count
FROM student_cleaning
WHERE Attendance_Percentage IS NOT NULL
AND TRIM(Attendance_Percentage) <> ''
AND (
    Attendance_Percentage NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) < 0
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) > 100
);
UPDATE student_cleaning
SET Attendance_Percentage = NULL
WHERE Attendance_Percentage IS NOT NULL
AND TRIM(Attendance_Percentage) <> ''
AND (
    Attendance_Percentage NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) < 0
    OR CAST(Attendance_Percentage AS DECIMAL(5,2)) > 100
);
SELECT Student_ID, Student_Name, Assignment_Score
FROM student_cleaning
WHERE Assignment_Score IS NOT NULL
AND TRIM(Assignment_Score) <> ''
AND (
    Assignment_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Assignment_Score AS DECIMAL(6,2)) < 0
    OR CAST(Assignment_Score AS DECIMAL(6,2)) > 100
);
SELECT Student_ID, Student_Name, Exam_Score
FROM student_cleaning
WHERE Exam_Score IS NOT NULL
AND TRIM(Exam_Score) <> ''
AND (
    Exam_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Exam_Score AS DECIMAL(6,2)) < 0
    OR CAST(Exam_Score AS DECIMAL(6,2)) > 100
);
SELECT
    SUM(
        CASE WHEN Assignment_Score IS NOT NULL
        AND TRIM(Assignment_Score) <> ''
        AND (
            Assignment_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
            OR CAST(Assignment_Score AS DECIMAL(6,2)) < 0
            OR CAST(Assignment_Score AS DECIMAL(6,2)) > 100
        ) THEN 1 ELSE 0 END
    ) AS Invalid_Assignment_Count,

    SUM(
        CASE WHEN Exam_Score IS NOT NULL
        AND TRIM(Exam_Score) <> ''
        AND (
            Exam_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
            OR CAST(Exam_Score AS DECIMAL(6,2)) < 0
            OR CAST(Exam_Score AS DECIMAL(6,2)) > 100
        ) THEN 1 ELSE 0 END
    ) AS Invalid_Exam_Count
FROM student_cleaning;
UPDATE student_cleaning
SET Assignment_Score = NULL
WHERE Assignment_Score IS NOT NULL
AND TRIM(Assignment_Score) <> ''
AND (
    Assignment_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Assignment_Score AS DECIMAL(6,2)) < 0
    OR CAST(Assignment_Score AS DECIMAL(6,2)) > 100
);
UPDATE student_cleaning
SET Exam_Score = NULL
WHERE Exam_Score IS NOT NULL
AND TRIM(Exam_Score) <> ''
AND (
    Exam_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Exam_Score AS DECIMAL(6,2)) < 0
    OR CAST(Exam_Score AS DECIMAL(6,2)) > 100
);
SELECT
    MIN(CAST(Assignment_Score AS DECIMAL(6,2))) AS Min_Assignment,
    MAX(CAST(Assignment_Score AS DECIMAL(6,2))) AS Max_Assignment,
    MIN(CAST(Exam_Score AS DECIMAL(6,2))) AS Min_Exam,
    MAX(CAST(Exam_Score AS DECIMAL(6,2))) AS Max_Exam
FROM student_cleaning;
SELECT Student_ID, Student_Name, Study_Hours_Per_Day
FROM student_cleaning
WHERE Study_Hours_Per_Day IS NOT NULL
AND TRIM(Study_Hours_Per_Day) <> ''
AND (
    Study_Hours_Per_Day NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) < 0
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) > 16
);
SELECT COUNT(*) AS Invalid_Study_Hours_Count
FROM student_cleaning
WHERE Study_Hours_Per_Day IS NOT NULL
AND TRIM(Study_Hours_Per_Day) <> ''
AND (
    Study_Hours_Per_Day NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) < 0
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) > 16
);
UPDATE student_cleaning
SET Study_Hours_Per_Day = NULL
WHERE Study_Hours_Per_Day IS NOT NULL
AND TRIM(Study_Hours_Per_Day) <> ''
AND (
    Study_Hours_Per_Day NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) < 0
    OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) > 16
);
SELECT
    Student_ID,
    Assignment_Score,
    Exam_Score,
    Final_Score,
    ROUND(
        CAST(Assignment_Score AS DECIMAL(6,2)) * 0.40 +
        CAST(Exam_Score AS DECIMAL(6,2)) * 0.60,
        2
    ) AS Expected_Final_Score
FROM student_cleaning
WHERE Assignment_Score REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND Exam_Score REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND (
    CAST(Assignment_Score AS DECIMAL(6,2)) BETWEEN 0 AND 100
    AND CAST(Exam_Score AS DECIMAL(6,2)) BETWEEN 0 AND 100
)
AND (
    Final_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Final_Score AS DECIMAL(6,2)) <>
       ROUND(
           CAST(Assignment_Score AS DECIMAL(6,2)) * 0.40 +
           CAST(Exam_Score AS DECIMAL(6,2)) * 0.60,
           2
       )
);
UPDATE student_cleaning
SET Final_Score = ROUND(
    CAST(Assignment_Score AS DECIMAL(6,2)) * 0.40 +
    CAST(Exam_Score AS DECIMAL(6,2)) * 0.60,
    2
)
WHERE Assignment_Score REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND Exam_Score REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND CAST(Assignment_Score AS DECIMAL(6,2)) BETWEEN 0 AND 100
AND CAST(Exam_Score AS DECIMAL(6,2)) BETWEEN 0 AND 100;
SELECT Final_Grade, COUNT(*) AS Student_Count
FROM student_cleaning
GROUP BY Final_Grade;
UPDATE student_cleaning
SET Final_Grade = CASE
    WHEN CAST(Final_Score AS DECIMAL(6,2)) >= 85 THEN 'A'
    WHEN CAST(Final_Score AS DECIMAL(6,2)) >= 70 THEN 'B'
    WHEN CAST(Final_Score AS DECIMAL(6,2)) >= 55 THEN 'C'
    WHEN CAST(Final_Score AS DECIMAL(6,2)) >= 40 THEN 'D'
    WHEN CAST(Final_Score AS DECIMAL(6,2)) >= 0 THEN 'F'
    ELSE NULL
END
WHERE Final_Score REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND CAST(Final_Score AS DECIMAL(6,2)) BETWEEN 0 AND 100;
SELECT Student_ID, Total_Fees, Fees_Paid, Fees_Pending
FROM student_cleaning
WHERE
    (Total_Fees IS NOT NULL AND TRIM(Total_Fees) <> ''
     AND (Total_Fees NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
          OR CAST(Total_Fees AS DECIMAL(10,2)) < 0))
 OR (Fees_Paid IS NOT NULL AND TRIM(Fees_Paid) <> ''
     AND (Fees_Paid NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
          OR CAST(Fees_Paid AS DECIMAL(10,2)) < 0))
 OR (Fees_Pending IS NOT NULL AND TRIM(Fees_Pending) <> ''
     AND (Fees_Pending NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
          OR CAST(Fees_Pending AS DECIMAL(10,2)) < 0));
          UPDATE student_cleaning
SET
    Total_Fees = CASE
        WHEN Total_Fees REGEXP '^[0-9]+(\\.[0-9]+)?$'
             AND CAST(Total_Fees AS DECIMAL(10,2)) >= 0
        THEN TRIM(Total_Fees)
        ELSE NULL
    END,
    Fees_Paid = CASE
        WHEN Fees_Paid REGEXP '^[0-9]+(\\.[0-9]+)?$'
             AND CAST(Fees_Paid AS DECIMAL(10,2)) >= 0
        THEN TRIM(Fees_Paid)
        ELSE NULL
    END,
    Fees_Pending = CASE
        WHEN Fees_Pending REGEXP '^[0-9]+(\\.[0-9]+)?$'
             AND CAST(Fees_Pending AS DECIMAL(10,2)) >= 0
        THEN TRIM(Fees_Pending)
        ELSE NULL
    END;
    SELECT
    Student_ID,
    Total_Fees,
    Fees_Paid,
    Fees_Pending,
    ROUND(
        CAST(Total_Fees AS DECIMAL(10,2)) -
        CAST(Fees_Paid AS DECIMAL(10,2)), 2
    ) AS Expected_Pending
FROM student_cleaning
WHERE Total_Fees REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND Fees_Paid REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND CAST(Total_Fees AS DECIMAL(10,2)) >= 0
AND CAST(Fees_Paid AS DECIMAL(10,2)) >= 0
AND CAST(Fees_Paid AS DECIMAL(10,2))
    <= CAST(Total_Fees AS DECIMAL(10,2))
AND (
    Fees_Pending NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    OR CAST(Fees_Pending AS DECIMAL(10,2)) <>
       ROUND(
           CAST(Total_Fees AS DECIMAL(10,2)) -
           CAST(Fees_Paid AS DECIMAL(10,2)), 2
       )
);
UPDATE student_cleaning
SET Fees_Pending = ROUND(
    CAST(Total_Fees AS DECIMAL(10,2)) -
    CAST(Fees_Paid AS DECIMAL(10,2)), 2
)
WHERE Total_Fees REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND Fees_Paid REGEXP '^[0-9]+(\\.[0-9]+)?$'
AND CAST(Total_Fees AS DECIMAL(10,2)) >= 0
AND CAST(Fees_Paid AS DECIMAL(10,2)) >= 0
AND CAST(Fees_Paid AS DECIMAL(10,2))
    <= CAST(Total_Fees AS DECIMAL(10,2));
    SELECT Enrollment_Date, COUNT(*) AS Date_Count
FROM student_cleaning
GROUP BY Enrollment_Date
ORDER BY Enrollment_Date;
SELECT
    Enrollment_Date AS Original_Date,
    CASE
        WHEN Enrollment_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(Enrollment_Date, '%Y-%m-%d')
        WHEN Enrollment_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(Enrollment_Date, '%d/%m/%Y')
        ELSE NULL
    END AS Standard_Date
FROM student_cleaning;
ALTER TABLE student_cleaning
ADD COLUMN Enrollment_Date_Clean DATE;
UPDATE student_cleaning
SET Enrollment_Date_Clean =
    CASE
        WHEN Enrollment_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(Enrollment_Date, '%Y-%m-%d')
        WHEN Enrollment_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(Enrollment_Date, '%d/%m/%Y')
        ELSE NULL
    END;
    SELECT Enrollment_Date, Enrollment_Date_Clean
FROM student_cleaning
LIMIT 20;
SELECT
    COUNT(*) AS Total_Students,
    SUM(Student_Name IS NULL OR TRIM(Student_Name) = '') AS Missing_Name,
    SUM(Age IS NULL OR TRIM(Age) = '') AS Missing_Age,
    SUM(Gender IS NULL OR TRIM(Gender) = '') AS Missing_Gender,
    SUM(Department IS NULL OR TRIM(Department) = '') AS Missing_Department,
    SUM(Attendance_Percentage IS NULL OR TRIM(Attendance_Percentage) = '') AS Missing_Attendance,
    SUM(Study_Hours_Per_Day IS NULL OR TRIM(Study_Hours_Per_Day) = '') AS Missing_Study_Hours,
    SUM(Assignment_Score IS NULL OR TRIM(Assignment_Score) = '') AS Missing_Assignment,
    SUM(Exam_Score IS NULL OR TRIM(Exam_Score) = '') AS Missing_Exam,
    SUM(Fees_Paid IS NULL OR TRIM(Fees_Paid) = '') AS Missing_Fees_Paid
FROM student_cleaning;
SELECT Enrollment_Date, COUNT(*) AS Date_Count
FROM student_cleaning
GROUP BY Enrollment_Date
ORDER BY Enrollment_Date;
SELECT
    Enrollment_Date AS Original_Date,
    CASE
        WHEN Enrollment_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(Enrollment_Date, '%Y-%m-%d')

        WHEN Enrollment_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(Enrollment_Date, '%d/%m/%Y')

        ELSE NULL
    END AS Standard_Date
FROM student_cleaning;
ALTER TABLE student_cleaning
ADD COLUMN Enrollment_Date_Clean DATE;
SHOW COLUMNS FROM student_cleaning;
UPDATE student_cleaning
SET Enrollment_Date_Clean =
    CASE
        WHEN Enrollment_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(Enrollment_Date, '%Y-%m-%d')

        WHEN Enrollment_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(Enrollment_Date, '%d/%m/%Y')

        ELSE NULL
    END;
    USE Education_Analytics_DB;
    ALTER TABLE student_cleaning
ADD COLUMN Enrollment_Date_Clean DATE;
SHOW COLUMNS FROM student_cleaning;
UPDATE student_cleaning
SET Enrollment_Date_Clean =
    CASE
        WHEN Enrollment_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(Enrollment_Date, '%Y-%m-%d')

        WHEN Enrollment_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(Enrollment_Date, '%d/%m/%Y')

        ELSE NULL
    END;
    SELECT
    Enrollment_Date,
    Enrollment_Date_Clean
FROM student_cleaning
LIMIT 20;
SELECT
    COUNT(*) AS Total_Students,
    SUM(Enrollment_Date_Clean IS NULL) AS Missing_Or_Invalid_Dates
FROM student_cleaning;
SELECT
    COUNT(*) AS Total_Students,
    SUM(Student_Name IS NULL OR TRIM(Student_Name) = '') AS Missing_Name,
    SUM(Age IS NULL OR TRIM(Age) = '') AS Missing_Age,
    SUM(Gender IS NULL OR TRIM(Gender) = '') AS Missing_Gender,
    SUM(Department IS NULL OR TRIM(Department) = '') AS Missing_Department,
    SUM(Course IS NULL OR TRIM(Course) = '') AS Missing_Course,
    SUM(Location IS NULL OR TRIM(Location) = '') AS Missing_Location,
    SUM(Attendance_Percentage IS NULL OR TRIM(Attendance_Percentage) = '') AS Missing_Attendance,
    SUM(Study_Hours_Per_Day IS NULL OR TRIM(Study_Hours_Per_Day) = '') AS Missing_Study_Hours,
    SUM(Assignment_Score IS NULL OR TRIM(Assignment_Score) = '') AS Missing_Assignment,
    SUM(Exam_Score IS NULL OR TRIM(Exam_Score) = '') AS Missing_Exam,
    SUM(Fees_Paid IS NULL OR TRIM(Fees_Paid) = '') AS Missing_Fees_Paid,
    SUM(Enrollment_Date_Clean IS NULL) AS Missing_Enrollment_Date
FROM student_cleaning;
SELECT Student_ID, Student_Name, Course, Location
FROM student_cleaning
WHERE Student_Name IS NULL
   OR TRIM(Student_Name) = ''
   OR Course IS NULL
   OR TRIM(Course) = ''
   OR Location IS NULL
   OR TRIM(Location) = '';
   SELECT COUNT(*) AS Total_Records
FROM student_cleaning;
CREATE TABLE student_final_cleaned AS
SELECT
    Student_ID,
    Student_Name,
    Age,
    Gender,
    Department,
    Course,
    Location,
    Enrollment_Date_Clean AS Enrollment_Date,
    Attendance_Percentage,
    Study_Hours_Per_Day,
    Assignment_Score,
    Exam_Score,
    Final_Score,
    Final_Grade,
    Pass_Status,
    Total_Fees,
    Fees_Paid,
    Fees_Pending,
    Scholarship,
    Extracurricular_Activities
FROM student_cleaning;
SELECT
    COUNT(*) AS Total_Students,
    SUM(Student_Name IS NULL OR TRIM(Student_Name) = '') AS Missing_Name,
    SUM(Age IS NULL OR TRIM(Age) = '') AS Missing_Age,
    SUM(Gender IS NULL OR TRIM(Gender) = '') AS Missing_Gender,
    SUM(Department IS NULL OR TRIM(Department) = '') AS Missing_Department,
    SUM(Course IS NULL OR TRIM(Course) = '') AS Missing_Course,
    SUM(Location IS NULL OR TRIM(Location) = '') AS Missing_Location,
    SUM(Attendance_Percentage IS NULL OR TRIM(Attendance_Percentage) = '') AS Missing_Attendance,
    SUM(Study_Hours_Per_Day IS NULL OR TRIM(Study_Hours_Per_Day) = '') AS Missing_Study_Hours,
    SUM(Assignment_Score IS NULL OR TRIM(Assignment_Score) = '') AS Missing_Assignment,
    SUM(Exam_Score IS NULL OR TRIM(Exam_Score) = '') AS Missing_Exam,
    SUM(Fees_Paid IS NULL OR TRIM(Fees_Paid) = '') AS Missing_Fees_Paid,
    SUM(Enrollment_Date_Clean IS NULL) AS Missing_Enrollment_Date
FROM student_cleaning;
SELECT COUNT(*) AS Total_Records
FROM student_cleaning;
USE Education_Analytics_DB;

CREATE TABLE student_final_cleaned AS
SELECT
    Student_ID,
    Student_Name,
    Age,
    Gender,
    Department,
    Course,
    Location,
    Enrollment_Date_Clean AS Enrollment_Date,
    Attendance_Percentage,
    Study_Hours_Per_Day,
    Assignment_Score,
    Exam_Score,
    Final_Score,
    Final_Grade,
    Pass_Status,
    Total_Fees,
    Fees_Paid,
    Fees_Pending,
    Scholarship,
    Extracurricular_Activities
FROM student_cleaning;
SELECT COUNT(*) AS Total_Records
FROM student_final_cleaned;
SELECT *
FROM student_final_cleaned
LIMIT 10;
DESCRIBE student_final_cleaned;
SELECT COUNT(*) AS Total_Records
FROM student_final_cleaned;
DESCRIBE student_final_cleaned;
SELECT
    SUM(Age IS NOT NULL AND Age NOT REGEXP '^[0-9]+$') AS Invalid_Age,
    SUM(Attendance_Percentage IS NOT NULL AND Attendance_Percentage NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Attendance,
    SUM(Study_Hours_Per_Day IS NOT NULL AND Study_Hours_Per_Day NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Study_Hours,
    SUM(Assignment_Score IS NOT NULL AND Assignment_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Assignment,
    SUM(Exam_Score IS NOT NULL AND Exam_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Exam,
    SUM(Final_Score IS NOT NULL AND Final_Score NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Final_Score,
    SUM(Total_Fees IS NOT NULL AND Total_Fees NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Total_Fees,
    SUM(Fees_Paid IS NOT NULL AND Fees_Paid NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Fees_Paid,
    SUM(Fees_Pending IS NOT NULL AND Fees_Pending NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS Invalid_Fees_Pending
FROM student_final_cleaned;
SELECT Student_ID, Attendance_Percentage
FROM student_final_cleaned
WHERE Attendance_Percentage IS NOT NULL
AND Attendance_Percentage NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
SELECT Student_ID, Study_Hours_Per_Day
FROM student_final_cleaned
WHERE Study_Hours_Per_Day IS NOT NULL
AND Study_Hours_Per_Day NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
SELECT Student_ID, Assignment_Score
FROM student_final_cleaned
WHERE Assignment_Score IS NOT NULL
AND Assignment_Score NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
SELECT Student_ID, Exam_Score
FROM student_final_cleaned
WHERE Exam_Score IS NOT NULL
AND Exam_Score NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
UPDATE student_final_cleaned
SET
    Attendance_Percentage =
    CASE
        WHEN TRIM(Attendance_Percentage) = ''
          OR Attendance_Percentage NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
          OR CAST(Attendance_Percentage AS DECIMAL(6,2)) NOT BETWEEN 0 AND 100
        THEN NULL
        ELSE TRIM(Attendance_Percentage)
    END,

    Study_Hours_Per_Day =
    CASE
        WHEN TRIM(Study_Hours_Per_Day) = ''
          OR Study_Hours_Per_Day NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
          OR CAST(Study_Hours_Per_Day AS DECIMAL(6,2)) NOT BETWEEN 0 AND 16
        THEN NULL
        ELSE TRIM(Study_Hours_Per_Day)
    END,

    Assignment_Score =
    CASE
        WHEN TRIM(Assignment_Score) = ''
          OR Assignment_Score NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
          OR CAST(Assignment_Score AS DECIMAL(6,2)) NOT BETWEEN 0 AND 100
        THEN NULL
        ELSE TRIM(Assignment_Score)
    END,

    Exam_Score =
    CASE
        WHEN TRIM(Exam_Score) = ''
          OR Exam_Score NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
          OR CAST(Exam_Score AS DECIMAL(6,2)) NOT BETWEEN 0 AND 100
        THEN NULL
        ELSE TRIM(Exam_Score)
    END;
    ALTER TABLE student_final_cleaned

MODIFY Age INT,

MODIFY Attendance_Percentage DECIMAL(5,2),

MODIFY Study_Hours_Per_Day DECIMAL(5,2),

MODIFY Assignment_Score DECIMAL(5,2),

MODIFY Exam_Score DECIMAL(5,2),

MODIFY Final_Score DECIMAL(5,2),

MODIFY Total_Fees DECIMAL(12,2),

MODIFY Fees_Paid DECIMAL(12,2),

MODIFY Fees_Pending DECIMAL(12,2);
DESCRIBE student_final_cleaned;
SELECT *
FROM student_final_cleaned;
USE Education_Analytics_DB;

SELECT *
FROM student_final_cleaned;