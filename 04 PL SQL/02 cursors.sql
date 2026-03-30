-- =====================================================
-- LAB 4: CURSORS
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: Explicit cursors with OPEN, FETCH, CLOSE
-- =====================================================

SET SERVEROUTPUT ON;

-- =====================================================
-- Program 1: Basic Explicit Cursor (OPEN, FETCH, CLOSE)
-- =====================================================
DECLARE
    CURSOR emp_cursor IS
        SELECT empno, ename, job, sal, deptno
        FROM EMP
        ORDER BY empno;
    
    emp_record emp_cursor%ROWTYPE;
    v_count NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== EMPLOYEE LIST ==========');
    DBMS_OUTPUT.PUT_LINE(RPAD('EMPNO', 8) || RPAD('ENAME', 12) || 
                         RPAD('JOB', 12) || LPAD('SALARY', 10) || LPAD('DEPT', 6));
    DBMS_OUTPUT.PUT_LINE('----------------------------------------');
    
    -- OPEN the cursor
    OPEN emp_cursor;
    
    -- FETCH records in a loop
    LOOP
        FETCH emp_cursor INTO emp_record;
        EXIT WHEN emp_cursor%NOTFOUND;
        
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            RPAD(emp_record.empno, 8) || 
            RPAD(emp_record.ename, 12) || 
            RPAD(emp_record.job, 12) || 
            LPAD(TO_CHAR(emp_record.sal, '9999'), 10) || 
            LPAD(emp_record.deptno, 6)
        );
    END LOOP;
    
    -- CLOSE the cursor
    CLOSE emp_cursor;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Total employees processed: ' || v_count);
END;
/

-- =====================================================
-- Program 2: Cursor with Parameters
-- =====================================================
DECLARE
    CURSOR dept_emp_cursor(p_deptno NUMBER) IS
        SELECT empno, ename, job, sal
        FROM EMP
        WHERE deptno = p_deptno
        ORDER BY sal DESC;
    
    emp_rec dept_emp_cursor%ROWTYPE;
    v_dept_name VARCHAR2(14);
BEGIN
    SELECT dname INTO v_dept_name FROM DEPT WHERE deptno = 20;
    
    DBMS_OUTPUT.PUT_LINE('========== DEPARTMENT 20 EMPLOYEES ==========');
    DBMS_OUTPUT.PUT_LINE('Department: ' || v_dept_name);
    DBMS_OUTPUT.PUT_LINE('----------------------------------------');
    
    OPEN dept_emp_cursor(20);
    
    FETCH dept_emp_cursor INTO emp_rec;
    WHILE dept_emp_cursor%FOUND LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(emp_rec.ename, 12) || 
                             RPAD(emp_rec.job, 12) || 
                             '$' || emp_rec.sal);
        FETCH dept_emp_cursor INTO emp_rec;
    END LOOP;
    
    CLOSE dept_emp_cursor;
    DBMS_OUTPUT.PUT_LINE('Rows processed: ' || dept_emp_cursor%ROWCOUNT);
END;
/

-- =====================================================
-- Program 3: Cursor FOR Loop (Simplified)
-- =====================================================
DECLARE
    CURSOR high_earners IS
        SELECT ename, job, sal, deptno 
        FROM EMP 
        WHERE sal > 2000
        ORDER BY sal DESC;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== HIGH EARNERS (>$2000) ==========');
    
    FOR emp_rec IN high_earners LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(emp_rec.ename, 12) || 
                             ' earns $' || LPAD(emp_rec.sal, 6) || 
                             ' as ' || emp_rec.job ||
                             ' in Dept ' || emp_rec.deptno);
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('Total high earners: ' || high_earners%ROWCOUNT);
END;
/

-- =====================================================
-- Program 4: Cursor Attributes (%ISOPEN, %NOTFOUND, %ROWCOUNT)
-- =====================================================
DECLARE
    CURSOR test_cursor IS 
        SELECT empno, ename FROM EMP WHERE ROWNUM <= 3;
    rec test_cursor%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== CURSOR ATTRIBUTES DEMO ==========');
    
    -- Check if cursor is open
    IF NOT test_cursor%ISOPEN THEN
        DBMS_OUTPUT.PUT_LINE('1. Cursor is closed. Opening...');
        OPEN test_cursor;
    END IF;
    
    -- Fetch first row
    FETCH test_cursor INTO rec;
    DBMS_OUTPUT.PUT_LINE('2. First fetch: ' || rec.ename || 
                         ' (Found: ' || test_cursor%FOUND || ')');
    
    -- Fetch remaining rows
    LOOP
        FETCH test_cursor INTO rec;
        EXIT WHEN test_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('3. Fetched: ' || rec.ename);
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('4. Total rows fetched: ' || test_cursor%ROWCOUNT);
    
    -- Close cursor
    IF test_cursor%ISOPEN THEN
        DBMS_OUTPUT.PUT_LINE('5. Closing cursor...');
        CLOSE test_cursor;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('6. Cursor closed successfully');
END;
/

-- =====================================================
-- Program 5: Cursor with FOR UPDATE
-- =====================================================
DECLARE
    CURSOR emp_update_cursor IS
        SELECT empno, ename, sal
        FROM EMP
        WHERE deptno = 30
        FOR UPDATE OF sal;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== CURSOR FOR UPDATE DEMO ==========');
    
    FOR emp_rec IN emp_update_cursor LOOP
        IF emp_rec.sal < 1500 THEN
            DBMS_OUTPUT.PUT_LINE('Raising salary for: ' || emp_rec.ename);
            -- UPDATE EMP SET sal = sal * 1.1 WHERE CURRENT OF emp_update_cursor;
        END IF;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('Note: UPDATE commented out for safety');
END;
/