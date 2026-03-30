-- =====================================================
-- LAB 4: TRIGGERS
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: BEFORE/AFTER, Row-level/Statement-level triggers
-- =====================================================

SET SERVEROUTPUT ON;

-- Drop existing triggers and tables
DROP TRIGGER IF EXISTS trg_emp_validate;
DROP TRIGGER IF EXISTS trg_emp_audit;
DROP TRIGGER IF EXISTS trg_emp_statement;
DROP TRIGGER IF EXISTS trg_protect_president;
DROP TABLE IF EXISTS emp_audit_log;
DROP TABLE IF EXISTS emp_stats;

-- =====================================================
-- Create Audit Log Table
-- =====================================================
CREATE TABLE emp_audit_log (
    log_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    action_type VARCHAR2(10),
    table_name VARCHAR2(30),
    empno NUMBER,
    old_values VARCHAR2(4000),
    new_values VARCHAR2(4000),
    changed_by VARCHAR2(30),
    changed_date TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- =====================================================
-- Trigger 1: BEFORE INSERT OR UPDATE (Row-level Validation)
-- =====================================================
CREATE OR REPLACE TRIGGER trg_emp_validate
BEFORE INSERT OR UPDATE ON EMP
FOR EACH ROW
BEGIN
    -- Validate salary is not negative
    IF :NEW.sal < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Salary cannot be negative!');
    END IF;
    
    -- Validate hire date is not in future
    IF :NEW.hiredate > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20002, 'Hire date cannot be in the future!');
    END IF;
    
    -- Set default commission to 0 if NULL on insert
    IF INSERTING AND :NEW.comm IS NULL THEN
        :NEW.comm := 0;
    END IF;
    
    -- Ensure employee name is uppercase
    :NEW.ename := UPPER(:NEW.ename);
    
    DBMS_OUTPUT.PUT_LINE('BEFORE Trigger: Validated ' || :NEW.ename);
END;
/

-- =====================================================
-- Trigger 2: AFTER INSERT/UPDATE/DELETE (Row-level Audit)
-- =====================================================
CREATE OR REPLACE TRIGGER trg_emp_audit
AFTER INSERT OR UPDATE OR DELETE ON EMP
FOR EACH ROW
DECLARE
    v_old_vals VARCHAR2(4000);
    v_new_vals VARCHAR2(4000);
BEGIN
    IF INSERTING THEN
        v_new_vals := 'empno=' || :NEW.empno || 
                     ',ename=' || :NEW.ename || 
                     ',sal=' || :NEW.sal || 
                     ',deptno=' || :NEW.deptno;
        
        INSERT INTO emp_audit_log(action_type, table_name, empno, new_values, changed_by)
        VALUES ('INSERT', 'EMP', :NEW.empno, v_new_vals, USER);
        
        DBMS_OUTPUT.PUT_LINE('AFTER Trigger: INSERT audited for ' || :NEW.ename);
        
    ELSIF UPDATING THEN
        v_old_vals := 'sal=' || :OLD.sal || 
                     ',job=' || :OLD.job || 
                     ',deptno=' || :OLD.deptno;
        v_new_vals := 'sal=' || :NEW.sal || 
                     ',job=' || :NEW.job || 
                     ',deptno=' || :NEW.deptno;
        
        INSERT INTO emp_audit_log(action_type, table_name, empno, old_values, new_values, changed_by)
        VALUES ('UPDATE', 'EMP', :NEW.empno, v_old_vals, v_new_vals, USER);
        
        DBMS_OUTPUT.PUT_LINE('AFTER Trigger: UPDATE audited for ' || :NEW.ename);
        
    ELSIF DELETING THEN
        v_old_vals := 'empno=' || :OLD.empno || 
                     ',ename=' || :OLD.ename || 
                     ',sal=' || :OLD.sal;
        
        INSERT INTO emp_audit_log(action_type, table_name, empno, old_values, changed_by)
        VALUES ('DELETE', 'EMP', :OLD.empno, v_old_vals, USER);
        
        DBMS_OUTPUT.PUT_LINE('AFTER Trigger: DELETE audited for ' || :OLD.ename);
    END IF;
END;
/

-- =====================================================
-- Trigger 3: Statement-level Trigger (Statistics)
-- =====================================================
CREATE TABLE emp_stats (
    stat_date DATE PRIMARY KEY,
    insert_count NUMBER DEFAULT 0,
    update_count NUMBER DEFAULT 0,
    delete_count NUMBER DEFAULT 0
);

CREATE OR REPLACE TRIGGER trg_emp_statement
AFTER INSERT OR UPDATE OR DELETE ON EMP
DECLARE
    v_today DATE := TRUNC(SYSDATE);
BEGIN
    -- Initialize row if not exists
    MERGE INTO emp_stats s
    USING (SELECT v_today as today FROM DUAL) d
    ON (s.stat_date = d.today)
    WHEN NOT MATCHED THEN
        INSERT (stat_date, insert_count, update_count, delete_count)
        VALUES (v_today, 0, 0, 0);
    
    -- Update counts based on operation
    IF INSERTING THEN
        UPDATE emp_stats SET insert_count = insert_count + 1 
        WHERE stat_date = v_today;
    ELSIF UPDATING THEN
        UPDATE emp_stats SET update_count = update_count + 1 
        WHERE stat_date = v_today;
    ELSIF DELETING THEN
        UPDATE emp_stats SET delete_count = delete_count + 1 
        WHERE stat_date = v_today;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('STATEMENT Trigger: Statistics updated');
END;
/

-- =====================================================
-- Trigger 4: BEFORE DELETE (Protect President)
-- =====================================================
CREATE OR REPLACE TRIGGER trg_protect_president
BEFORE DELETE ON EMP
FOR EACH ROW
BEGIN
    IF :OLD.job = 'PRESIDENT' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cannot delete the President record!');
    END IF;
END;
/

-- =====================================================
-- TESTING TRIGGERS
-- =====================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== TRIGGER TESTS ==========');
    DBMS_OUTPUT.PUT_LINE('');
    
    -- Test 1: INSERT
    DBMS_OUTPUT.PUT_LINE('--- TEST 1: INSERT ---');
    INSERT INTO EMP (empno, ename, job, mgr, hiredate, sal, deptno)
    VALUES (9001, 'trigger_test', 'CLERK', 7698, SYSDATE, 2000, 30);
    DBMS_OUTPUT.PUT_LINE('Inserted: trigger_test (note uppercase)');
    
    -- Test 2: UPDATE
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- TEST 2: UPDATE ---');
    UPDATE EMP SET sal = 2500 WHERE empno = 9001;
    DBMS_OUTPUT.PUT_LINE('Updated salary to $2500');
    
    -- Test 3: Validation (negative salary - should fail)
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- TEST 3: Validation (should fail) ---');
    BEGIN
        UPDATE EMP SET sal = -100 WHERE empno = 9001;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('✓ Expected error: ' || SQLERRM);
    END;
    
    -- Test 4: Protect President (should fail)
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- TEST 4: Protect President (should fail) ---');
    BEGIN
        DELETE FROM EMP WHERE job = 'PRESIDENT';
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('✓ Expected error: ' || SQLERRM);
    END;
    
    -- Test 5: DELETE
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- TEST 5: DELETE ---');
    DELETE FROM EMP WHERE empno = 9001;
    DBMS_OUTPUT.PUT_LINE('Deleted test employee');
    
    -- Show audit results
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- AUDIT LOG ---');
    FOR rec IN (
        SELECT action_type, empno, changed_by, changed_date 
        FROM emp_audit_log 
        WHERE empno = 9001 
        ORDER BY log_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(rec.action_type || ' | Emp: ' || rec.empno || 
                            ' | By: ' || rec.changed_by);
    END LOOP;
    
    -- Show statistics
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('--- DAILY STATISTICS ---');
    FOR rec IN (
        SELECT * FROM emp_stats WHERE stat_date = TRUNC(SYSDATE)
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Date: ' || rec.stat_date);
        DBMS_OUTPUT.PUT_LINE('Inserts: ' || rec.insert_count);
        DBMS_OUTPUT.PUT_LINE('Updates: ' || rec.update_count);
        DBMS_OUTPUT.PUT_LINE('Deletes: ' || rec.delete_count);
    END LOOP;
    
    -- Cleanup
    DELETE FROM emp_audit_log WHERE empno = 9001;
    DELETE FROM emp_stats WHERE stat_date = TRUNC(SYSDATE);
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========== ALL TRIGGER TESTS COMPLETED ==========');
END;
/