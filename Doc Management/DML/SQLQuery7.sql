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
    (3, 3, 1, 'Cara', 'Employee', 'cara@company.com', 'hash_cara');
SET IDENTITY_INSERT [user] OFF;

SET IDENTITY_INSERT user_group ON;
INSERT INTO user_group (group_id, group_name, department_id) VALUES
    (10, 'Finance',  1),
    (11, 'Auditors', 1);
SET IDENTITY_INSERT user_group OFF;

INSERT INTO group_member (group_id, user_id, group_role) VALUES
    (10, 2, 'Owner'),
    (11, 3, 'Member');

SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path) VALUES
    (100, 1, NULL, 2, 'Reports',  '/Reports'),
    (101, 1, 100,  2, '2026',     '/Reports/2026'),
    (102, 2, NULL, 1, 'Policies', '/Policies');
SET IDENTITY_INSERT folder OFF;

SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title, status, current_version_no) VALUES
    (200, 101, 2, 'Annual Report', 'Published', 2),
    (201, 102, 1, 'IT Policy',     'Published', 1);
SET IDENTITY_INSERT document OFF;


SET IDENTITY_INSERT document_version ON;
INSERT INTO document_version (version_id, document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum) VALUES
    (300, 200, 2, 1, 'annual_report_v1.pdf', '/files/200/v1.pdf', 'pdf', 10240, 'abc'),
    (301, 200, 2, 2, 'annual_report_v2.pdf', '/files/200/v2.pdf', 'pdf', 12288, 'def');
SET IDENTITY_INSERT document_version OFF;

INSERT INTO document_share (document_id, user_id, permission_level, shared_by) VALUES
    (200, 3, 'View', 2),
    (201, 2, 'Edit', 1);

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by, expires_at, reason) VALUES
    (400, 201, 2, NULL, 'Editing policy');
SET IDENTITY_INSERT document_lock OFF;
GO


INSERT INTO department (department_name, location) VALUES ('Human Resources', 'Building B');
DECLARE @dept_id INT = SCOPE_IDENTITY();

INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (2, @dept_id, 'Dina', 'Manager', 'dina@company.com', 'hash_dina');
DECLARE @user_id INT = SCOPE_IDENTITY();

INSERT INTO user_group (group_name, department_id, description)
VALUES ('HR Team', @dept_id, 'Human resources staff');
DECLARE @group_id INT = SCOPE_IDENTITY();

INSERT INTO group_member (group_id, user_id, group_role) VALUES (@group_id, @user_id, 'Owner');

SELECT d.department_name, u.first_name, g.group_name, gm.group_role
FROM group_member AS gm
INNER JOIN user_group AS g ON g.group_id      = gm.group_id
INNER JOIN [user]     AS u ON u.user_id       = gm.user_id
INNER JOIN department AS d ON d.department_id = g.department_id
WHERE gm.group_id = @group_id;
GO



DECLARE @dept_id INT = (SELECT department_id FROM department WHERE department_name = 'Human Resources');
DECLARE @dina_id INT = (SELECT user_id FROM [user] WHERE email = 'dina@company.com');

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (@dept_id, NULL, @dina_id, 'HR', '/HR');

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (@dept_id, SCOPE_IDENTITY(), @dina_id, 'Onboarding', '/HR/Onboarding');

SELECT folder_id, folder_name, parent_folder_id, folder_path
FROM folder
WHERE department_id = @dept_id
ORDER BY folder_id;
GO



DECLARE @folder_id INT = (SELECT folder_id FROM folder WHERE folder_path = '/HR/Onboarding');
DECLARE @dina_id   INT = (SELECT user_id FROM [user] WHERE email = 'dina@company.com');

INSERT INTO document (folder_id, created_by, title, description, status, current_version_no)
VALUES (@folder_id, @dina_id, 'Employee Handbook', 'Guide for new staff', 'Draft', 0);

SELECT document_id, folder_id, title, current_version_no
FROM document
WHERE title = 'Employee Handbook';
GO



DECLARE @doc_id  INT = (SELECT document_id FROM document WHERE title = 'Employee Handbook');
DECLARE @dina_id INT = (SELECT user_id FROM [user] WHERE email = 'dina@company.com');

INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum, change_note) VALUES
    (@doc_id, @dina_id, 1, 'handbook_v1.docx', '/files/handbook/v1.docx', 'docx', 30720, 'hb1', 'First draft'),
    (@doc_id, @dina_id, 2, 'handbook_v2.docx', '/files/handbook/v2.docx', 'docx', 32768, 'hb2', 'Added leave policy');

UPDATE document
SET current_version_no = (SELECT MAX(version_number) FROM document_version WHERE document_id = @doc_id),
    updated_at = SYSDATETIME()
WHERE document_id = @doc_id;
SELECT @@ROWCOUNT AS rows_updated;

SELECT d.title, d.current_version_no, v.version_number, v.file_name
FROM document AS d
INNER JOIN document_version AS v ON v.document_id = d.document_id
WHERE d.document_id = @doc_id
ORDER BY v.version_number;
GO


DECLARE @doc_id  INT = (SELECT document_id FROM document WHERE title = 'Employee Handbook');
DECLARE @dina_id INT = (SELECT user_id FROM [user] WHERE email = 'dina@company.com');

INSERT INTO document_share (document_id, user_id, permission_level, shared_by) VALUES
    (@doc_id, 1, 'Edit', @dina_id),
    (@doc_id, 3, 'View', @dina_id);

INSERT INTO document_share (document_id, user_id, permission_level, shared_by, shared_at, expires_at)
VALUES (201, 3, 'View', 1, '2025-01-01T00:00:00', '2025-02-01T00:00:00');

SELECT document_id, user_id, permission_level, expires_at
FROM document_share
ORDER BY document_id, user_id;
GO



DECLARE @doc_id  INT = (SELECT document_id FROM document WHERE title = 'Employee Handbook');
DECLARE @dina_id INT = (SELECT user_id FROM [user] WHERE email = 'dina@company.com');

INSERT INTO document_lock (document_id, locked_by, expires_at, reason)
VALUES (@doc_id, @dina_id, DATEADD(DAY, 1, SYSDATETIME()), 'Final review');

SELECT lock_id, document_id, locked_by, expires_at
FROM document_lock
ORDER BY lock_id;
GO



SELECT child.folder_id,
       COALESCE(parent.folder_name, '(root)') AS parent_folder,
       child.folder_name                      AS folder_name,
       CASE WHEN parent.folder_id IS NULL
            THEN CONCAT('/', child.folder_name)
            ELSE CONCAT('/', parent.folder_name, '/', child.folder_name)
       END AS path
FROM folder AS child
LEFT JOIN folder AS parent ON parent.folder_id = child.parent_folder_id
ORDER BY path;
GO



SELECT d.document_id,
       d.title,
       f.folder_name,
       COUNT(v.version_id) AS version_count
FROM document AS d
INNER JOIN folder           AS f ON f.folder_id   = d.folder_id
LEFT  JOIN document_version AS v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, f.folder_name
ORDER BY d.title;
GO



SELECT d.document_id,
       d.title,
       v.version_number AS latest_version,
       v.file_name,
       v.checksum
FROM document AS d
INNER JOIN document_version AS v ON v.document_id = d.document_id
WHERE v.version_number = (SELECT MAX(v2.version_number)
                          FROM document_version AS v2
                          WHERE v2.document_id = d.document_id)
ORDER BY d.document_id;
GO



SELECT d.document_id,
       d.title,
       s.permission_level,
       sharer.first_name AS shared_by
FROM document_share AS s
INNER JOIN document AS d      ON d.document_id  = s.document_id
INNER JOIN [user]   AS sharer ON sharer.user_id = s.shared_by
WHERE s.user_id = 3
  AND s.is_active = 1
  AND (s.expires_at IS NULL OR s.expires_at > SYSDATETIME())
ORDER BY d.title;
GO



SELECT d.document_id,
       d.title,
       u.first_name AS locked_by,
       l.locked_at,
       l.expires_at,
       l.reason
FROM document_lock AS l
INNER JOIN document AS d ON d.document_id = l.document_id
INNER JOIN [user]   AS u ON u.user_id     = l.locked_by
WHERE l.expires_at IS NULL OR l.expires_at > SYSDATETIME()
ORDER BY d.document_id;
GO



SELECT document_id, COUNT(*) AS version_count
FROM document_version
GROUP BY document_id
HAVING COUNT(*) > 1
ORDER BY document_id;


SELECT d.document_id, d.title, d.current_version_no
FROM document AS d
WHERE NOT EXISTS (SELECT 1 FROM document_version AS v
                  WHERE v.document_id = d.document_id
                    AND v.version_number = d.current_version_no);


UPDATE document_share
SET is_active = 0
WHERE is_active = 1 AND expires_at <= SYSDATETIME();
SELECT @@ROWCOUNT AS rows_updated;


DELETE FROM document_lock
WHERE document_id = (SELECT document_id FROM document WHERE title = 'Employee Handbook');
SELECT @@ROWCOUNT AS rows_deleted;
GO


BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO document (folder_id, created_by, title, current_version_no)
    VALUES (101, 2, 'Budget Plan', 1);

    DECLARE @ok_id INT = SCOPE_IDENTITY();

    INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
    VALUES (@ok_id, 2, 1, 'budget_v1.xlsx', '/files/budget/v1.xlsx', 'xlsx', 8192, 'bp1');

    INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
    VALUES (@ok_id, 3, 'Comment', 2);

    COMMIT TRANSACTION;
    SELECT 'COMMITTED' AS result_12a;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'ROLLED BACK' AS result_12a, ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO



BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO document (folder_id, created_by, title, current_version_no)
    VALUES (101, 2, 'Rolled Back Document', 1);

    DECLARE @bad_id INT = SCOPE_IDENTITY();

    INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
    VALUES (@bad_id, 2, 1, 'bad_v1.pdf', '/files/bad/v1.pdf', 'pdf', 1024, 'bad1');

    INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
    VALUES (@bad_id, 3, 'View', 2);

    INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
    VALUES (@bad_id, 2, 1, 'bad_v1_again.pdf', '/files/bad/v1b.pdf', 'pdf', 1024, 'bad2');  -- duplicate: fails

    COMMIT TRANSACTION;
    SELECT 'COMMITTED' AS result_12b;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'ROLLED BACK' AS result_12b, ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO


SELECT document_id, title, current_version_no
FROM document
WHERE title IN ('Budget Plan', 'Rolled Back Document');
GO