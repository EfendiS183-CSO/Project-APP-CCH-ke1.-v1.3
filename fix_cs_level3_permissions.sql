-- ========================================================================
-- FIX CS LEVEL 3 (Call Center) MASTER DATA ACCESS PERMISSIONS
-- ========================================================================
-- Problem: CS users cannot see dropdown options for master data
-- Root Cause: Missing ActionList (8) permission for master data tables
-- Solution: Add ActionList permission to all master data tables for Level 3
--
-- Permission Bits:
--   ActionAdd    = 1  (0001)
--   ActionDelete = 2  (0010)
--   ActionEdit   = 4  (0100)
--   ActionList   = 8  (1000)  ← THIS IS WHAT WE NEED!
--   ActionAdmin  = 16 (10000)
--   ActionView   = 32 (100000)
--
-- Recommended Permission for CS: ActionList + ActionView = 8 + 32 = 40
-- ========================================================================

-- Legacy Project ID constant
SET @project_id = '{4FB290EB-B8DA-4CB0-919A-D9EEAA260785}';
SET @cs_level = 3;  -- Call Center Level
SET @permission = 40;  -- ActionList (8) + ActionView (32)

-- Check current permissions for Level 3
SELECT 
    Table_Name,
    User_Level_ID,
    Permission,
    CASE 
        WHEN Permission & 8 THEN 'YES' 
        ELSE 'NO' 
    END AS HasListPermission,
    CASE 
        WHEN Permission & 32 THEN 'YES' 
        ELSE 'NO' 
    END AS HasViewPermission
FROM cch_userlevelpermissions
WHERE User_Level_ID = @cs_level
AND Table_Name LIKE CONCAT(@project_id, '%master%')
ORDER BY Table_Name;

-- ========================================================================
-- STEP 1: ADD PERMISSIONS FOR MASTER DATA TABLES
-- ========================================================================

-- Complaint Types Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_complaint_types'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Complaint Sources Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_complaint_sources'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Shipping Services Master  
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_shipping_services'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Offices Master (Most Important!)
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_offices'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Document Types Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_document_types'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Handling Status Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_handling_statuses'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Follow-Up Status Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_followup_statuses'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Help Categories Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_help_categories'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Holiday Calendar Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_holiday_calendar'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Timezones Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_timezones'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- Languages Master
INSERT INTO cch_userlevelpermissions (Table_Name, User_Level_ID, Permission)
VALUES (CONCAT(@project_id, 'cch_languages'), @cs_level, @permission)
ON DUPLICATE KEY UPDATE Permission = @permission;

-- ========================================================================
-- STEP 2: VERIFY THE CHANGES
-- ========================================================================

SELECT 
    'AFTER FIX' AS Status,
    Table_Name,
    User_Level_ID,
    Permission,
    CASE 
        WHEN Permission & 8 THEN '✓ YES' 
        ELSE '✗ NO' 
    END AS HasListPermission,
    CASE 
        WHEN Permission & 32 THEN '✓ YES' 
        ELSE '✗ NO' 
    END AS HasViewPermission,
    CASE 
        WHEN Permission = 40 THEN '✓ CORRECT (40)' 
        ELSE CONCAT('⚠ UNEXPECTED (', Permission, ')') 
    END AS PermissionStatus
FROM cch_userlevelpermissions
WHERE User_Level_ID = @cs_level
AND Table_Name IN (
    CONCAT(@project_id, 'cch_complaint_types'),
    CONCAT(@project_id, 'cch_complaint_sources'),
    CONCAT(@project_id, 'cch_shipping_services'),
    CONCAT(@project_id, 'cch_offices'),
    CONCAT(@project_id, 'cch_document_types'),
    CONCAT(@project_id, 'cch_handling_statuses'),
    CONCAT(@project_id, 'cch_followup_statuses'),
    CONCAT(@project_id, 'cch_help_categories'),
    CONCAT(@project_id, 'cch_holiday_calendar'),
    CONCAT(@project_id, 'cch_timezones'),
    CONCAT(@project_id, 'cch_languages')
)
ORDER BY Table_Name;

-- ========================================================================
-- OPTIONAL: CHECK ALL CS PERMISSIONS
-- ========================================================================

SELECT 
    REPLACE(Table_Name, @project_id, '') AS Table_Variable,
    Permission,
    CONCAT(
        IF(Permission & 1, 'Add ', ''),
        IF(Permission & 2, 'Delete ', ''),
        IF(Permission & 4, 'Edit ', ''),
        IF(Permission & 8, 'List ', ''),
        IF(Permission & 16, 'Admin ', ''),
        IF(Permission & 32, 'View ', '')
    ) AS Granted_Actions
FROM cch_userlevelpermissions
WHERE User_Level_ID = @cs_level
ORDER BY Table_Name;

-- ========================================================================
-- SUCCESS MESSAGE
-- ========================================================================

SELECT 
    '✓ CS Level 3 permissions updated successfully!' AS Status,
    'Now CS users can view all master data dropdowns' AS Message,
    'Restart backend service or clear cache if needed' AS Next_Step;
