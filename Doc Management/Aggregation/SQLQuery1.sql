use DocumentManagementDB;

-- 1
select count(*) as document_count
from document;

-- 2
select count(*) as document_count
from document
where current_version_no > 0;

-- 3
select count(distinct created_by)
from document;

-- 4
select folder_id, count(*)
from document
group by folder_id;

-- 5
select min(current_version_no) as min_version, 
max(current_version_no) as max_version, 
cast(avg(cast(dv.version_number as decimal(10,2))) as decimal(10,2)) as avg_v_number
from document d left join document_version dv
on dv.document_id = d.document_id;

-- 6
select document_id, cast(avg(cast(version_number as decimal(10,2))) as decimal(10,2)) as average_version
from document_version
group by document_id
having avg(cast(version_number as decimal(10,2))) > 1;

-- 7
select count(version_number) as versions , document_id
from document_version
where version_number >= 2
group by document_id;

-- 8
select document_id, count(*) as version_count
from document_version
group by document_id
having count(*) > 1;

-- 9
select folder_id, count(*) as document_count
from document
group by folder_id
order by document_count desc, folder_id;

-- 10
select
    f.folder_id,
    f.folder_name,
    count(d.document_id) as document_count
from folder as f
left join document as d
    on f.folder_id = d.folder_id
where d.title like 'A%'
group by f.folder_id, f.folder_name
order by f.folder_id;

----
----

select
    f.folder_id,
    f.folder_name,
    count(d.document_id) as document_count
from folder as f
left join document as d
    on  f.folder_id = d.folder_id
    and d.title like 'A%'
group by f.folder_id, f.folder_name
order by f.folder_id;

-- 11
select top (2)
    folder_id,
    count(*) as document_count
from document
group by folder_id
order by document_count desc, folder_id;

-- 12
select
    d.folder_id,
    count(*) as document_count
from document as d
group by d.folder_id
having count(*) > 0
order by d.folder_id;
 
