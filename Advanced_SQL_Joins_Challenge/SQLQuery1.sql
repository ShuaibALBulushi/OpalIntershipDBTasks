-- ========== document management ==========
use documentmanagementdb;
go

-- 1
select
    d.title as document_title,
    f.folder_name,
    parent.folder_name as parent_folder_name,
    dep.department_name
from document as d
inner join folder as f
    on d.folder_id = f.folder_id
left join folder as parent
    on f.parent_folder_id = parent.folder_id
inner join department as dep
    on f.department_id = dep.department_id
order by d.title;

-- 2
select
    d.title as document_title,
    f.folder_name,
    fd.department_name as folder_department,
    u.email as recipient_email,
    ud.department_name as recipient_department
from document_share as ds
inner join document as d
    on ds.document_id = d.document_id
inner join folder as f
    on d.folder_id = f.folder_id
inner join department as fd
    on f.department_id = fd.department_id
inner join [user] as u
    on ds.user_id = u.user_id
inner join department as ud
    on u.department_id = ud.department_id
where u.department_id <> f.department_id
order by d.title, u.email;

-- 3
select
    d.title as document_title,
    d.current_version_no
from document as d
left join document_version as dv
    on  d.document_id = dv.document_id
    and d.current_version_no = dv.version_number
where dv.version_id is null
order by d.title;

-- 4
select
    u.email as member_email,
    gm.group_id,
    gm.group_role
from group_member as gm
inner join [user] as u
    on gm.user_id = u.user_id
left join document_share as ds
    on  gm.user_id = ds.user_id
    and ds.is_active = 1
where ds.share_id is null
order by u.email, gm.group_id;
go

-- ========== help desk ==========
use helpdeskdb;
go

-- 5
select
    t.ticket_number,
    u.email as requester_email,
    u.department_id  as requester_department_id,
    tm.team_name,
    tm.department_id as team_department_id
from ticket as t
inner join userr as u
    on t.user_id = u.user_id
inner join team as tm
    on t.team_id = tm.team_id
where u.department_id <> tm.department_id
order by t.ticket_number;

-- 6
select
    t.ticket_number,
    u.email as technician_email
from ticket_assignment as ta
inner join ticket as t
    on ta.ticket_id = t.ticket_id
inner join userr as u
    on ta.technician_id = u.user_id
left join ticket_comment as c
    on  ta.ticket_id = c.ticket_id
    and ta.technician_id = c.user_id
where c.comment_id is null
order by t.ticket_number, u.email;

-- 7
select
    t.ticket_number,
    u1.email as technician_1_email,
    u2.email as technician_2_email
from ticket_assignment as a1
inner join ticket_assignment as a2
    on  a1.ticket_id = a2.ticket_id
    and a1.technician_id < a2.technician_id
inner join ticket as t
    on a1.ticket_id = t.ticket_id
inner join userr as u1
    on a1.technician_id = u1.user_id
inner join userr as u2
    on a2.technician_id = u2.user_id
order by t.ticket_number, u1.email, u2.email;

-- 8
select
    tm.team_name
from team as tm
left join ticket as t
    on  tm.team_id = t.team_id
    and t.status = 'Open'
where t.ticket_id is null
order by tm.team_name;
go

-- ========== support ticket ==========
use supportticketdb;
go

-- 9
select
    parent.category_name as top_level_category,
    child.category_name  as subcategory,
    t.ticket_number
from ticket_category as parent
inner join ticket_category as child
    on child.parent_category_id = parent.category_id
inner join ticket as t
    on t.category_id = child.category_id
where parent.parent_category_id is null
order by parent.category_name, child.category_name, t.ticket_number;

-- 10
select distinct
    t1.ticket_number as ticket_1_number,
    t2.ticket_number as ticket_2_number
from ticket_tag as tt1
inner join ticket_tag as tt2
    on  tt1.tag_id = tt2.tag_id
    and tt1.ticket_id < tt2.ticket_id
inner join ticket as t1
    on tt1.ticket_id = t1.ticket_id
inner join ticket as t2
    on tt2.ticket_id = t2.ticket_id
order by t1.ticket_number, t2.ticket_number;

-- 11
select
    t.ticket_number,
    t.subject
from ticket as t
left join ticket_message as m
    on  t.ticket_id = m.ticket_id
    and m.is_internal = 1
where m.message_id is null
order by t.ticket_number;

-- 12
select
    t.ticket_number,
    a.file_name,
    u.email as uploader_email
from ticket_attachment as a
inner join ticket_message as m
    on a.message_id = m.message_id
inner join ticket as t
    on m.ticket_id = t.ticket_id
inner join [user] as u
    on a.uploaded_by = u.user_id
left join ticket_assignment as ta
    on  t.ticket_id = ta.ticket_id
    and a.uploaded_by = ta.agent_id
where ta.assignment_id is null
order by t.ticket_number, a.file_name;
go