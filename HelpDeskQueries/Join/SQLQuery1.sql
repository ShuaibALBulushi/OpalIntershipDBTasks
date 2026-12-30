use HelpDeskDB;

-- this is to know what is in the tables
select * from team;
select * from userr;
select * from TICKET_assignment;
select * from team_member;
select * from [role];
select * from department;
select * from ticket;
select * from asset;
select * from ticket_sla;
select * from TICKET_COMMENT;


-- 1
select ticket_number, team_name
from ticket t, team tm
where tm.team_id = t.team_id;

-- 2
select ticket_number, team_name, department_name
from ticket t, team tm, department d
where tm.team_id = t.team_id and d.department_id = tm.department_id;

-- 3
select team_name, ticket_number
from team tm left join ticket t
on t.team_id = tm.team_id;

-- 4
select team_name, ticket_number
from team tm left join ticket t
on t.team_id = tm.team_id
where ticket_number is null;

-- 5
select email, technician_id
from ticket_assignment ta right join userr ur
on ur.user_id = ta.technician_id
where ta.technician_id is not null;

-- 6
select team_name, ticket_number
from team tm full outer join ticket t
on t.team_id = tm.team_id;

-- 7
select team_name, role_name
from team, [role];

-- 8
select
    u1.email   as user1_email,
    u2.email   as user2_email,
    u1.role_id as shared_role_id
from userr u1 inner join userr u2
on  u1.role_id = u2.role_id AND u1.user_id < u2.user_id;

-- 9
select team_name, email, team_role
from team t, team_member tm, userr ur
where tm.team_id = t.team_id and ur.user_id = tm.user_id;

-- 10
select ticket_number, team_name, email, technician_id
from ticket t, team m, ticket_assignment ta, userr u
where 
    m.team_id = t.team_id and
    u.user_id = t.user_id and
    ta.ticket_id = t.ticket_id;


-- 11
select t.ticket_number, a.asset_tag, s.breached as 'SLA Breached'
from ticket t left join asset a
    on a.asset_id = t.asset_id

left join ticket_sla s
    on s.ticket_id = t.ticket_id;


-- 12
select
    t.ticket_number,
    c.content as internal_comment,
    u.email   as author_email
from ticket t
left join ticket_comment as c
    on  t.ticket_id = c.ticket_id and c.is_internal = 1
left join userr as u
    on c.user_id = u.user_id;
