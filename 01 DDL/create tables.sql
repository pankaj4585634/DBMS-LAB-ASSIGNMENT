-- =====================================================
-- LAB 4: DDL - CREATE TABLES
-- Author: [Your Name]
-- Date: 2026-03-30
-- =====================================================

-- Drop tables if they exist (for clean setup)
DROP TABLE EMP CASCADE CONSTRAINTS;
DROP TABLE DEPT CASCADE CONSTRAINTS;

-- Create DEPT table
CREATE TABLE DEPT (
    deptno NUMBER(2) PRIMARY KEY,
    dname VARCHAR2(14),
    loc VARCHAR2(13)
);

-- Create EMP table with foreign keys
CREATE TABLE EMP (
    empno NUMBER(4) PRIMARY KEY,
    ename VARCHAR2(10),
    job VARCHAR2(9),
    mgr NUMBER(4),
    hiredate DATE,
    sal NUMBER(7,2),
    comm NUMBER(7,2),
    deptno NUMBER(2),
    CONSTRAINT fk_deptno FOREIGN KEY (deptno) REFERENCES DEPT(deptno),
    CONSTRAINT fk_mgr FOREIGN KEY (mgr) REFERENCES EMP(empno)
);

-- Verify creation
DESC DEPT;
DESC EMP;