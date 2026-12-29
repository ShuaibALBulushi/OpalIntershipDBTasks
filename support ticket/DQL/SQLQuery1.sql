USE SupportTicketDB;
GO


SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES
    (1, 'Administrator'),
    (2, 'Agent'),
    (3, 'Customer');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT [user] ON;
INSERT INTO [user] (user_id, role_id, first_name, last_name, email, password_hash) VALUES
    (1, 2, 'Ana',  'Agent',    'ana@support.com', 'hash_ana'),
    (2, 2, 'Ben',  'Agent',    'ben@support.com', 'hash_ben'),
    (3, 3, 'Cara', 'Customer', 'cara@acme.com',   'hash_cara'),
    (4, 3, 'Dan',  'Customer', 'dan@globex.com',  'hash_dan'),
    (5, 3, 'Eve',  'Customer', 'eve@initech.com', 'hash_eve');
SET IDENTITY_INSERT [user] OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name) VALUES
    (10, 3, 'Acme'),
    (11, 4, 'Globex'),
    (12, 5, 'Initech');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id) VALUES
    (1, 'Billing',   NULL),
    (2, 'Invoice',   1),
    (3, 'Technical', NULL),
    (4, 'Login',     3);
SET IDENTITY_INSERT ticket_category OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, category_id, subject, description,
                    channel, status, created_at, closed_at) VALUES
    (100, 'T-100', 3, 2, 'Wrong invoice total', 'The invoice total is incorrect.', 'Email', 'Open',   '2026-01-10T09:00:00', NULL),
    (101, 'T-101', 4, 4, 'Cannot log in',       'Login page shows an error.',      'Web',   'Closed', '2026-01-11T10:00:00', '2026-01-12T15:00:00'),
    (102, 'T-102', 3, 2, 'Invoice question',    'Need help reading my invoice.',   'Chat',  'Open',   '2026-01-13T11:00:00', NULL);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal, created_at) VALUES
    (1, 100, 3, 'My invoice total is wrong, see the attached file.', 0, '2026-01-10T09:00:00'),
    (2, 100, 1, 'Internal: checking with the finance team.',         1, '2026-01-10T09:30:00'),
    (3, 101, 4, 'I cannot log in to my account.',                    0, '2026-01-11T10:00:00'),
    (4, 102, 3, 'Here is a screenshot of my invoice.',               0, '2026-01-13T11:00:00');
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment (attachment_id, message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes) VALUES
    (1, 1, 3, 'invoice.pdf', '/files/invoice.pdf', 'pdf', 20480),
    (2, 2, 1, 'notes.txt',   '/files/notes.txt',   'txt', 1024),
    (3, 4, 3, 'chat.png',    '/files/chat.png',    'png', 51200);
SET IDENTITY_INSERT ticket_attachment OFF;

GO


-------------------------------------------------------------------

-- 1
SELECT *
FROM ticket;

-- 2
SELECT company_name AS [company_name]
FROM customer_profile
ORDER BY company_name ASC;

-- 3
SELECT *
FROM ticket
WHERE [status] = 'Open';

-- 4
SELECT *
FROM ticket
WHERE channel = 'Email' OR channel = 'Chat';

-- 5
SELECT *
FROM ticket_category
WHERE parent_category_id IS NULL;

-- 6
SELECT *
FROM ticket_message
WHERE ticket_id = 100
ORDER BY created_at ASC;

-- 7
SELECT *
FROM ticket_message
WHERE is_internal = 1;

-- 8
SELECT *
FROM ticket_category
WHERE category_name LIKE 'L%';

-- 9
SELECT *
FROM customer_profile
WHERE company_name LIKE '%e%';

-- 10
SELECT *
FROM ticket_attachment
WHERE file_name LIKE '%.png';

-- 11
SELECT TOP 2 *
FROM ticket
ORDER BY ticket_number DESC;

-- 12
SELECT TOP 3 *
FROM [user]
ORDER BY first_name ASC;
