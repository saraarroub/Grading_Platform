-- ============================================
-- FILE: 04_SECURITY_FRAMEWORK_ALL.sql
-- PURPOSE: Create Security Framework with ALL Users
-- CONNECTION: grading_admin
-- ============================================

SET SERVEROUTPUT ON;

-- ========================
-- SECTION 0: CLEANUP SECURITY OBJECTS
-- ========================
PROMPT ============================================
PROMPT SECTION 0: CLEANING UP EXISTING OBJECTS
PROMPT ============================================

BEGIN
    -- Drop context if exists
    EXECUTE IMMEDIATE 'DROP CONTEXT grading_ctx';
    DBMS_OUTPUT.PUT_LINE('Dropped context: GRADING_CTX');
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

BEGIN
    -- Drop security package if exists
    EXECUTE IMMEDIATE 'DROP PACKAGE security_pkg';
    DBMS_OUTPUT.PUT_LINE('Dropped package: SECURITY_PKG');
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

BEGIN
    -- Drop login trigger if exists
    EXECUTE IMMEDIATE 'DROP TRIGGER set_user_context_on_login';
    DBMS_OUTPUT.PUT_LINE('Dropped trigger: SET_USER_CONTEXT_ON_LOGIN');
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

-- Clear user_mapping table
BEGIN
    DELETE FROM user_mapping;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cleared USER_MAPPING table');
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

PROMPT ✅ Security cleanup completed

-- ========================
-- SECTION 1: CREATE APPLICATION CONTEXT
-- ========================
PROMPT ============================================
PROMPT SECTION 1: CREATING APPLICATION CONTEXT
PROMPT ============================================

CREATE OR REPLACE CONTEXT grading_ctx USING grading_admin.security_pkg;
PROMPT ✅ Created context: GRADING_CTX

-- ========================
-- SECTION 2: CREATE SECURITY PACKAGE
-- ========================
PROMPT ============================================
PROMPT SECTION 2: CREATING SECURITY PACKAGE
PROMPT ============================================

CREATE OR REPLACE PACKAGE security_pkg AS
    PROCEDURE set_user_context(
        p_db_user IN VARCHAR2,
        p_user_type IN VARCHAR2,
        p_user_id IN VARCHAR2
    );
    FUNCTION get_current_user_id RETURN VARCHAR2;
    FUNCTION get_current_user_type RETURN VARCHAR2;
    PROCEDURE clear_user_context;
END security_pkg;
/

CREATE OR REPLACE PACKAGE BODY security_pkg AS
    PROCEDURE set_user_context(
        p_db_user IN VARCHAR2,
        p_user_type IN VARCHAR2,
        p_user_id IN VARCHAR2
    ) IS
    BEGIN
        DBMS_SESSION.SET_CONTEXT('GRADING_CTX', 'DB_USER', p_db_user);
        DBMS_SESSION.SET_CONTEXT('GRADING_CTX', 'USER_TYPE', p_user_type);
        DBMS_SESSION.SET_CONTEXT('GRADING_CTX', 'USER_ID', p_user_id);
        DBMS_SESSION.SET_CONTEXT('GRADING_CTX', 'LOGIN_TIME', SYSTIMESTAMP);
    END;
    
    FUNCTION get_current_user_id RETURN VARCHAR2 IS
    BEGIN
        RETURN SYS_CONTEXT('GRADING_CTX', 'USER_ID');
    END;
    
    FUNCTION get_current_user_type RETURN VARCHAR2 IS
    BEGIN
        RETURN SYS_CONTEXT('GRADING_CTX', 'USER_TYPE');
    END;
    
    PROCEDURE clear_user_context IS
    BEGIN
        DBMS_SESSION.CLEAR_CONTEXT('GRADING_CTX');
    END;
END security_pkg;
/

PROMPT ✅ Created security package: SECURITY_PKG

-- ========================
-- SECTION 3: CREATE LOGIN TRIGGER
-- ========================
PROMPT ============================================
PROMPT SECTION 3: CREATING LOGIN TRIGGER
PROMPT ============================================

CREATE OR REPLACE TRIGGER set_user_context_on_login
AFTER LOGON ON DATABASE
DECLARE
    v_db_user VARCHAR2(30);
    v_user_type VARCHAR2(20);
    v_user_id VARCHAR2(10);
BEGIN
    v_db_user := USER;
    
    BEGIN
        SELECT user_type, actual_user_id 
        INTO v_user_type, v_user_id
        FROM user_mapping
        WHERE db_username = v_db_user;
        
        IF v_user_type IN ('STUDENT', 'TEACHER', 'ADMIN') THEN
            security_pkg.set_user_context(
                v_db_user, v_user_type, v_user_id
            );
        END IF;
        
        UPDATE user_mapping
        SET last_access = SYSDATE
        WHERE db_username = v_db_user;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            IF v_db_user = 'GRADING_ADMIN' THEN
                security_pkg.set_user_context(
                    v_db_user, 'ADMIN', 'ADMIN'
                );
            END IF;
    END;
END;
/

PROMPT ✅ Created login trigger: SET_USER_CONTEXT_ON_LOGIN

-- ========================
-- SECTION 4: INSERT ALL USER MAPPINGS (CORRECT VERSION)
-- ========================
PROMPT ============================================
PROMPT SECTION 4: INSERTING ALL USER MAPPINGS
PROMPT ============================================

-- Clear existing mappings
DELETE FROM user_mapping;
COMMIT;

-- Insert ALL 41 STUDENTS using simple INSERT statements
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_IBRAHIM_001', 'STUDENT', 'STU001');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_OTMAN_002', 'STUDENT', 'STU002');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_NAJWA_003', 'STUDENT', 'STU003');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_SALMA1_004', 'STUDENT', 'STU004');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_SALMA2_005', 'STUDENT', 'STU005');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_WISSAL_006', 'STUDENT', 'STU006');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ISMAHAN_007', 'STUDENT', 'STU007');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_HAJAR_008', 'STUDENT', 'STU008');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_AZLANI_009', 'STUDENT', 'STU009');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_NAOUI_010', 'STUDENT', 'STU010');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ANAM_011', 'STUDENT', 'STU011');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_DIDI_012', 'STUDENT', 'STU012');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_HABYBY_013', 'STUDENT', 'STU013');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ELHOSSI_014', 'STUDENT', 'STU014');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ZINOUN_015', 'STUDENT', 'STU015');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_KASMI_016', 'STUDENT', 'STU016');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_CHABANI_017', 'STUDENT', 'STU017');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_WASSIM_018', 'STUDENT', 'STU018');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_SAAD_019', 'STUDENT', 'STU019');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_SALAH_020', 'STUDENT', 'STU020');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_OUYOUSSEF_021', 'STUDENT', 'STU021');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_NINI_022', 'STUDENT', 'STU022');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ELFADILI_023', 'STUDENT', 'STU023');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ATAFI_024', 'STUDENT', 'STU024');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ELATOUI_025', 'STUDENT', 'STU025');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ALOUANI_026', 'STUDENT', 'STU026');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_SALIMA_027', 'STUDENT', 'STU027');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ALAHYANE_028', 'STUDENT', 'STU028');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_CHAGRI_029', 'STUDENT', 'STU029');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_JBEL_030', 'STUDENT', 'STU030');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ARROUB_031', 'STUDENT', 'STU031');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_DAOUDI_032', 'STUDENT', 'STU032');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_HAMZA_033', 'STUDENT', 'STU033');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_MAADANI_034', 'STUDENT', 'STU034');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ALAOUI_035', 'STUDENT', 'STU035');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_LAHCEN_036', 'STUDENT', 'STU036');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_MANSIR_037', 'STUDENT', 'STU037');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_BOUCHAK_038', 'STUDENT', 'STU038');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_ELMAHI_039', 'STUDENT', 'STU039');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_HOURIA_040', 'STUDENT', 'STU040');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('STUDENT_JAAD_041', 'STUDENT', 'STU041');

-- Insert ALL 10 TEACHERS
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_HADAZI', 'TEACHER', 'TCH001');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_MEZIANE', 'TEACHER', 'TCH002');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_SADAQ', 'TEACHER', 'TCH003');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_CHAKRAOUI', 'TEACHER', 'TCH004');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_KHOURDIFI', 'TEACHER', 'TCH005');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_BIDANI', 'TEACHER', 'TCH006');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_BAKOURI', 'TEACHER', 'TCH007');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_EL_HAMDAOUI', 'TEACHER', 'TCH008');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_ALLIOUI', 'TEACHER', 'TCH009');
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('TEACHER_ROSTOM', 'TEACHER', 'TCH010');

-- Insert ADMIN
INSERT INTO user_mapping (db_username, user_type, actual_user_id) VALUES ('ADMIN_USER', 'ADMIN', 'ADMIN');

COMMIT;

-- ========================
-- SECTION 5: VERIFICATION
-- ========================
PROMPT ============================================
PROMPT SECTION 5: VERIFICATION
PROMPT ============================================

-- Show user mappings count
SELECT 
    user_type,
    COUNT(*) AS user_count,
    LISTAGG(SUBSTR(db_username, 1, 15), ', ') WITHIN GROUP (ORDER BY db_username) AS sample_users
FROM user_mapping
GROUP BY user_type
ORDER BY user_type;

-- Test the security package
BEGIN
    -- Test with a student
    security_pkg.set_user_context('STUDENT_IBRAHIM_001', 'STUDENT', 'STU001');
    DBMS_OUTPUT.PUT_LINE('🧪 Test: Student Ibrahim (STU001)');
    DBMS_OUTPUT.PUT_LINE('  User Type: ' || security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('  User ID: ' || security_pkg.get_current_user_id());
    
    -- Test with a teacher
    security_pkg.set_user_context('TEACHER_KHOURDIFI', 'TEACHER', 'TCH005');
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '🧪 Test: Teacher Khourdifi (TCH005)');
    DBMS_OUTPUT.PUT_LINE('  User Type: ' || security_pkg.get_current_user_type());
    DBMS_OUTPUT.PUT_LINE('  User ID: ' || security_pkg.get_current_user_id());
    
    -- Clear context
    security_pkg.clear_user_context;
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '✅ Context cleared successfully');
END;
/

PROMPT ============================================
PROMPT ✅ SECURITY FRAMEWORK COMPLETED SUCCESSFULLY!
PROMPT ============================================
PROMPT
PROMPT 📋 USER ACCOUNTS CREATED:
PROMPT =========================
PROMPT 👨‍🎓 STUDENTS: 41 accounts
PROMPT   • Format: student_firstname_id / Student123
PROMPT   • Examples: 
PROMPT     - student_ibrahim_001 / Student123
PROMPT     - student_sara_031 / Student123
PROMPT     - student_najwa_003 / Student123
PROMPT
PROMPT 👨‍🏫 TEACHERS: 10 accounts
PROMPT   • Format: teacher_lastname / Teacher123  
PROMPT   • Examples:
PROMPT     - teacher_khourdifi / Teacher123
PROMPT     - teacher_chakraoui / Teacher123
PROMPT     - teacher_bidani / Teacher123
PROMPT
PROMPT 👨‍💼 ADMIN: 1 account
PROMPT   • admin_user / Admin123
PROMPT
PROMPT ⚠️  IMPORTANT: Database users must be created separately
PROMPT     Run FILE 04b_CREATE_USERS.sql as SYS to create all users
PROMPT ============================================