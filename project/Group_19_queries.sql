use Group_19_FIFA;
go

--1
--Show a list of players who played in a given position, for instance as a defender or mild fielder.
select p.player_id,p.first_name,p.last_name,po.position_id,po.position_name,pp.tornament_id
from  fifa.Player_Position pp
join fifa.Players p
	on pp.player_id = p.player_id
join fifa.Positions po
	on po.position_id=pp.positon_id
where po.position_name='defender';
go

select* from messy_cvs..tournament_stages
select * from fifa.Groups;

--2
---Show a list of matches in the knockout stage, including the name of the teams, date, and time. Sort the result by the date and time of the match (the earliest first)
--and
--Show a list of all the matches in a given group (e.g. group A).

select *
from fifa.Matches m
join fifa.Team_Groups t
	on t.team_id =m.home_team_id
	or t.team_id=m.away_team_id
join fifa.Groups g
	on g.group_id=t.group_id
where g.stage_name=1 and g.group_name='Group A';


--3
--Show an ordered list of players who are the top scorers of the whole competition, together with the total of goals. Players that haven’t scored will not be listed.
select p.player_id,
	p.first_name,
	p.last_name,
	COUNT(e.player_id_1) as  total_goals
from fifa.Event e
join fifa.Players p
	on p.player_id = e.player_id_1
where e.event_type='Goal'
group by p.player_id,p.first_name,p.last_name
having COUNT(e.player_id_1) > 0
order by total_goals desc;


--4
--Show the list of referees and their nationalities.
select *
from fifa.Referee r
join fifa.Countries c
	on c.country_id = r.country_id;

--5
--Show the matches that are a draw in the whole competition, given a team.
select *
from fifa.Matches m
where m.match_result = 'draw';


--6
--Show the matches that are a win in the group competition, given a team.
select *
from fifa.Matches m
where m.match_result like '%win';



-- Advanced query	+		+		+		+
--1
-- Find All Goals Scored by a Specific Player in a Tournament
select e.match_id,e.player_id_1,m.tournament_id,event_type
from fifa.Event e
join (
    select match_id, tournament_id, home_team_id, away_team_id
    from fifa.Matches
    where tournament_id = 'WC-2014'
	) m
	on m.away_team_id = e.team_id OR m.home_team_id = e.team_id
where m.tournament_id = 'WC-2014'	--in this tournamnet
	and e.player_id_1 = 'P-37239'   --looks for this player
	and e.event_type='Goal';


--2
-- Find the Total Goals Scored by Each Team in a Tournament
select t.team_id,
       t.team_name,
       COUNT(goal_events.event_id) as total_goals
from fifa.Team t
join (
    select pt.team_id, e.event_id
    from fifa.Event e
    join (
        select tp.team_id, tp.player_id
        from fifa.Team_Players tp
    ) pt
    on e.player_id_1 = pt.player_id
    where e.event_type = 'Goal'
) goal_events
on t.team_id = goal_events.team_id
group by t.team_id, t.team_name
order by total_goals desc;

--3:
-- Find the Referee with the Most Matches in a Tournament
select top 1 r.referee_id,
              r.first_name,
              r.last_name,
              referee_match_counts.total_matches
from fifa.Referee r
join (
    select m.referee_id, COUNT(m.match_id) as total_matches
    from fifa.Matches m
    group by m.referee_id
) referee_match_counts
on r.referee_id = referee_match_counts.referee_id
order by referee_match_counts.total_matches desc;

select* from fifa.Groups;
select* from fifa.Team_Groups;

--4
-- Find the Top Scoring Players in a Tournament
select p.first_name,
	p.last_name ,
	t.team_id,
    t.team_name, 
    COUNT(E.event_id) AS total_goals,
	 match_tournament.tournament_id 
from fifa.Event e
join  fifa.Players p
	on p.player_id= e.player_id_1
join fifa.Team t
	on t.team_id=e.team_id
join fifa.Matches m
	on m.match_id = e.match_id
JOIN (
    SELECT m.match_id, tor.tournament_id
    FROM fifa.Matches m
    JOIN fifa.Tournament tor
        ON m.tournament_id = tor.tournament_id
    WHERE tor.tournament_id = 'WC-2014'
) match_tournament
    ON e.match_id = match_tournament.match_id
where 
	e.event_type='Goal'
	and  match_tournament.tournament_id='WC-2014'
group by 
	p.first_name,
	p.last_name ,
	t.team_id,
    t.team_name,
	 match_tournament.tournament_id
order by 	 match_tournament.tournament_id,
total_goals desc;




SELECT player_goals.first_name,
       player_goals.last_name,
       player_goals.team_id,
       player_goals.team_name,
       player_goals.total_goals,
       player_goals.tournament_id
FROM (
    SELECT p.first_name,
           p.last_name,
           t.team_id,
           t.team_name,
           COUNT(e.event_id) AS total_goals,
           match_tournament.tournament_id
    FROM fifa.Event e
    JOIN fifa.Players p
        ON p.player_id = e.player_id_1
    JOIN fifa.Team t
        ON t.team_id = e.team_id
    JOIN (
        SELECT m.match_id, tor.tournament_id
        FROM fifa.Matches m
        JOIN fifa.Tournament tor
            ON m.tournament_id = tor.tournament_id
        WHERE tor.tournament_id = 'WC-2014'
    ) match_tournament
        ON e.match_id = match_tournament.match_id
    WHERE e.event_type = 'Goal'
    GROUP BY p.first_name,
             p.last_name,
             t.team_id,
             t.team_name,
             match_tournament.tournament_id
) player_goals
ORDER BY player_goals.total_goals DESC;