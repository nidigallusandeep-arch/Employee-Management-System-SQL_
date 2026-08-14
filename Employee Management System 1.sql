
# SQL Project : Employee Management System

-- Objective:-  Develop a SQL-based Employee Management System to efficiently manage employee records and organizational data.
-- Store and manage employee, department, salary, leave, qualification, and payroll information using relational database concepts.
-- Perform SQL analysis to generate business insights and support data-driven decision-making.



-- Table 1: Job Department
create database Management;
use Management;

CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);

select * from JobDepartment;

-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

select * from salarybonus;

-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
select * from Employee;

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

select * from Qualification;

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

select * from leaves;


-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);



select * from payroll;
select* from employee;
select * from JobDepartment;
select * from leaves;
select * from Qualification;
select * from salarybonus;


# Analysis Questions
-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
select count(*) as total_employee
from employee;

# 2.Which departments have the highest number of employees?
SELECT 
    jd.jobdept AS department_name,
    COUNT(e.emp_ID) AS total_employees
FROM JobDepartment jd
JOIN Employee e
    ON jd.Job_ID = e.Job_ID
GROUP BY jd.jobdept
ORDER BY total_employees DESC;


-- 3.What is the average salary per department?
SELECT
    j.jobdept AS department_name,
    ROUND(AVG(sb.amount), 2) AS average_salary
FROM JobDepartment j
JOIN Employee e
    ON j.Job_ID = e.Job_ID
JOIN SalaryBonus sb
    ON j.Job_ID = sb.Job_ID
GROUP BY j.jobdept
ORDER BY average_salary DESC;

# 4.Who are the top 5 highest-paid employees?
SELECT
    e.emp_ID,
    CONCAT(e.firstname, ' ', e.lastname) AS employee_name,
    jd.jobdept AS department,
    sb.amount AS salary
FROM Employee e
JOIN JobDepartment jd
    ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
    ON e.Job_ID = sb.Job_ID
ORDER BY sb.amount DESC
LIMIT 5;

# 5.What is the total salary expenditure across the company?
select sum(sb.amount) as  total_salary_expenditure
from employee e
join salarybonus sb
on e.job_id=sb.job_id;

# 2. JOB ROLE AND DEPARTMENT ANALYSIS

-- 6 How many different job roles exist in each department?
SELECT
    jobdept AS department_name,
    COUNT(DISTINCT name) AS total_job_roles
FROM JobDepartment
GROUP BY jobdept
ORDER BY total_job_roles DESC;

-- 7. What is the average salary range per department?
SELECT
    jobdept AS department_name,
    ROUND(
        AVG(
            (
                CAST(SUBSTRING_INDEX(salaryrange, '-', 1) AS DECIMAL(10,2)) +
                CAST(SUBSTRING_INDEX(salaryrange, '-', -1) AS DECIMAL(10,2))
            ) / 2
        ),
        2
    ) AS average_salary
FROM JobDepartment
GROUP BY jobdept
ORDER BY average_salary DESC;


-- 8.Which job roles offer the highest salary?
SELECT
    jd.name AS job_role,
    jd.jobdept AS department,
    sb.amount AS salary
FROM JobDepartment jd
JOIN SalaryBonus sb
    ON jd.Job_ID = sb.Job_ID
ORDER BY sb.amount DESC;

# 9.Which departments have the highest total salary allocation?
SELECT
    jd.jobdept AS department_name,
    SUM(sb.amount) AS total_salary_allocation
FROM Employee e
JOIN JobDepartment jd
    ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
    ON e.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_salary_allocation DESC;


# 3. QUALIFICATION AND SKILLS ANALYSIS
-- 10.How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT Emp_ID) AS employees_with_qualification
FROM Qualification;

#11.Which positions require the most qualifications?
SELECT
    Position,
    COUNT(*) AS total_qualifications
FROM Qualification
GROUP BY Position
ORDER BY total_qualifications DESC;

# 12.Which employees have the highest number of qualifications?
SELECT
    e.emp_ID,
    CONCAT(e.firstname, ' ', e.lastname) AS employee_name,
    COUNT(q.QualID) AS total_qualifications
FROM Employee e
JOIN Qualification q
    ON e.emp_ID = q.Emp_ID
GROUP BY
    e.emp_ID,
    e.firstname,
    e.lastname
ORDER BY total_qualifications DESC;

# 13. LEAVE AND ABSENCE PATTERNS
-- 1.Which year had the most employees taking leaves?
SELECT
    YEAR(date) AS leave_year,
    COUNT(DISTINCT emp_ID) AS employees_on_leave
FROM Leaves
GROUP BY YEAR(date)
ORDER BY employees_on_leave DESC;

-- 14.What is the average number of leave days taken by its employees per department?
SELECT
    jd.jobdept AS department_name,
    ROUND(COUNT(l.leave_ID) * 1.0 / COUNT(DISTINCT e.emp_ID), 2) AS avg_leave_records_per_employee
FROM JobDepartment jd
JOIN Employee e
    ON jd.Job_ID = e.Job_ID
LEFT JOIN Leaves l
    ON e.emp_ID = l.emp_ID
GROUP BY jd.jobdept
ORDER BY avg_leave_records_per_employee DESC;

-- 15.Which employees have taken the most leaves?
SELECT
    e.emp_ID,
    CONCAT(e.firstname, ' ', e.lastname) AS employee_name,
    COUNT(l.leave_ID) AS total_leaves
FROM Employee e
JOIN Leaves l
    ON e.emp_ID = l.emp_ID
GROUP BY
    e.emp_ID,
    e.firstname,
    e.lastname
ORDER BY total_leaves DESC;

-- 16.What is the total number of leave days taken company-wide?
SELECT COUNT(*) AS total_leave_days
FROM Leaves;

-- 17.How do leave days correlate with payroll amounts?
SELECT
    e.emp_ID,
    CONCAT(e.firstname, ' ', e.lastname) AS employee_name,
    COUNT(l.leave_ID) AS total_leaves,
    p.total_amount AS payroll_amount
FROM Employee e
LEFT JOIN Leaves l
    ON e.emp_ID = l.emp_ID
JOIN Payroll p
    ON e.emp_ID = p.emp_ID
GROUP BY
    e.emp_ID,
    e.firstname,
    e.lastname,
    p.total_amount
ORDER BY total_leaves DESC;

-- 18. PAYROLL AND COMPENSATION ANALYSIS

-- 1.What is the total monthly payroll processed?
SELECT
    DATE_FORMAT(date, '%Y-%m') AS payroll_month,
    SUM(total_amount) AS total_monthly_payroll
FROM Payroll
GROUP BY DATE_FORMAT(date, '%Y-%m')
ORDER BY payroll_month;


-- 19.What is the average bonus given per department?
SELECT
    jd.jobdept AS department_name,
    ROUND(AVG(sb.bonus), 2) AS average_bonus
FROM Employee e
JOIN JobDepartment jd
    ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
    ON e.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY average_bonus DESC;

-- 20.Which department receives the highest total bonuses?
SELECT
    jd.jobdept AS department_name,
    SUM(sb.bonus) AS total_bonus
FROM Employee e
JOIN JobDepartment jd
    ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
    ON e.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_bonus DESC;

-- 21.What is the average value of total_amount after considering leave deductions?
SELECT
    ROUND(AVG(total_amount), 2) AS average_net_payroll
FROM Payroll;


-- Observation:
-- The average net payroll is 46,300.00.
-- This represents the average amount paid to employees after payroll calculations. 
-- It provides an overview of the company's average payroll expense per employee


-- Recommendations:
-- Improve the salary structure by reviewing departments with lower average salaries, such as HR and Marketing. 
-- Maintain a balanced workforce by evaluating departments with fewer employees and job roles, such as Legal. 
-- Introduce a performance-based bonus system to reward high-performing employees fairly. 
-- Track leave patterns regularly to improve workforce planning and employee productivity. 
-- Validate and update salary range data to ensure accurate salary analysis and reporting. 
-- Build interactive dashboards using Power BI or Tableau to monitor employee, payroll, and department performance in real time. 
-- Perform regular data quality checks to keep employee, qualification, and payroll records accurate and up to date.


-- Conclusion
-- The Employee Management System was successfully developed using SQL to manage employee, 
 -- department, salary, qualification, leave, and payroll data. The project generated valuable insights into workforce distribution,
-- salary allocation, and payroll management through SQL analysis. It demonstrates the effective use of SQL for database design, 
 -- data management, and business decision-making, making it a strong portfolio project for Data Analytics.



































