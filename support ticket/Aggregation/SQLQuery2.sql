use SupportTicketDB;

-- 1
select count(*) as ticket_count
from ticket;

-- 2
select count(*) as ticket_with_open_status
from ticket
where status = 'Open';

-- 3
select count(distinct requester_id)
from ticket;

-- 4
select count(*), category_id
from ticket
group by category_id
order by count(*), category_id;

-- 5
select min(tag_id) as Min_Tag, max(tag_id) as Max_Tag
from ticket_tag;

-- 6
select ticket_id
from ticket_tag
group by ticket_id
having count(ticket_id) > 1;

-- 7
select category_id, count(*)
from ticket
where status = 'Open'
group by category_id;

-- 8
select category_id
from ticket
group by category_id
having count(category_id) > 1;

-- 9
select category_id, count(*) as ticket_count
from ticket
group by category_id
order by ticket_count desc, category_id;

-- 10
select
    c.category_id,
    c.category_name,
    count(t.ticket_id) as open_ticket_count
from ticket_category as c
left join ticket as t
    on c.category_id = t.category_id
where t.status = 'Open'
group by c.category_id, c.category_name
order by c.category_id;

----
----
select
    c.category_id,
    c.category_name,
    count(t.ticket_id) as open_ticket_count
from ticket_category as c
left join ticket as t
    on  c.category_id = t.category_id
    and t.status = 'Open'
group by c.category_id, c.category_name
order by c.category_id;

-- 11
select top 2 category_id
from ticket
group by category_id
order by category_id;

-- 12
-- we use having because we want to filter after grouping
SELECT c.category_id, COUNT(*) AS ticket_count 
FROM TICKET_CATEGORY c JOIN TICKET t 
ON t.category_id = c.category_id 
GROUP BY c.category_id
HAVING count(*) > 1;