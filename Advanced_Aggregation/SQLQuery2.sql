-------------------------------
-------Support ticket----------
-------------------------------
use SupportTicketDB;

-- 1
select t.ticket_id, 
count(distinct tt.tag_id) as tag_count,
count(distinct tm.message_id) as message_count,
count(distinct ta.attachment_id) as attachment_count
from ticket t left join ticket_tag tt
	on tt.ticket_id = t.ticket_id
left join ticket_message tm
	on tm.ticket_id = t.ticket_id
left join ticket_attachment ta
	on ta.message_id = tm.message_id
group by t.ticket_id;

-- 2
select ticket_id
from ticket_message
group by ticket_id
having sum(case when is_internal = 0 then 1 else 0 end) >= 2
   and sum(case when is_internal = 1 then 1 else 0 end) >= 1
order by ticket_id;

-- 3
select
    t.category_id,
    t.ticket_id,
    t.status,
    latest.total
from ticket as t
inner join (
    select
        category_id,
        max(ticket_id) as max_ticket_id,
        count(*)       as total
    from ticket
    group by category_id
) as latest
    on t.ticket_id = latest.max_ticket_id
order by t.category_id;

-- 4
select
    c.category_id,
    count(distinct t.ticket_id) as open_tickets,
    count(m.message_id)         as messages
from ticket_category as c
left join ticket as t
    on  t.category_id = c.category_id
    and t.status = 'Open'
left join ticket_message as m
    on m.ticket_id = t.ticket_id
group by c.category_id
order by open_tickets desc, c.category_id;


-------------------------------
-------Doc Management----------
-------------------------------

use DocumentManagementDB;

-- 1
select
    d.document_id,
    count(distinct v.version_id) as version_count,
    count(distinct s.share_id)   as active_share_count,
    count(distinct l.lock_id)    as lock_count
from document as d
left join document_version as v
    on v.document_id = d.document_id
left join document_share as s
    on  s.document_id = d.document_id
    and s.is_active = 1
left join document_lock as l
    on l.document_id = d.document_id
group by d.document_id
order by d.document_id;

-- 2
select
    document_id
from document_version
group by document_id
having count(*) > 1
   and count(distinct uploaded_by) > 1
order by document_id;

-- 3
select
    v.document_id,
    v.version_number,
    v.uploaded_by,
    latest.total
from document_version as v
inner join (
    select
        document_id,
        max(version_number) as max_version_number,
        count(*)            as total
    from document_version
    group by document_id
) as latest
    on  v.document_id = latest.document_id
    and v.version_number = latest.max_version_number
order by v.document_id;

-- 4
select
    f.folder_id,
    count(distinct v.document_id) as versioned_docs,
    case
        when sum(v.file_size_bytes) is null then 0
        else sum(v.file_size_bytes) / 1024
    end as total_kb
from folder as f
left join document as d
    on d.folder_id = f.folder_id
left join document_version as v
    on  v.document_id = d.document_id
    and v.file_size_bytes > 0
group by f.folder_id
order by total_kb desc, f.folder_id;


-------------------------------
----------Help Desk------------
-------------------------------
use HelpDeskDB;

-- 1
select
    t.ticket_id,
    count(distinct ta.technician_id) as assignee_count,
    count(distinct c.comment_id)     as comment_count
from ticket as t
left join ticket_assignment as ta
    on ta.ticket_id = t.ticket_id
left join ticket_comment as c
    on c.ticket_id = t.ticket_id
group by t.ticket_id
order by t.ticket_id;

-- 2
select
    t.team_id
from ticket as t
left join ticket_sla as s
    on s.ticket_id = t.ticket_id
group by t.team_id
having sum(case when t.status = 'Open' then 1 else 0 end) >= 2
   and sum(case when s.breached = 1 then 1 else 0 end) >= 1
order by t.team_id;

-- 3
select
    t.team_id,
    t.ticket_id,
    t.priority,
    latest.total
from ticket as t
inner join (
    select
        team_id,
        max(ticket_id) as max_ticket_id,
        count(*)       as total
    from ticket
    group by team_id
) as latest
    on t.ticket_id = latest.max_ticket_id
order by t.team_id;

-- 4
select
    tm.team_id,
    count(distinct t.ticket_id) as open_tickets,
    count(c.comment_id)         as comments
from team as tm
left join ticket as t
    on  t.team_id = tm.team_id
    and t.status = 'Open'
left join ticket_comment as c
    on c.ticket_id = t.ticket_id
group by tm.team_id
order by open_tickets desc, tm.team_id;