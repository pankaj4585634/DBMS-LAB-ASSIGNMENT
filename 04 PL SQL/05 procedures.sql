-- =====================================================
-- LAB 4: PROCEDURES
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: Procedures with IN, OUT, IN OUT parameters
-- =====================================================

SET SERVEROUTPUT ON;

-- =====================================================
-- Procedure 1: Insert Employee with IN and OUT parameters
-- =====================================================
CREATE OR REPLACE PROCEDURE insert_emp_proc(
    p_empno IN NUMBER,
    p_ename IN VARCHAR2,
    p_job IN VARCHAR2,
    p_mgr IN NUMBER,
    p_sal IN NUMBER,
    p_deptno IN NUMBER,
    p_status OUT VARCHAR2,
    p_new_empno OUT NUMBER
) IS
BEGIN
    p_new_empno := p_empno;
    
    INSERT INTO EMP (empno, ename, job, mgr, hiredate, sal, deptno)
    VALUES (p_empno, p_ename, p_job, p_mgr, SYSDATE, p_sal, p_deptno);
    
    p_status := 'SUCCESS: Employee ' || p_ename || ' inserted with ID ' || p_empno;
    COMMIT;
    
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        p_status := 'ERROR: Duplicate employee number ' || p_empno;
        p_new_empno := NULL;
        ROLLBACK;
    WHEN OTHERS THEN
        p_status := 'ERROR: ' || SQLERRM;
        p_new_empno := NULL;
        ROLLBACK;
END;
/

-- =====================================================
-- Procedure 2: Update Salary with IN OUT parameters
-- =====================================================
CREATE OR REPLACE PROCEDURE update_salary_proc(
    p_empno IN NUMBER,
    p_increase_percent IN NUMBER,
    p_old_sal OUT NUMBER,
    p_new_sal IN OUT NUMBER
) IS
BEGIN
    SELECT sal INTO p_old_sal 
    FROM EMP 
    WHERE empno = p_empno;
    
    p_new_sal := p_old_sal * (1 + p_increase_percent/100);
    
    UPDATE EMP SET sal = p_new_sal 
    WHERE empno = p_empno;
    
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Employee not found!');
    END IF;
    
    COMMIT;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_old_sal := 0;
        p_new_sal := 0;
        DBMS_OUTPUT.PUT_LINE('ERROR: Employee ' || p_empno || ' not found!');
END;
/

-- =====================================================
-- Procedure 3: Display Employee Details (Multiple OUT)
-- =====================================================
CREATE OR REPLACE PROCEDURE get_emp_details_proc(
    p_empno IN NUMBER,
    p_ename OUT VARCHAR2,
    p_job OUT VARCHAR2,
    p_sal OUT NUMBER,
    p_dept_name OUT VARCHAR2,
    p_exists OUT BOOLEAN
) IS
BEGIN
    SELECT e.ename, e.job, e.sal, d.dname
    INTO p_ename, p_job, p_sal, p_dept_name
    FROM EMP e
    JOIN DEPT d ON e.deptno = d.deptno
    WHERE e.empno = p_empno;
    
    p_exists := TRUE;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_ename := NULL;
        p_job := NULL;
        p_sal := NULL;
        p_dept_name := NULL;
        p_exists := FALSE;
END;
/

-- =====================================================
-- Procedure 4: Transfer Employee to Another Department
-- =====================================================
CREATE OR REPLACE PROCEDURE transfer_employee_proc(
    p_empno IN NUMBER,
    p_new_deptno IN NUMBER,
    p_old_deptno OUT NUMBER,
    p_transfer_status IN OUT VARCHAR2
) IS
BEGIN
    SELECT deptno INTO p_old_deptno
    FROM EMP WHERE empno = p_empno;
    
    UPDATE EMP SET deptno = p_new_deptno
    WHERE empno = p_empno;
    
    p_transfer_status := 'SUCCESS: Transferred from dept ' || 
                         p_old_deptno || ' to dept ' || p_new_deptno;
    
    COMMIT;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_transfer_status := 'ERROR: Employee not found';
        p_old_deptno := NULL;
END;
/

-- =====================================================
-- TESTING PROCEDURES
-- =====================================================
DECLARE
    v_status VARCHAR2(100);
    v_new_id NUMBER;
    v_old_sal NUMBER;
    v_new_sal NUMBER;
    v_ename VARCHAR2(20);
    v_job VARCHAR2(20);
    v_sal NUMBER;
    v_dept VARCHAR2(20);
    v_exists BOOLEAN;
    v_old_dept NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== PROCEDURE TESTS ==========');
    
    -- Test 1: insert_emp_proc
    DBMS_OUTPUT.PUT_LINE('--- Test 1: insert_emp_proc ---');
    insert_emp_proc(8001, 'PROC_TEST', 'ANALYST', 7566, 3500, 20, v_status, v_new_id);
    DBMS_OUTPUT.PUT_LINE('Status: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('New ID: ' || v_new_id);
    
    -- Test 2: update_salary_proc
    DBMS_OUTPUT.PUT_LINE('--- Test 2: update_salary_proc ---');
    v_new_sal := 0;
    update_salary_proc(8001, 15, v_old_sal, v_new_sal);
    DBMS_OUTPUT.PUT_LINE('Old Salary: $' || v_old_sal);
    DBMS_OUTPUT.PUT_LINE('New Salary: $' || v_new_sal);
    
    -- Test 3: get_emp_details_proc
    DBMS_OUTPUT.PUT_LINE('--- Test 3: get_emp_details_proc ---');
    get_emp_details_proc(8001, v_ename, v_job, v_sal, v_dept, v_exists);
    IF v_exists THEN
        DBMS_OUTPUT.PUT_LINE('Name: ' || v_ename);
        DBMS_OUTPUT.PUT_LINE('Job: ' || v_job);
        DBMS_OUTPUT.PUT_LINE('Salary: $' || v_sal);
        DBMS_OUTPUT.PUT_LINE('Department: ' || v_dept);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Employee not found');
    END IF;
    
    -- Test 4: transfer_employee_proc
    DBMS_OUTPUT.PUT_LINE('--- Test 4: transfer_employee_proc ---');
    v_transfer_status := 'PENDING';
    transfer_employee_proc(8001, 30, v_old_dept, v_transfer_status);
    DBMS_OUTPUT.PUT_LINE(v_transfer_status);
    
    -- Cleanup
    DBMS_OUTPUT.PUT_LINE('--- Cleanup ---');
    DELETE FROM EMP WHERE empno = 8001;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Test data deleted');
    
    DBMS_OUTPUT.PUT_LINE('========== ALL PROCEDURE TESTS COMPLETED ==========');
END;
/