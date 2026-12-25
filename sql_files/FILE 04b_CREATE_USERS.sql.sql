-- ============================================
-- FILE: 04b_CREATE_USERS.sql
-- PURPOSE: Create ALL database users (Run as SYS)
-- CONNECTION: SYS AS SYSDBA
-- ============================================


SET SERVEROUTPUT ON;

-- 1. DROP EXISTING USERS
BEGIN
    FOR u IN (SELECT username FROM dba_users 
              WHERE username LIKE 'STUDENT_%' 
                 OR username LIKE 'TEACHER_%'
                 OR username = 'ADMIN_USER') LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
            DBMS_OUTPUT.PUT_LINE('Dropped: ' || u.username);
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
END;
/

-- 2. CREATE ALL 41 STUDENT USERS
CREATE USER student_ibrahim_001 IDENTIFIED BY Student123;
CREATE USER student_otman_002 IDENTIFIED BY Student123;
CREATE USER student_najwa_003 IDENTIFIED BY Student123;
CREATE USER student_salma1_004 IDENTIFIED BY Student123;
CREATE USER student_salma2_005 IDENTIFIED BY Student123;
CREATE USER student_wissal_006 IDENTIFIED BY Student123;
CREATE USER student_ismahan_007 IDENTIFIED BY Student123;
CREATE USER student_hajar_008 IDENTIFIED BY Student123;
CREATE USER student_azlani_009 IDENTIFIED BY Student123;
CREATE USER student_naoui_010 IDENTIFIED BY Student123;
CREATE USER student_anam_011 IDENTIFIED BY Student123;
CREATE USER student_didi_012 IDENTIFIED BY Student123;
CREATE USER student_habyby_013 IDENTIFIED BY Student123;
CREATE USER student_elhossi_014 IDENTIFIED BY Student123;
CREATE USER student_zinoun_015 IDENTIFIED BY Student123;
CREATE USER student_kasmi_016 IDENTIFIED BY Student123;
CREATE USER student_chabani_017 IDENTIFIED BY Student123;
CREATE USER student_wassim_018 IDENTIFIED BY Student123;
CREATE USER student_saad_019 IDENTIFIED BY Student123;
CREATE USER student_salah_020 IDENTIFIED BY Student123;
CREATE USER student_ouyoussef_021 IDENTIFIED BY Student123;
CREATE USER student_nini_022 IDENTIFIED BY Student123;
CREATE USER student_elfadili_023 IDENTIFIED BY Student123;
CREATE USER student_atafi_024 IDENTIFIED BY Student123;
CREATE USER student_elatoui_025 IDENTIFIED BY Student123;
CREATE USER student_alouani_026 IDENTIFIED BY Student123;
CREATE USER student_salima_027 IDENTIFIED BY Student123;
CREATE USER student_alahyane_028 IDENTIFIED BY Student123;
CREATE USER student_chagri_029 IDENTIFIED BY Student123;
CREATE USER student_jbel_030 IDENTIFIED BY Student123;
CREATE USER student_arroub_031 IDENTIFIED BY Student123;
CREATE USER student_daoudi_032 IDENTIFIED BY Student123;
CREATE USER student_hamza_033 IDENTIFIED BY Student123;
CREATE USER student_maadani_034 IDENTIFIED BY Student123;
CREATE USER student_alaoui_035 IDENTIFIED BY Student123;
CREATE USER student_lahcen_036 IDENTIFIED BY Student123;
CREATE USER student_mansir_037 IDENTIFIED BY Student123;
CREATE USER student_bouchak_038 IDENTIFIED BY Student123;
CREATE USER student_elmahi_039 IDENTIFIED BY Student123;
CREATE USER student_houria_040 IDENTIFIED BY Student123;
CREATE USER student_jaad_041 IDENTIFIED BY Student123;

-- 3. CREATE ALL 10 TEACHER USERS
CREATE USER teacher_hadazi IDENTIFIED BY Teacher123;
CREATE USER teacher_meziane IDENTIFIED BY Teacher123;
CREATE USER teacher_sadaq IDENTIFIED BY Teacher123;
CREATE USER teacher_chakraoui IDENTIFIED BY Teacher123;
CREATE USER teacher_khourdifi IDENTIFIED BY Teacher123;
CREATE USER teacher_bidani IDENTIFIED BY Teacher123;
CREATE USER teacher_bakouri IDENTIFIED BY Teacher123;
CREATE USER teacher_el_hamdaoui IDENTIFIED BY Teacher123;
CREATE USER teacher_allioui IDENTIFIED BY Teacher123;
CREATE USER teacher_rostom IDENTIFIED BY Teacher123;

-- 4. CREATE ADMIN USER
CREATE USER admin_user IDENTIFIED BY Admin123;

-- 5. GRANT ROLES TO ALL USERS (SIMPLE WAY)
GRANT student_role TO 
    student_ibrahim_001, student_otman_002, student_najwa_003,
    student_salma1_004, student_salma2_005, student_wissal_006,
    student_ismahan_007, student_hajar_008, student_azlani_009,
    student_naoui_010, student_anam_011, student_didi_012,
    student_habyby_013, student_elhossi_014, student_zinoun_015,
    student_kasmi_016, student_chabani_017, student_wassim_018,
    student_saad_019, student_salah_020, student_ouyoussef_021,
    student_nini_022, student_elfadili_023, student_atafi_024,
    student_elatoui_025, student_alouani_026, student_salima_027,
    student_alahyane_028, student_chagri_029, student_jbel_030,
    student_arroub_031, student_daoudi_032, student_hamza_033,
    student_maadani_034, student_alaoui_035, student_lahcen_036,
    student_mansir_037, student_bouchak_038, student_elmahi_039,
    student_houria_040, student_jaad_041;

GRANT teacher_role TO 
    teacher_hadazi, teacher_meziane, teacher_sadaq,
    teacher_chakraoui, teacher_khourdifi, teacher_bidani,
    teacher_bakouri, teacher_el_hamdaoui, teacher_allioui,
    teacher_rostom;

GRANT admin_role TO admin_user;

-- 6. GRANT EXECUTE ON SECURITY PACKAGE
GRANT EXECUTE ON grading_admin.security_pkg TO 
    student_ibrahim_001, student_otman_002, student_najwa_003,
    student_salma1_004, student_salma2_005, student_wissal_006,
    student_ismahan_007, student_hajar_008, student_azlani_009,
    student_naoui_010, student_anam_011, student_didi_012,
    student_habyby_013, student_elhossi_014, student_zinoun_015,
    student_kasmi_016, student_chabani_017, student_wassim_018,
    student_saad_019, student_salah_020, student_ouyoussef_021,
    student_nini_022, student_elfadili_023, student_atafi_024,
    student_elatoui_025, student_alouani_026, student_salima_027,
    student_alahyane_028, student_chagri_029, student_jbel_030,
    student_arroub_031, student_daoudi_032, student_hamza_033,
    student_maadani_034, student_alaoui_035, student_lahcen_036,
    student_mansir_037, student_bouchak_038, student_elmahi_039,
    student_houria_040, student_jaad_041,
    teacher_hadazi, teacher_meziane, teacher_sadaq,
    teacher_chakraoui, teacher_khourdifi, teacher_bidani,
    teacher_bakouri, teacher_el_hamdaoui, teacher_allioui,
    teacher_rostom, admin_user;

-- 7. VERIFICATION
SELECT 
    'Total Users Created: ' || COUNT(*) AS status
FROM dba_users 
WHERE username LIKE 'STUDENT_%' 
   OR username LIKE 'TEACHER_%'
   OR username = 'ADMIN_USER';

PROMPT ============================================
PROMPT ✅ ALL 52 DATABASE USERS CREATED SUCCESSFULLY!
PROMPT ============================================
PROMPT Students: 41 users (student_firstname_id / Student123)
PROMPT Teachers: 10 users (teacher_lastname / Teacher123)
PROMPT Admin: 1 user (admin_user / Admin123)
PROMPT ============================================