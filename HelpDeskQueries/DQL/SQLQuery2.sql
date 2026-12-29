USE HelpDeskDB;
GO

ALTER TABLE ticket ALTER COLUMN category VARCHAR(50);
ALTER TABLE ticket ALTER COLUMN priority VARCHAR(20);
ALTER TABLE ticket ALTER COLUMN status   VARCHAR(20);
GO


SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES
(2, 'Manager'),
(3, 'Technician'),
(4, 'Employee');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name) VALUES
(1, 'IT'),
(2, 'HR');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT team ON;
INSERT INTO team (team_id, department_id, team_name) VALUES
(10, 1, 'Incident Team'),
(11, 1, 'Request Team');
SET IDENTITY_INSERT team OFF;

SET IDENTITY_INSERT userr ON;
INSERT INTO userr (user_id, role_id, department_id, first, email, is_active) VALUES
(1, 2, 1, 'Ana',  'ana@example.com',  1),
(2, 3, 1, 'Ben',  'ben@example.com',  1),
(3, 4, 2, 'Cara', 'cara@example.com', 1),
(4, 3, 1, 'Dan',  'dan@example.com',  1);
SET IDENTITY_INSERT userr OFF;

SET IDENTITY_INSERT asset ON;
INSERT INTO asset (asset_id, asset_tag, status, user_id) VALUES
(200, 'LAP-01', 'Active',  3),
(201, 'MON-02', 'Active',  NULL),
(202, 'PRN-03', 'Retired', NULL);
SET IDENTITY_INSERT asset OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, user_id, team_id, asset_id, status, priority) VALUES
(300, 'INC-100', 3, 10, 200,  'Open',   'High'),
(301, 'REQ-101', 1, 11, NULL, 'Closed', 'Low'),
(302, 'INC-102', 3, 10, NULL, 'Open',   'Critical');
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, breached) VALUES
(400, 300, 60,   480,  0),
(401, 301, NULL, NULL, 0),   
(402, 302, 15,   120,  1);
SET IDENTITY_INSERT ticket_sla OFF;

SET IDENTITY_INSERT TICKET_COMMENT ON;
INSERT INTO TICKET_COMMENT (comment_id, ticket_id, user_id, is_internal) VALUES
(1, 300, 2, 1),
(2, 300, 3, 0),
(3, 302, 2, 1);
SET IDENTITY_INSERT TICKET_COMMENT OFF;
GO


------------------------------------------------------------

-- 1
select * from ticket;

-- 2
select ticket_number as [ticket_no] 
from ticket
order by ticket_number asc;

-- 3
select * from ticket
where [status] = 'Open';

-- 4
select *
from ticket
where [status] = 'Open' and [priority] in ('High','Critical');

-- 5
select *
from ticket
where asset_id is null;

-- 6
select *
from ticket
where ticket_number like 'INC%';

-- 7
-- select * from asset;
select *
from asset
where asset_tag like '%02';


-- 8
-- select * from userr;
select * 
from userr
where [first] like '%a%';

-- 9
select *
from asset
where [status] = 'Active' and user_id is null;

-- 10
-- select * from ticket_sla;
select *
from ticket_sla
where breached = 1 and 
target_response_min is not null and
target_resolution_min is not null;

-- 11
select top 2 *
from ticket
order by ticket_id desc;

-- 12
select top 1 *
from ticket_sla
where target_response_min is not null 
order by target_response_min;
