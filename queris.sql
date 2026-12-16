CREATE DATABASE employee_payroll;
USE employee_payroll;
 
-- 1. Department Table
CREATE TABLE Department (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);
 
-- 2. Employee Table
CREATE TABLE Employee (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    designation VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL,
    CONSTRAINT fk_emp_dept
        FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
 
-- 3. Salary Table
CREATE TABLE Salary (
    salary_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    pay_month CHAR(7) NOT NULL, -- Format: 'YYYY-MM'
    basic DECIMAL(10, 2) NOT NULL,
    allowance DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    deduction DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_sal_emp
        FOREIGN KEY (emp_id) REFERENCES Employee(emp_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_basic_positive CHECK (basic > 0),
    CONSTRAINT chk_allowance_non_neg CHECK (allowance >= 0),
    CONSTRAINT chk_deduction_non_neg CHECK (deduction >= 0),
    CONSTRAINT chk_deduction_lt_gross CHECK (deduction < basic + allowance),
    CONSTRAINT uq_emp_month UNIQUE (emp_id, pay_month)
);

INSERT INTO Department (dept_id, dept_name) VALUES
(1, 'Engineering'),
(2, 'Finance'),
(3, 'Human Resources'),
(4, 'Marketing');
 
INSERT INTO Employee (emp_id, name, dept_id, designation, join_date) VALUES
(101, 'Aarav Sharma',   1, 'Senior Engineer',    '2022-03-15'),
(102, 'Diya Patel',     1, 'Backend Engineer',   '2025-06-10'),
(103, 'Kabir Verma',    1, 'Frontend Engineer',  '2025-09-01'),
(104, 'Meera Nair',     2, 'Finance Manager',    '2021-11-20'),
(105, 'Rohan Kulkarni', 2, 'Financial Analyst',  '2026-01-12'),
(106, 'Ananya Iyer',    3, 'HR Specialist',      '2023-07-05'),
(107, 'Vikram Singh',   4, 'Marketing Lead',     '2024-02-18'),
(108, 'Sneha Reddy',    4, 'Content Strategist', '2026-04-22');
 
-- October 2026 salaries (all 8 employees)
INSERT INTO Salary (emp_id, pay_month, basic, allowance, deduction) VALUES
(101, '2026-10', 75000.00, 15000.00, 5000.00),
(102, '2026-10', 65000.00, 12000.00, 5000.00),
(103, '2026-10', 62000.00, 14000.00, 4000.00),
(104, '2026-10', 58000.00, 11000.00, 4000.00),
(105, '2026-10', 52000.00,  9000.00, 3000.00),
(106, '2026-10', 48000.00,  7000.00, 3000.00),
(107, '2026-10', 45000.00,  6000.00, 3000.00),
(108, '2026-10', 42000.00,  5000.00, 2000.00);
 
-- November 2026 salaries (emp_id 108 omitted to test Query 6)
INSERT INTO Salary (emp_id, pay_month, basic, allowance, deduction) VALUES
(101, '2026-11', 75000.00, 15000.00, 5000.00),
(102, '2026-11', 65000.00, 12000.00, 5000.00),
(103, '2026-11', 62000.00, 14000.00, 4000.00),
(104, '2026-11', 58000.00, 11000.00, 4000.00),
(105, '2026-11', 52000.00,  9000.00, 3000.00),
(106, '2026-11', 48000.00,  7000.00, 3000.00),
(107, '2026-11', 45000.00,  6000.00, 3000.00);

-- Query 1
SELECT e.emp_id, e.name, e.designation, e.join_date
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'Engineering'
ORDER BY e.name ASC;

-- Query 2
SELECT e.emp_id, e.name, '2026-11' AS pay_month, s.basic, s.allowance, s.deduction,
       (s.basic + s.allowance) AS gross_salary,
       (s.basic + s.allowance - s.deduction) AS net_salary
FROM Employee e
LEFT JOIN Salary s ON e.emp_id = s.emp_id AND s.pay_month = '2026-11'
ORDER BY e.emp_id;

-- Query 3
SELECT d.dept_name,
       COUNT(e.emp_id) AS employee_count,
       SUM(s.basic + s.allowance - s.deduction) AS total_net_salary
FROM Department d
INNER JOIN Employee e ON d.dept_id = e.dept_id
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
GROUP BY d.dept_id, d.dept_name
ORDER BY total_net_salary DESC;

-- Query 4
SELECT d.dept_name,
       ROUND(AVG(s.basic + s.allowance - s.deduction), 2) AS avg_net_salary
FROM Department d
INNER JOIN Employee e ON d.dept_id = e.dept_id
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
GROUP BY d.dept_id, d.dept_name
HAVING AVG(s.basic + s.allowance - s.deduction) > 60000
ORDER BY avg_net_salary DESC;

-- Query 5
SELECT e.name AS employee_name, d.dept_name AS department, s.pay_month,
       (s.basic + s.allowance - s.deduction) AS net_salary
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
ORDER BY e.emp_id;

-- Query 6
SELECT e.emp_id, e.name, e.designation
FROM Employee e
LEFT JOIN Salary s
    ON e.emp_id = s.emp_id
    AND s.pay_month = '2026-11'
WHERE s.salary_id IS NULL;

-- Query 7
SELECT e.emp_id, e.name, s.pay_month,
       (s.basic + s.allowance - s.deduction) AS net_salary
FROM Employee e
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
  AND (s.basic + s.allowance - s.deduction) = (
      SELECT MAX(basic + allowance - deduction)
      FROM Salary
      WHERE pay_month = '2026-11'
  );

-- Query 8
SELECT e.emp_id, e.name, s.pay_month,
       (s.basic + s.allowance - s.deduction) AS net_salary
FROM Employee e
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
  AND (s.basic + s.allowance - s.deduction) > (
      SELECT AVG(basic + allowance - deduction)
      FROM Salary
      WHERE pay_month = '2026-11'
  )
ORDER BY net_salary DESC, e.emp_id;

-- Query 9
SELECT emp_id, name, designation, join_date
FROM Employee
WHERE join_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 2 YEAR) AND CURDATE()
ORDER BY join_date DESC;

-- Query 10
CREATE OR REPLACE VIEW vw_monthly_payslip AS
SELECT s.salary_id, e.emp_id, e.name AS employee_name, e.designation,
       d.dept_name AS department, s.pay_month, s.basic, s.allowance,
       (s.basic + s.allowance) AS gross_salary,
       s.deduction,
       (s.basic + s.allowance - s.deduction) AS net_salary
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
INNER JOIN Salary s ON e.emp_id = s.emp_id;
 
-- Querying the payslip view for November 2026:
SELECT emp_id, employee_name, department, pay_month,
       gross_salary, deduction, net_salary
FROM vw_monthly_payslip
WHERE pay_month = '2026-11'
ORDER BY emp_id;

-- Query 11
SELECT d.dept_name, e.name AS employee_name,
       (s.basic + s.allowance - s.deduction) AS net_salary,
       RANK() OVER (
           PARTITION BY d.dept_id
           ORDER BY (s.basic + s.allowance - s.deduction) DESC
       ) AS dept_salary_rank
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
INNER JOIN Salary s ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-11'
ORDER BY d.dept_id, dept_salary_rank, e.name;