use HelpDeskDB;

-- 1
select count(*) as 'Ticket_Count'
from ticket;

-- 2
select count(*)
from ticket
where status = 'Open';

-- 3
select count(user_id)
from ticket
group by user_id;

-- 4
select count(*), team_id
from ticket
group by team_id
order by count(*) desc;

-- 5
select min(target_response_min), max(target_response_min)
from ticket_sla;

-- 6
select ticket_id 
from ticket_assignment
group by ticket_id
having count(ticket_id) > 1;

-- 7
select count(*), team_id
from ticket
where priority in('High','Critical')
group by team_id;

-- 8
select team_id
from ticket
group by team_id
having count(team_id) > 1;

-- 9
select team_id, count(*) as ticket_count
from ticket
group by team_id
order by ticket_count desc, team_id;

-- 10
select
    tm.team_id,
    tm.team_name,
    count(t.ticket_id) as open_ticket_count
from team as tm
left join ticket as t
    on tm.team_id = t.team_id
where t.status = 'Open'
group by tm.team_id, tm.team_name;

----
----

select
    tm.team_id,
    tm.team_name,
    count(t.ticket_id) as open_ticket_count
from team as tm
left join ticket as t
    on  tm.team_id = t.team_id
    and t.status = 'Open'
group by tm.team_id, tm.team_name;

-- 11
select top 2 team_id
from ticket
group by team_id
order by team_id;

-- 12
-- why? because the alias apeares after the grouping, and having run its conditions after grouping.
-- where on the other hand runs condition before grouping, thats why using where gives error
SELECT team_id, COUNT(*) AS ticket_count 
FROM TICKET  
GROUP BY team_id
Having count(*) > 1;

