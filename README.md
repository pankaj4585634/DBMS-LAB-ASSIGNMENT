# PL/SQL Lab 4: Employee Database Operations

## 📋 Objectives
- Perform update, delete, aggregate, and view operations on Employee database
- Apply subqueries on Employee database
- Implement Exception Handling in PL/SQL
- Implement Cursors in PL/SQL
- Implement Functions in PL/SQL
- Implement Packages in PL/SQL
- Create and execute Procedures in PL/SQL
- Implement Triggers in PL/SQL

## 🗄️ Database Schema

### DEPT Table
| Column | Type | Description |
|--------|------|-------------|
| deptno | NUMBER(2) | Primary Key |
| dname | VARCHAR2(14) | Department Name |
| loc | VARCHAR2(13) | Location |

### EMP Table
| Column | Type | Description |
|--------|------|-------------|
| empno | NUMBER(4) | Primary Key |
| ename | VARCHAR2(10) | Employee Name |
| job | VARCHAR2(9) | Job Title |
| mgr | NUMBER(4) | Manager ID (FK) |
| hiredate | DATE | Hire Date |
| sal | NUMBER(7,2) | Salary |
| comm | NUMBER(7,2) | Commission |
| deptno | NUMBER(2) | Department ID (FK) |

## 📂 Repository Structure