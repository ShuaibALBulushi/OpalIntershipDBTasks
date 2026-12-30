use DocumentManagementDB;
go

-- 1
select
    d.title as document_title,
    f.folder_name
from document as d
inner join folder as f
    on d.folder_id = f.folder_id
order by d.title;

-- 2
select
    d.title as document_title,
    f.folder_name,
    dep.department_name
from document as d
inner join folder as f
    on d.folder_id = f.folder_id
inner join department as dep
    on f.department_id = dep.department_id
order by d.title;

-- 3
select
    f.folder_name,
    d.title as document_title
from folder as f
left join document as d
    on f.folder_id = d.folder_id
order by f.folder_name, d.title;

-- 4
select
    f.folder_name
from folder as f
left join document as d
    on f.folder_id = d.folder_id
where d.document_id is null
order by f.folder_name;

-- 5
select
    u.email as user_email,
    ds.permission_level
from document_share as ds
right join [user] as u
    on ds.user_id = u.user_id
order by u.email, ds.permission_level;

-- 6
select
    f.folder_name,
    d.title as document_title
from folder as f
full outer join document as d
    on f.folder_id = d.folder_id
order by f.folder_name, d.title;

-- 7
select
    r.role_name,
    dep.department_name
from role as r
cross join department as dep
order by r.role_name, dep.department_name;

-- 8
select
    child.folder_name  as child_folder_name,
    parent.folder_name as parent_folder_name
from folder as child
inner join folder as parent
    on child.parent_folder_id = parent.folder_id
order by parent.folder_name, child.folder_name;

-- 9
select
    g.group_name,
    u.email as member_email,
    gm.group_role
from group_member as gm
inner join user_group as g
    on gm.group_id = g.group_id
inner join [user] as u
    on gm.user_id = u.user_id
order by g.group_name, u.email;

-- 10
select
    d.title as document_title,
    dv.version_number,
    u.email as uploader_email,
    dep.department_name as uploader_department
from document_version as dv
inner join document as d
    on dv.document_id = d.document_id
inner join [user] as u
    on dv.uploaded_by = u.user_id
inner join department as dep
    on u.department_id = dep.department_id
order by d.title, dv.version_number;

-- 11
select
    d.title as document_title,
    recipient.email as share_recipient_email,
    locker.email    as lock_holder_email
from document as d
left join document_share as ds
    on d.document_id = ds.document_id
left join [user] as recipient
    on ds.user_id = recipient.user_id
left join document_lock as dl
    on d.document_id = dl.document_id
left join [user] as locker
    on dl.locked_by = locker.user_id
order by d.title, recipient.email;

-- 12
select
    d.title as document_title,
    u.email as active_recipient_email,
    ds.permission_level
from document as d
left join document_share as ds
    on  d.document_id = ds.document_id
    and ds.is_active = 1
left join [user] as u
    on ds.user_id = u.user_id
order by d.title, u.email;