use SupportTicketDB;
go

-- 1
select
    t.ticket_number,
    c.category_name
from ticket t
inner join ticket_category c
    on t.category_id = c.category_id;

-- 2
select
    t.ticket_number,
    u.email as agent_email,
    ta.responsibility
from ticket t
inner join ticket_assignment ta
    on t.ticket_id = ta.ticket_id
inner join [user] u
    on ta.agent_id = u.user_id;

-- 3
select
    c.category_name,
    t.ticket_number
from ticket_category c
left join ticket t
    on c.category_id = t.category_id;

-- 4
select
    c.category_name
from ticket_category c
left join ticket t
    on c.category_id = t.category_id
where t.ticket_id is null;

-- 5
select
    tg.tag_name,
    t.ticket_number
from ticket_tag tt
right join tag tg
    on tt.tag_id = tg.tag_id
left join ticket t
    on tt.ticket_id = t.ticket_id;

-- 6
select
    c.category_name,
    t.ticket_number
from ticket_category c
full outer join ticket t
    on c.category_id = t.category_id;

-- 7
select
    tg.tag_name,
    r.role_name
from tag tg
cross join role r;

-- 8
select
    child.category_name  as child_category_name,
    parent.category_name as parent_category_name
from ticket_category child
inner join ticket_category parent
    on child.parent_category_id = parent.category_id;

-- 9
select
    t.ticket_number,
    tg.tag_name
from ticket_tag tt
inner join ticket t
    on tt.ticket_id = t.ticket_id
inner join tag tg
    on tt.tag_id = tg.tag_id;

-- 10
select
    t.ticket_number,
    u.email as customer_email,
    cp.company_name,
    c.category_name
from ticket t
inner join [user] u
    on t.requester_id = u.user_id
inner join customer_profile cp
    on u.user_id = cp.user_id
inner join ticket_category c
    on t.category_id = c.category_id;

-- 11
select
    m.message_id,
    t.ticket_number,
    u.email as author_email,
    a.file_name as attachment_file_name
from ticket_message m
inner join ticket t
    on m.ticket_id = t.ticket_id
inner join [user] u
    on m.author_id = u.user_id
left join ticket_attachment a
    on m.message_id = a.message_id;

-- 12
select
    t.ticket_number,
    m.message_body as public_message
from ticket t
left join ticket_message m
    on  t.ticket_id = m.ticket_id
    and m.is_internal = 0;