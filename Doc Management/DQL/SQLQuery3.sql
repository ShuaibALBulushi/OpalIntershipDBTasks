USE DocumentManagementDB;
GO


SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES
    (1, 'Administrator'),
    (2, 'Manager'),
    (3, 'Employee');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name) VALUES
    (1, 'Finance'),
    (2, 'IT');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT [user] ON;
INSERT INTO [user] (user_id, role_id, department_id, first_name, last_name, email, password_hash) VALUES
    (1, 1, 2, 'Ana',  'Admin',    'ana@company.com',  'hash_ana'),
    (2, 2, 1, 'Ben',  'Manager',  'ben@company.com',  'hash_ben'),
    (3, 3, 1, 'Cara', 'Employee', 'cara@company.com', 'hash_cara'),
    (4, 3, 2, 'Dan',  'Employee', 'dan@company.com',  'hash_dan');
SET IDENTITY_INSERT [user] OFF;

SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path) VALUES
    (100, 1, NULL, 2, 'Reports',  '/Reports'),
    (101, 1, 100,  2, '2026',     '/Reports/2026'),
    (102, 2, NULL, 1, 'Policies', '/Policies'),
    (103, 1, 100,  2, 'Archives', '/Reports/Archives');
SET IDENTITY_INSERT folder OFF;

SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title, status, current_version_no) VALUES
    (200, 101, 2, 'Annual Report', 'Published', 2),
    (201, 102, 1, 'IT Policy',     'Published', 1),
    (202, 103, 2, 'Budget',        'Draft',     0);
SET IDENTITY_INSERT document OFF;

SET IDENTITY_INSERT document_version ON;
INSERT INTO document_version (version_id, document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum) VALUES
    (300, 200, 2, 1, 'annual_report_v1.pdf', '/files/200/v1.pdf', 'pdf', 10240, 'abc'),
    (301, 200, 2, 2, 'annual_report_v2.pdf', '/files/200/v2.pdf', 'pdf', 12288, 'def'),
    (302, 201, 1, 1, 'it_policy_v1.pdf',     '/files/201/v1.pdf', 'pdf', 8192,  'ghi');
SET IDENTITY_INSERT document_version OFF;

INSERT INTO document_share (document_id, user_id, permission_level, shared_by, shared_at, expires_at, is_active) VALUES
    (200, 3, 'View', 2, '2026-01-10T09:00:00', NULL,                  1),
    (201, 2, 'Edit', 1, '2026-01-10T09:00:00', NULL,                  1),
    (202, 4, 'View', 2, '2025-01-01T00:00:00', '2025-02-01T00:00:00', 0);  -- expired

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by, reason) VALUES
    (400, 201, 2, 'Editing policy');
SET IDENTITY_INSERT document_lock OFF;

GO


----------------------------------------------------


-- 1
SELECT *
FROM [user];

-- 2
SELECT folder_name AS [folder_name]
FROM folder
ORDER BY folder_name ASC;

-- 3
SELECT *
FROM folder
WHERE parent_folder_id IS NULL;

-- 4
SELECT *
FROM folder
WHERE department_id = 1;

-- 5
SELECT *
FROM document
WHERE created_by = 2
ORDER BY title ASC;

-- 6
SELECT *
FROM document
WHERE current_version_no > 0;

-- 7
SELECT *
FROM document
WHERE title LIKE 'A%';

-- 8
SELECT *
FROM document
WHERE title LIKE '%o%';

-- 9
SELECT *
FROM [user]
WHERE first_name LIKE '%n';

-- 10
SELECT *
FROM document_share
WHERE permission_level = 'View'
ORDER BY document_id ASC;

-- 11
SELECT TOP 2 *
FROM document
ORDER BY current_version_no DESC;

-- 12
SELECT TOP 1 *
FROM document_version
WHERE document_id = 200
ORDER BY version_number DESC;
