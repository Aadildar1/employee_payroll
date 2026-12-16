# Employee Payroll Management System

SQL mini project · Siddaganga Institute of Technology · CSE-C1 · Team 1  
Under the guidance of Ms. Divya

The database stores departments, employees and monthly salary entries. It calculates gross and net pay, reports department totals, identifies missing salary records and ranks employees within each department.

## Run in MySQL Workbench

1. Connect to a MySQL 8.0.16+ server using an account with permission to create databases and views.
2. Use a fresh instance where the database `employee_payroll` does not already exist. The script creates it and is intended to run once.
3. Open [Payroll.sql](Payroll.sql) using File → Open SQL Script. Execute the whole file with no text selected.
4. Review the result tabs for the ten core queries and the bonus RANK() query. Query 9 uses the current date, so its output changes over time.

## Check the sample results

The dataset has 4 departments, 8 employees and 15 salary entries. November 2026 has 7 entries with total net pay of INR 452,000. Employee 108 has no November record.

Sample calculations and constraints were cross-checked with SQLite adaptations. Direct MySQL execution remains unverified.

## Database design

![Chen ER diagram](ER-Diagram.png)

## Report

[PDF](Payroll_CSE-C1.pdf) · [Editable Word document](Payroll_CSE-C1.docx)
