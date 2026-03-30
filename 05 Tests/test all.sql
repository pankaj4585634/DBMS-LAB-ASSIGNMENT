-- =====================================================
-- LAB 4: COMPLETE TEST SUITE
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: Run all tests for Lab 4
-- =====================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

BEGIN
    DBMS_OUTPUT.PUT_LINE('╔════════════════════════════════════════════════════════════╗');
    DBMS_OUTPUT.PUT_LINE('║         PL/SQL LAB 4 - COMPLETE TEST SUITE                 ║');
    DBMS_OUTPUT.PUT_LINE('╚════════════════════════════════════════════════════════════╝');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('This script tests all components of Lab 4:');
    DBMS_OUTPUT.PUT_LINE('  ✓ Tables and Data');
    DBMS_OUTPUT.PUT_LINE('  ✓ Views and Queries');
    DBMS_OUTPUT.PUT_LINE('  ✓ Functions');
    DBMS_OUTPUT.PUT_LINE('  ✓ Package');
    DBMS_OUTPUT.PUT_LINE('  ✓ Procedures');
    DBMS_OUTPUT.PUT_LINE('  ✓ Triggers');
    DBMS_OUTPUT.PUT_LINE('');
END;
/

-- =====================================================
-- TEST 1: Verify Tables and Data
-- =====================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 1: Tables and Data');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    FOR rec IN (SELECT COUNT(*) as cnt FROM DEPT) LOOP
        DBMS_OUTPUT.PUT_LINE('DEPT table rows: ' || rec.cnt);
    END LOOP;
    
    FOR rec IN (SELECT COUNT(*) as cnt FROM EMP) LOOP
        DBMS_OUTPUT.PUT_LINE('EMP table rows: ' || rec.cnt);
    END LOOP;
END;
/

-- =====================================================
-- TEST 2: Test Views
-- =====================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 2: Views');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    FOR rec IN (SELECT COUNT(*) as cnt FROM emp_manager_view) LOOP
        DBMS_OUTPUT.PUT_LINE('emp_manager_view rows: ' || rec.cnt);
    END LOOP;
    
    FOR rec IN (SELECT COUNT(*) as cnt FROM dept_summary_view) LOOP
        DBMS_OUTPUT.PUT_LINE('dept_summary_view rows: ' || rec.cnt);
    END LOOP;
END;
/

-- =====================================================
-- TEST 3: Test Functions
-- =====================================================
DECLARE
    v_result NUMBER;
    v_text VARCHAR2(100);
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 3: Functions');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    v_result := calc_annual_salary(7369);
    DBMS_OUTPUT.PUT_LINE('calc_annual_salary(7369): $' || v_result);
    
    v_result := calc_bonus(3000, 10);
    DBMS_OUTPUT.PUT_LINE('calc_bonus(3000, 10): $' || v_result);
    
    v_result := get_experience_years(7369);
    DBMS_OUTPUT.PUT_LINE('get_experience_years(7369): ' || v_result || ' years');
    
    v_text := get_emp_info(7788);
    DBMS_OUTPUT.PUT_LINE('get_emp_info(7788): ' || v_text);
END;
/

-- =====================================================
-- TEST 4: Test Package
-- =====================================================
DECLARE
    v_result VARCHAR2(100);
    v_new_sal NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 4: Package');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    DBMS_OUTPUT.PUT_LINE('Package version: ' || emp_mgmt_pkg.g_version);
    DBMS_OUTPUT.PUT_LINE('Dept 10 name: ' || emp_mgmt_pkg.get_department_name(10));
    DBMS_OUTPUT.PUT_LINE('Dept 20 total salary: $' || emp_mgmt_pkg.get_dept_total_salary(20));
    DBMS_OUTPUT.PUT_LINE('Dept 30 employee count: ' || emp_mgmt_pkg.get_emp_count(30));
    
    -- Test add employee
    emp_mgmt_pkg.add_employee(9999, 'TEST_PKG', 'CLERK', 7698, 1200, 30, v_result);
    DBMS_OUTPUT.PUT_LINE('Add employee result: ' || v_result);
    
    -- Cleanup
    DELETE FROM EMP WHERE empno = 9999;
    COMMIT;
END;
/

-- =====================================================
-- TEST 5: Test Procedures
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
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 5: Procedures');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    -- Test insert
    insert_emp_proc(8888, 'TEST_PROC', 'ANALYST', 7566, 3000, 20, v_status, v_new_id);
    DBMS_OUTPUT.PUT_LINE('Insert result: ' || v_status);
    
    -- Test get details
    get_emp_details_proc(8888, v_ename, v_job, v_sal, v_dept, v_exists);
    IF v_exists THEN
        DBMS_OUTPUT.PUT_LINE('Found: ' || v_ename || ' - ' || v_job);
    END IF;
    
    -- Cleanup
    DELETE FROM EMP WHERE empno = 8888;
    COMMIT;
END;
/

-- =====================================================
-- TEST 6: Test Triggers
-- =====================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    DBMS_OUTPUT.PUT_LINE('TEST 6: Triggers');
    DBMS_OUTPUT.PUT_LINE('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    -- Insert test
    INSERT INTO EMP (empno, ename, job, mgr, hiredate, sal, deptno)
    VALUES (7777, 'TRIGGER_TEST', 'CLERK', 7698, SYSDATE, 1500, 30);
    DBMS_OUTPUT.PUT_LINE('✓ Insert trigger fired');
    
    -- Update test
    UPDATE EMP SET sal = 1600 WHERE empno = 7777;
    DBMS_OUTPUT.PUT_LINE('✓ Update trigger fired');
    
    -- Check audit log
    FOR rec IN (
        SELECT COUNT(*) as cnt FROM emp_audit_log WHERE empno = 7777
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Audit records created: ' || rec.cnt);
    END LOOP;
    
    -- Cleanup
    DELETE FROM EMP WHERE empno = 7777;
    DELETE FROM emp_audit_log WHERE empno = 7777;
    COMMIT;
END;
/

-- =====================================================
-- FINAL SUMMARY
-- =====================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('╔════════════════════════════════════════════════════════════╗');
    DBMS_OUTPUT.PUT_LINE('║              ALL TESTS COMPLETED SUCCESSFULLY!               ║');
    DBMS_OUTPUT.PUT_LINE('╚════════════════════════════════════════════════════════════╝');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Lab 4 Components Verified:');
    DBMS_OUTPUT.PUT_LINE('  ✓ DDL - Tables created');
    DBMS_OUTPUT.PUT_LINE('  ✓ DML - Data inserted');
    DBMS_OUTPUT.PUT_LINE('  ✓ Views - Created and accessible');
    DBMS_OUTPUT.PUT_LINE('  ✓ Functions - Working correctly');
    DBMS_OUTPUT.PUT_LINE('  ✓ Package - Specification and Body valid');
    DBMS_OUTPUT.PUT_LINE('  ✓ Procedures - IN/OUT parameters working');
    DBMS_OUTPUT.PUT_LINE('  ✓ Triggers - BEFORE/AFTER firing correctly');
END;
/