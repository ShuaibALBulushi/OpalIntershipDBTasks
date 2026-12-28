USE HelpDeskDB;
GO


ALTER TABLE ticket ALTER COLUMN category VARCHAR(50) NULL;
ALTER TABLE ticket ALTER COLUMN priority VARCHAR(20) NULL;
ALTER TABLE ticket ALTER COLUMN status   VARCHAR(20) NULL;
ALTER TABLE ticket_sla ALTER COLUMN first_response_at DATETIME2 NULL;
GO


DECLARE @sql NVARCHAR(MAX) = N'';

SELECT @sql = @sql + N'ALTER TABLE ' + QUOTENAME(OBJECT_NAME(kc.parent_object_id))
                   + N' DROP CONSTRAINT ' + QUOTENAME(kc.name) + N'; '
FROM sys.key_constraints AS kc
WHERE kc.type = 'UQ'
  AND kc.parent_object_id IN (OBJECT_ID('team_member'), OBJECT_ID('ticket_assignment'));

EXEC sys.sp_executesql @sql;
GO

ALTER TABLE team_member       ADD CONSTRAINT UQ_team_member       UNIQUE (team_id, user_id);
ALTER TABLE ticket_assignment ADD CONSTRAINT UQ_ticket_assignment UNIQUE (ticket_id, technician_id);
GO


SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES
    (1, 'Admin'),
    (2, 'Manager'),
    (3, 'Technician'),
    (4, 'Requester');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name) VALUES
    (1, 'IT'),
    (2, 'Finance'),
    (3, 'HR');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT userr ON;
INSERT INTO userr (user_id, role_id, department_id, [first], [last], email, password_hash, is_active) VALUES
    (1, 2, 1, 'Ana',  'Manager',    'ana@company.com',  'hash_ana',  1),
    (2, 3, 1, 'Ben',  'Technician', 'ben@company.com',  'hash_ben',  1),
    (3, 4, 2, 'Cara', 'Requester',  'cara@company.com', 'hash_cara', 1);
SET IDENTITY_INSERT userr OFF;

SET IDENTITY_INSERT team ON;
INSERT INTO team (team_id, department_id, team_name) VALUES
    (10, 1, 'Network'),
    (11, 1, 'Applications');
SET IDENTITY_INSERT team OFF;

INSERT INTO team_member (team_id, user_id, team_role, joined_at, is_active) VALUES
    (10, 2, 'Lead',   '2026-01-01', 1),
    (11, 1, 'Member', '2026-01-01', 1);

SET IDENTITY_INSERT asset ON;
INSERT INTO asset (asset_id, asset_tag, asset_type, status, user_id) VALUES
    (200, 'LAP-01', 'Laptop',  'Active', 3),
    (201, 'MON-02', 'Monitor', 'Active', NULL);
SET IDENTITY_INSERT asset OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, user_id, team_id, asset_id, title, category, priority, status, created_at) VALUES
    (300, 'INC-100', 3, 10, 200,  'Laptop has no network', 'Incident', 'High', 'Open',   '2026-01-10'),
    (301, 'REQ-101', 1, 11, NULL, 'Software access',       'Request',  'Low',  'Closed', '2026-01-08');
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, breached) VALUES
    (400, 300, 60,   480,  0),
    (401, 301, NULL, NULL, 0);
SET IDENTITY_INSERT ticket_sla OFF;

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status) VALUES
    (300, 2, 1, 'Owner',  'Active'),
    (301, 2, 1, 'Helper', 'Completed');

SET IDENTITY_INSERT ticket_comment ON;
INSERT INTO ticket_comment (comment_id, ticket_id, user_id, content, is_internal, created_at) VALUES
    (1, 300, 2, 'Internal: checking the switch port.', 1, '2026-01-10'),
    (2, 300, 3, 'The laptop still cannot connect.',    0, '2026-01-10');
SET IDENTITY_INSERT ticket_comment OFF;
GO


INSERT INTO department (department_name, location) VALUES ('Operations', 'Building C');
DECLARE @dept_id INT = SCOPE_IDENTITY();

INSERT INTO team (department_id, team_name, description)
VALUES (@dept_id, 'Field Support', 'On-site support');
DECLARE @team_id INT = SCOPE_IDENTITY();

INSERT INTO userr (role_id, department_id, [first], [last], email, password_hash, phone, is_active)
VALUES (3, @dept_id, 'Dina', 'Technician', 'dina@company.com', 'hash_dina', '555-0104', 1);
DECLARE @user_id INT = SCOPE_IDENTITY();

INSERT INTO team_member (team_id, user_id, team_role, joined_at, is_active)
VALUES (@team_id, @user_id, 'Lead', '2026-01-12', 1);

SELECT d.department_name, t.team_name, u.[first] AS member_name, tm.team_role
FROM team_member AS tm
INNER JOIN team       AS t ON t.team_id       = tm.team_id
INNER JOIN userr      AS u ON u.user_id       = tm.user_id
INNER JOIN department AS d ON d.department_id = t.department_id
WHERE tm.team_id = @team_id;
GO


INSERT INTO asset (asset_tag, asset_type, serial_number, model, status, user_id, purchased_at)
VALUES ('LAP-03', 'Laptop', 'SN-0003', 'ThinkPad T14', 'Active', 3, '2025-11-01');

INSERT INTO ticket (ticket_number, user_id, team_id, asset_id, title, description, category, priority, status, created_at)
VALUES ('INC-102', 3, 10, SCOPE_IDENTITY(), 'Laptop will not start', 'Black screen on power on', 'Incident', 'High', 'Open', '2026-01-13');

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (SCOPE_IDENTITY(), 60, 480);

SELECT t.ticket_id, t.ticket_number, a.asset_tag
FROM ticket AS t
INNER JOIN asset AS a ON a.asset_id = t.asset_id
WHERE t.ticket_number = 'INC-102';
GO



INSERT INTO ticket (ticket_number, user_id, team_id, asset_id, title, description, category, priority, status, created_at)
VALUES ('REQ-103', 3, 11, NULL, 'New email account', 'Account for a new employee', 'Request', 'Medium', 'Open', '2026-01-14');

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (SCOPE_IDENTITY(), 240, 1440);

SELECT t.ticket_number, t.asset_id, s.sla_id, s.target_response_min, s.target_resolution_min
FROM ticket AS t
INNER JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
WHERE t.ticket_number = 'REQ-103';
GO



DECLARE @ticket_id INT = (SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102');
DECLARE @dina_id   INT = (SELECT user_id FROM userr WHERE email = 'dina@company.com');

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status) VALUES
    (@ticket_id, 2,        1, 'Owner',  'Active'),
    (@ticket_id, @dina_id, 1, 'Helper', 'Active');

SELECT ticket_id, technician_id, responsibility
FROM ticket_assignment
WHERE ticket_id = @ticket_id
ORDER BY technician_id;
GO



DECLARE @ticket_id INT = (SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102');

INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal, created_at) VALUES
    (@ticket_id, 2, 'Internal: probably a faulty battery.', 1, '2026-01-13'),
    (@ticket_id, 2, 'We are looking into your laptop.',     0, '2026-01-13');

SELECT comment_id, user_id, content, is_internal
FROM ticket_comment
WHERE ticket_id = @ticket_id
ORDER BY comment_id;
GO



SELECT t.ticket_number,
       t.title,
       CONCAT(u.[first], ' ', u.[last]) AS requester_name,
       tm.team_name,
       t.priority,
       t.status
FROM ticket AS t
INNER JOIN userr AS u  ON u.user_id  = t.user_id
INNER JOIN team  AS tm ON tm.team_id = t.team_id
WHERE t.status = 'Open' AND t.priority = 'High'
ORDER BY t.ticket_number;
GO



SELECT ticket_id, COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id
ORDER BY ticket_id;
GO



SELECT a.asset_id, a.asset_tag, a.asset_type, a.status
FROM asset AS a
LEFT JOIN ticket AS t ON t.asset_id = a.asset_id
WHERE t.ticket_id IS NULL
ORDER BY a.asset_tag;
GO



SELECT u.user_id,
       CONCAT(u.[first], ' ', u.[last]) AS technician_name,
       COUNT(ta.ticket_id)              AS assigned_tickets
FROM userr AS u
INNER JOIN role              AS r  ON r.role_id        = u.role_id
LEFT  JOIN ticket_assignment AS ta ON ta.technician_id = u.user_id
WHERE r.role_name = 'Technician'
GROUP BY u.user_id, u.[first], u.[last]
ORDER BY assigned_tickets DESC, u.user_id;
GO



UPDATE ticket
SET status = 'In Progress', updated_at = SYSDATETIME()
WHERE ticket_id = 300;
SELECT @@ROWCOUNT AS tickets_updated;

UPDATE ticket_sla
SET first_response_at = SYSDATETIME()
WHERE ticket_id = 300 AND first_response_at IS NULL;
SELECT @@ROWCOUNT AS slas_updated;

SELECT t.ticket_id, t.status, s.first_response_at
FROM ticket AS t
INNER JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
WHERE t.ticket_id = 300;
GO



DELETE FROM ticket_comment    WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS comments_deleted;

DELETE FROM ticket_assignment WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS assignments_deleted;

DELETE FROM ticket_sla        WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS slas_deleted;

DELETE FROM ticket            WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS tickets_deleted;

SELECT ticket_id, ticket_number, status FROM ticket ORDER BY ticket_id;
GO



SELECT t.ticket_number, COUNT(*) AS technician_count
FROM ticket AS t
INNER JOIN ticket_assignment AS ta ON ta.ticket_id = t.ticket_id
GROUP BY t.ticket_number
HAVING COUNT(*) > 1;


SELECT t.ticket_id, t.ticket_number
FROM ticket AS t
WHERE NOT EXISTS (SELECT 1 FROM ticket_sla AS s WHERE s.ticket_id = t.ticket_id);
GO



BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO ticket (ticket_number, user_id, team_id, asset_id, title, category, priority, status, created_at)
    VALUES ('INC-104', 3, 10, 201, 'Monitor flickering', 'Incident', 'Medium', 'Open', '2026-01-15');

    DECLARE @ok_id INT = SCOPE_IDENTITY();

    INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
    VALUES (@ok_id, 120, 960);

    INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status)
    VALUES (@ok_id, 2, 1, 'Owner', 'Active');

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

    INSERT INTO ticket (ticket_number, user_id, team_id, asset_id, title, category, priority, status, created_at)
    VALUES ('INC-105', 3, 10, NULL, 'Will be rolled back', 'Incident', 'Low', 'Open', '2026-01-16');

    DECLARE @bad_id INT = SCOPE_IDENTITY();

    INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
    VALUES (@bad_id, 120, 960);

    INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status)
    VALUES (@bad_id, 2, 1, 'Owner', 'Active');

    INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status)
    VALUES (@bad_id, 2, 1, 'Helper', 'Active');  

    COMMIT TRANSACTION;
    SELECT 'COMMITTED' AS result_12b;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'ROLLED BACK' AS result_12b, ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO


SELECT ticket_id, ticket_number, title
FROM ticket
WHERE ticket_number IN ('INC-104', 'INC-105');
GO