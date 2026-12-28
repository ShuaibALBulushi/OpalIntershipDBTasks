USE SupportTicketDB;
GO


SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name, description) VALUES
    (1, 'Administrator', 'Full system access'),
    (2, 'Agent',         'Handles support tickets'),
    (3, 'Customer',      'Raises support tickets');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT [user] ON;
INSERT INTO [user] (user_id, role_id, first_name, last_name, email, password_hash) VALUES
    (1, 2, 'Ana',  'Agent',    'ana@support.com', 'hash_ana'),
    (2, 2, 'Ben',  'Agent',    'ben@support.com', 'hash_ben'),
    (3, 3, 'Cara', 'Customer', 'cara@acme.com',   'hash_cara'),
    (4, 3, 'Dan',  'Customer', 'dan@globex.com',  'hash_dan');
SET IDENTITY_INSERT [user] OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name) VALUES
    (10, 3, 'Acme'),
    (11, 4, 'Globex');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id) VALUES
    (1, 'Billing',   NULL),
    (2, 'Invoice',   1),
    (3, 'Technical', NULL);
SET IDENTITY_INSERT ticket_category OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, category_id, subject, description,
                    channel, status, created_at, closed_at) VALUES
    (100, 'T-100', 3, 2, 'Wrong invoice total', 'The invoice total is incorrect.', 'Email', 'Open',   '2026-01-10T09:00:00', NULL),
    (101, 'T-101', 4, 3, 'Cannot log in',       'Login page shows an error.',      'Web',   'Closed', '2026-01-11T10:00:00', '2026-01-12T15:00:00');
SET IDENTITY_INSERT ticket OFF;

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility) VALUES
    (100, 1, 1, 'Owner'),
    (101, 2, 1, 'Owner');

SET IDENTITY_INSERT tag ON;
INSERT INTO tag (tag_id, tag_name) VALUES
    (1, 'urgent'),
    (2, 'billing'),
    (3, 'vip');
SET IDENTITY_INSERT tag OFF;

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by) VALUES
    (100, 1, 1),
    (100, 2, 1),
    (101, 3, 2);

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal, created_at) VALUES
    (1, 100, 3, 'My invoice total is wrong, see the attached file.', 0, '2026-01-10T09:00:00'),
    (2, 100, 1, 'Internal: checking with the finance team.',         1, '2026-01-10T09:30:00');
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment (attachment_id, message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes) VALUES
    (1, 1, 3, 'invoice.pdf', '/files/invoice.pdf', 'pdf', 20480),
    (2, 2, 1, 'notes.txt',   '/files/notes.txt',   'txt', 1024);
SET IDENTITY_INSERT ticket_attachment OFF;
GO


INSERT INTO [user] (role_id, first_name, last_name, email, password_hash, phone)
VALUES (3, 'Eve', 'Customer', 'eve@initech.com', 'hash_eve', '555-0105');

INSERT INTO customer_profile (user_id, company_name, country)
VALUES (SCOPE_IDENTITY(), 'Initech', 'Oman');

SELECT u.user_id, u.first_name, u.email, cp.profile_id, cp.company_name
FROM [user] AS u
INNER JOIN customer_profile AS cp ON cp.user_id = u.user_id
WHERE u.email = 'eve@initech.com';
GO


INSERT INTO ticket_category (category_name, description, parent_category_id)
VALUES ('Account', 'Account related issues', NULL);

INSERT INTO ticket_category (category_name, description, parent_category_id)
VALUES ('Password Reset', 'Password problems', SCOPE_IDENTITY());

SELECT child.category_name AS child_category, parent.category_name AS parent_category
FROM ticket_category AS child
INNER JOIN ticket_category AS parent ON parent.category_id = child.parent_category_id
ORDER BY parent.category_name, child.category_name;
GO


DECLARE @eve_id      INT = (SELECT user_id FROM [user] WHERE email = 'eve@initech.com');
DECLARE @category_id INT = (SELECT category_id FROM ticket_category WHERE category_name = 'Password Reset');

INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description, channel, priority, status) VALUES
    ('T-102', @eve_id, @category_id, 'Reset link not working', 'The reset link has expired.',   'Web',   'High', 'Open'),
    ('T-103', @eve_id, 3,            'Page loads slowly',      'Dashboard takes a minute.',     'Phone', 'Low',  'Open');

SELECT ticket_id, ticket_number, requester_id, category_id, status
FROM ticket
WHERE ticket_number IN ('T-102', 'T-103')
ORDER BY ticket_number;
GO


DECLARE @ticket_id INT = (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102');

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility) VALUES
    (@ticket_id, 1, 1, 'Owner'),
    (@ticket_id, 2, 1, 'Helper');

SELECT ticket_id, agent_id, responsibility
FROM ticket_assignment
WHERE ticket_id = @ticket_id
ORDER BY agent_id;
GO


INSERT INTO tag (tag_name, description) VALUES ('login', 'Login and password issues');

DECLARE @tag_id    INT = SCOPE_IDENTITY();
DECLARE @ticket_id INT = (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102');

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by) VALUES
    (101,        @tag_id, 2),
    (@ticket_id, @tag_id, 1);

SELECT t.ticket_number, tg.tag_name
FROM ticket_tag AS tt
INNER JOIN ticket AS t  ON t.ticket_id = tt.ticket_id
INNER JOIN tag    AS tg ON tg.tag_id   = tt.tag_id
WHERE tt.tag_id = @tag_id
ORDER BY t.ticket_number;
GO


DECLARE @ticket_id INT = (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102');
DECLARE @eve_id    INT = (SELECT user_id FROM [user] WHERE email = 'eve@initech.com');

INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal, created_at) VALUES
    (@ticket_id, @eve_id, 'The reset link says it has expired.',      0, '2026-01-15T08:00:00'),
    (@ticket_id, 1,       'Internal: token lifetime looks too short.', 1, '2026-01-15T08:20:00');

SELECT message_id, author_id, message_body, is_internal
FROM ticket_message
WHERE ticket_id = @ticket_id
ORDER BY message_id;
GO


DECLARE @eve_id     INT = (SELECT user_id FROM [user] WHERE email = 'eve@initech.com');
DECLARE @message_id INT = (SELECT MIN(message_id) FROM ticket_message WHERE author_id = @eve_id);

INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES (@message_id, @eve_id, 'error.png', '/files/error.png', 'png', 51200);

SELECT a.attachment_id, a.file_name, a.message_id, u.first_name AS uploaded_by
FROM ticket_attachment AS a
INNER JOIN [user] AS u ON u.user_id = a.uploaded_by
WHERE a.message_id = @message_id;
GO


SELECT t.ticket_number,
       u.email            AS requester_email,
       c.category_name,
       COUNT(ta.agent_id) AS agent_count
FROM ticket AS t
INNER JOIN [user]            AS u  ON u.user_id     = t.requester_id
INNER JOIN ticket_category   AS c  ON c.category_id = t.category_id
LEFT  JOIN ticket_assignment AS ta ON ta.ticket_id  = t.ticket_id
GROUP BY t.ticket_number, u.email, c.category_name
ORDER BY t.ticket_number;
GO


SELECT t.ticket_number,
       COUNT(tt.tag_id) AS tag_count
FROM ticket AS t
LEFT JOIN ticket_tag AS tt ON tt.ticket_id = t.ticket_id
GROUP BY t.ticket_number
ORDER BY t.ticket_number;
GO


SELECT m.message_id,
       u.first_name AS author,
       m.message_body,
       CASE WHEN m.is_internal = 1 THEN 'Internal' ELSE 'Public' END AS visibility,
       m.created_at
FROM ticket_message AS m
INNER JOIN [user] AS u ON u.user_id = m.author_id
WHERE m.ticket_id = 100
ORDER BY m.created_at, m.message_id;
GO


UPDATE ticket
SET closed_at = SYSDATETIME(), updated_at = SYSDATETIME()
WHERE status = 'Closed' AND closed_at IS NULL;
SELECT @@ROWCOUNT AS rows_updated_11a;


UPDATE ticket
SET status = 'Closed', closed_at = SYSDATETIME(), updated_at = SYSDATETIME()
WHERE ticket_number = 'T-103' AND status <> 'Closed';
SELECT @@ROWCOUNT AS rows_updated_11b;

SELECT ticket_number, status, closed_at FROM ticket ORDER BY ticket_number;
GO


SELECT t.ticket_number, COUNT(*) AS tag_count
FROM ticket AS t
INNER JOIN ticket_tag AS tt ON tt.ticket_id = t.ticket_id
GROUP BY t.ticket_number
HAVING COUNT(*) > 1
ORDER BY t.ticket_number;

SELECT t.ticket_number
FROM ticket AS t
WHERE EXISTS (SELECT 1 FROM ticket_message AS m
              WHERE m.ticket_id = t.ticket_id AND m.is_internal = 1)
ORDER BY t.ticket_number;


DELETE FROM ticket_tag
WHERE ticket_id = 101
  AND tag_id = (SELECT tag_id FROM tag WHERE tag_name = 'login');
SELECT @@ROWCOUNT AS rows_deleted;
GO



BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description, channel)
    VALUES ('T-104', 3, 1, 'Refund request', 'Please refund a duplicate charge.', 'Chat');

    DECLARE @ok_id INT = SCOPE_IDENTITY();

    INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
    VALUES (@ok_id, 2, 1, 'Owner');

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    VALUES (@ok_id, 2, 2);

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

    INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description, channel)
    VALUES ('T-105', 4, 3, 'Will be rolled back', 'This ticket must not be saved.', 'Web');

    DECLARE @bad_id INT = SCOPE_IDENTITY();

    INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
    VALUES (@bad_id, 1, 1, 'Owner');

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by) VALUES (@bad_id, 1, 1);
    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by) VALUES (@bad_id, 1, 1);  -- duplicate: fails

    COMMIT TRANSACTION;
    SELECT 'COMMITTED' AS result_12b;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'ROLLED BACK' AS result_12b, ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO

SELECT ticket_id, ticket_number, subject
FROM ticket
WHERE ticket_number IN ('T-104', 'T-105');
GO