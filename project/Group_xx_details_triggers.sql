if DB_ID('Group_19_FIFA')is not null
begin
	USE master;	

	
	ALTER DATABASE Group_19_FIFA
	SET SINGLE_USER
	WITH ROLLBACK IMMEDIATE;

	
	drop database Group_19_FIFA;

end;
go

create database Group_19_FIFA
go

use Group_19_FIFA;
go

create schema fifa;
go



--create host_country/country	+ + + + + + +
drop table if exists fifa.Countries;
go
create table fifa.Countries(
	country_id INT IDENTITY(1,1) PRIMARY KEY,
	country_name NVARCHAR(50) NOT NULL UNIQUE
);
go

insert into fifa.Countries(country_name)
select distinct team_name
from messy_cvs.dbo.teams
where team_name is not null;
go


insert into fifa.Countries(country_name)
select distinct country_name
from messy_cvs.dbo.managers
where country_name not in (
	select country_name  
	from Group_19_FIFA.fifa.Countries
);
go

insert into fifa.Countries(country_name)
select distinct r.country_name
from messy_cvs.dbo.referees r
where country_name not in (
	select country_name
	from Group_19_FIFA.fifa.Countries 
);
go

insert into fifa.Countries(country_name)
select distinct country_name
from messy_cvs.dbo.stadiums
where country_name not in (
	select country_name  
	from Group_19_FIFA.fifa.Countries
);
go

insert into fifa.Countries(country_name)
select distinct host_country
from messy_cvs.dbo.tournaments
where host_country not in (
	select country_name  
	from Group_19_FIFA.fifa.Countries
);
go

--select * from Countries;
go





--creates tornaments	+ + + + + + +
drop table if exists Tournament;
go
CREATE TABLE fifa.Tournament (
    tournament_id nvarchar(50) not null primary key,
    tournament_name nvarchar(50) not null,
	year_ int not null,
    host_country int not null,
    start_date date not null,
    end_date date not null,
    winner_team nvarchar(50) null,
	foreign key (host_country) references Group_19_FIFA.fifa.Countries(country_id) on delete no action
);
go

insert into fifa.Tournament(tournament_id, tournament_name, year_, host_country, start_date, end_date)
select t.tournament_id,
		t.tournament_name,
		t.year,
		c.country_id,
		t.start_date,
		t.end_date
from messy_cvs..tournaments t
join Group_19_FIFA.fifa.Countries c
	on t.host_country = c.country_name;
go

--select * from Tournament






-- create manager	+ + + + + + +
drop table if exists Manager;
go
create table fifa.Manager(
	manager_id nvarchar(50) not null primary key,
	first_name nvarchar(50) not null,
	last_name nvarchar(50) not null,
	country int not null,
	date_assigned DATE null,
	foreign key (country) references group_19_FIFA.fifa.Countries(country_id) ON DELETE NO ACTION

);
go

insert into fifa.Manager(manager_id,first_name,last_name,country)
select m.manager_id ,
	   m.given_name,
	   m.family_name,
	   c.country_id
from messy_CVS..managers m
join Group_19_FIFA.fifa.Countries c
	on m.country_name = c.country_name;
go

--select *from Manager;




-- create Team	+ + + + + + +
drop table if exists Team;
go
create table fifa.Team(
	team_id nvarchar(50) not null primary key,
	team_name nvarchar(50) not null,
	confederation nvarchar(50) not null,
	country_id int not null,
	foreign key(country_id) references group_19_FIFA.fifa.Countries(country_id) ON DELETE NO ACTION
);
go

insert into Group_19_FIFA.fifa.Team(team_id,team_name,confederation, country_id)
select t.team_id,
		t.team_name,
		t.confederation_id,
		c.country_id 
from messy_cvs..teams t
join Group_19_FIFA.fifa.countries c
	on t.team_name= c.country_name;

go
--select *from Team;





--create postions	+ + + + + + +
drop table if exists Positions;
go
create table fifa.Positions(
	position_id nvarchar(50) not null primary key,
	position_name nvarchar(50) not null
);
go

insert into Group_19_FIFA.fifa.Positions(position_id,position_name)
select distinct p.position_code,
				p.position_name
from messy_cvs..player_appearances p;
go

--select *from Positions;
go




--create players	+ + + + + + +
drop table if exists Players;
go
create table Group_19_FIFA.fifa.Players (
	player_id nvarchar(50) not null primary key,
	first_name nvarchar(50) not null,
	last_name nvarchar(50) not null,
	birth_date nvarchar(50) not null,
	--team_id nvarchar(50) not null
	--foreign key(team_id) references group_19_FIFA..Team(team_id) on delete no action
);
go

insert into group_19_FIFA.fifa.Players(player_id, first_name, last_name, birth_date)
select distinct p.player_id,
				p.given_name,
				p.family_name,
				p.birth_date			
from messy_cvs..players p;
go

--select * from fifa.Players; 




--create player postions	+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Player_Positions;
go
create table Group_19_FIFA.fifa.Player_Position(
	player_id nvarchar(50) not null,
	positon_id nvarchar(50) not null,
	tornament_id nvarchar(50) not null,
	primary key (player_id,positon_id,tornament_id),
	foreign key (player_id) references fifa.Players(player_id),
	foreign key (positon_id) references fifa.Positions(position_id),
	foreign key (tornament_id) references fifa.Tournament(tournament_id)
);
go

---insert into Group_19_FIFA.fifa.Player_Position
insert into Group_19_FIFA.fifa.Player_Position (player_id, positon_id, tornament_id)
select distinct 
	p.player_id, 
    a.position_code, 
    a.tournament_id
from messy_cvs..player_appearances a
join fifa.Players p 
	on a.player_id = p.player_id
join fifa.Tournament t 
	on a.tournament_id = t.tournament_id
join fifa.Positions pos
	on a.position_code = pos.position_id;





--create team manager	+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Team_Manager;
go
create table Group_19_FIFA.fifa.Team_Manager(
	team_id nvarchar(50) not null,
	tournament_id nvarchar(50) not null,
	manager_id nvarchar(50) not null,
	primary key(team_id, tournament_id, manager_id),
	foreign key (team_id) references fifa.Team(team_id),
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (manager_id) references fifa.Manager(manager_id)
);
go
insert into Group_19_FIFA.fifa.Team_Manager(team_id,tournament_id,manager_id)
select distinct 
		a.team_id,
		a.tournament_id,
		a.manager_id
from messy_cvs..manager_appearances a
join fifa.Team t
	on t.team_id=a.team_id
join fifa.Tournament tour
	on tour.tournament_id=a.tournament_id
join fifa.Manager m
	on m.manager_id= a.manager_id
where 
	a.team_id is not null and
	a.tournament_id is not null and 
	a.manager_id is not null;
go
--select *from fifa.Team_Manager;






--create Team_Players	+ + + + + + +
drop table if exists Team_Players;
go
create table Group_19_FIFA.fifa.Team_Players(
	team_id nvarchar(50) not null,
	tournament_id nvarchar(50) not null,
	player_id nvarchar(50) not null,
	shirt int not null,
	primary key(team_id, tournament_id, player_id, shirt),
	foreign key (team_id) references fifa.Team(team_id),
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (player_id) references fifa.Players(player_id)
);
go
insert into Group_19_FIFA.fifa.Team_Players(team_id,tournament_id,player_id,shirt)
select distinct a.team_id,
		a.tournament_id,
		a.player_id,
		a.shirt_number
from messy_cvs..player_appearances a
join fifa.Team t
	on t.team_id=a.team_id
join fifa.Tournament tour
	on tour.tournament_id=a.tournament_id
join fifa.Players p
	on p.player_id= a.player_id
where 
	a.team_id is not null and
	a.tournament_id is not null and 
	a.player_id is not null;
go






--create stadium	+ + + + + + +
drop table if exists fifa.Stadium;
go
create table Group_19_FIFA.fifa.Stadium(
	stadium_id nvarchar(50) not null primary key,
	stadium_name nvarchar(50) not null,
	city_name nvarchar(50) not null,
	country_id int not null,
	capacity int not null,
	foreign key (country_id) References fifa.Countries(country_id) ON DELETE NO ACTION
);
go

insert into Group_19_FIFA.fifa.Stadium(stadium_id,stadium_name,city_name,country_id,capacity)
select distinct  s.stadium_id,
		s.stadium_name,
		s.city_name,
		c.country_id,
		s.stadium_capacity
from messy_cvs..stadiums s
join Group_19_FIFA.fifa.Countries c
	on s.country_name= c.country_name;

go

--select * from fifa.Statium;












--create group	+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Groups
go
create table Group_19_FIFA.fifa.Groups(
	group_id int not null primary key,
	group_name nvarchar(50) not null,
	tournament_id nvarchar(50) not null,
	stage_name int not null
);
go

insert into Group_19_FIFA.fifa.Groups(group_id, group_name, tournament_id, stage_name)
select cast(g.key_id as int ),
		g.group_name,
		g.tournament_id,
		cast (g.stage_number as int)
from messy_cvs..groups g
go
---select * from fifa.Groups;
--select*from messy_cvs..tournament_stages;





--create Team_Groups	+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Team_Groups
go
create table Group_19_FIFA.fifa.Team_Groups(
	group_id int not null,
	team_id nvarchar(50) not null,
	primary key(group_id,team_id),
	foreign key (group_id) references fifa.groups(group_id),
	foreign key (team_id) references fifa.Team(team_id)
);
go
select *from messy_cvs..team_appearances;
insert into Group_19_FIFA.fifa.Team_Groups(group_id,team_id)
select distinct g.group_id,
		t.team_id
from messy_cvs..team_appearances a
join fifa.Groups g
	on g.group_name=a.group_name
join fifa.Team t
	on t.team_id=a.team_id
where a.group_name  != 'not applicable'
	and a.tournament_id=g.tournament_id
	and t.team_id is not null;
select *from fifa.Team_Groups;	
go





---create Referee		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Referee;
go
create table Group_19_FIFA.fifa.Referee(
	referee_id nvarchar(50) not null primary key,
	first_name nvarchar(50) not null,
	last_name nvarchar(50) not null,
	country_id int not null,
	confederation nvarchar(50) not null
	foreign key (country_id) references fifa.Countries(country_id)
);
go
insert into Group_19_FIFA.fifa.Referee(referee_id, first_name, last_name, country_id,confederation)
select distinct r.referee_id,
		r.given_name,
		r.family_name,
		c.country_id,
		r.confederation_id
from messy_cvs..referees r
join fifa.Countries c
	on c.country_name=r.country_name;
go






--create matchs		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Matches;
go
create table Group_19_FIFA.fifa.Matches(
	match_id nvarchar(50) not null primary key,
	tournament_id nvarchar(50) not null,
	referee_id nvarchar(50) not null,
	stadium_id nvarchar(50) not null,
	home_team_id nvarchar(50) not null,
	home_team_score int not null,
	away_team_id nvarchar(50) not null,
	away_team_score int not null,
	match_result nvarchar(50) not null,
	match_time time(7) not null,
	match_date date not null,
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (referee_id) references fifa.Referee(referee_id),
	foreign key (stadium_id) references fifa.Stadium(stadium_id),
	foreign key (home_team_id) references fifa.Team(team_id),
	foreign key (away_team_id) references fifa.Team(team_id)
	
);
go

insert into Group_19_FIFA.fifa.Matches(match_id, tournament_id, referee_id, stadium_id, home_team_id,home_team_score,away_team_id,away_team_score,match_result,match_time,match_date)
select distinct m.match_id,
		m.tournament_id,
		r.referee_id,
		m.stadium_id,
		m.home_team_id,
		m.home_team_score,
		m.away_team_id,
		m.away_team_score,
		m.result,
		m.match_time,
		m.match_date
from messy_cvs..matches m
join fifa.Tournament t
	on t.tournament_id= m.tournament_id
join messy_cvs..referee_appearances r
	on r.match_id=m.match_id
join fifa.Stadium s
	on s.stadium_id = m.stadium_id
join fifa.Team home
	on home.team_id= m.home_team_id
join fifa.Team away
	on away.team_id= m.away_team_id;
go 

--select * from fifa.Matches;
go







--create Events		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Event;
CREATE TABLE Group_19_FIFA.fifa.Event (
    event_id int identity(1,1) primary key,
    match_id nvarchar(50) not null,               
    player_id_1 nvarchar(50) not null,                  
    team_id nvarchar(50) not null,       
    event_type nvarchar(50) not null,  
    event_time int null,   
    match_period nvarchar(50) null, 
    FOREIGN KEY (match_id) REFERENCES [Group_19_FIFA].[fifa].[Matches](match_id) ON DELETE NO ACTION,
    FOREIGN KEY (player_id_1) REFERENCES [Group_19_FIFA].[fifa].[Players](player_id) ON DELETE NO ACTION,
    FOREIGN KEY (team_id) REFERENCES [Group_19_FIFA].[fifa].[Team](team_id) ON DELETE NO ACTION
);
go


---insert in goals into event
alter table Group_19_FIFA.fifa.Event
add rand_id nvarchar(50);
go
insert into Group_19_FIFA.fifa.Event(match_id, player_id_1,  team_id, event_type, event_time, match_period,rand_id)
select distinct g.match_id,
		g.player_id as player_id_1,            
		t.team_id,       
		'Goal' as event_type,  
		g.minute_regulation as event_time,   
		g.match_period,
		g.goal_id
from messy_cvs..goals g
join fifa.Matches m
	on m.match_id= g.match_id
join fifa.Team t
	on t.team_id = g.team_id;
go







-- Create the Goal table 		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Goals;
CREATE TABLE Group_19_FIFA.fifa.Goals (
    goal_id nvarchar(50) primary key,
    event_id int not null,    
    own_goal int null,
	penalty int null
    FOREIGN KEY (event_id) REFERENCES Group_19_FIFA.fifa.Event(event_id) 
);
go
insert into Group_19_FIFA.fifa.Goals(goal_id, event_id, own_goal, penalty)
select distinct g.goal_id,
				e.event_id,	
				g.own_goal,
				g.penalty	
from messy_cvs..goals g
join fifa.Event e
	on e.rand_id=g.goal_id;
go

update fifa.Event
set rand_id=null;
go

---insert penalties into event
insert into Group_19_FIFA.fifa.Event(match_id, player_id_1, team_id, event_type,rand_id)
select  m.match_id,
				k.player_id,
				k.team_id,
				'Penalty' as event_type,
				k.penalty_kick_id
from messy_cvs..penalty_kicks k
join fifa.Matches m 
	on m.match_id=k.match_id
join fifa.Team t 
	on t.team_id=k.team_id;
go





---create Penalty		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Penalty; 
go
create table Group_19_FIFA.fifa.Penalty(
	penalty_id nvarchar(50) primary key,
    event_id int not null,    
	concerted int null,
    FOREIGN KEY (event_id) REFERENCES Group_19_FIFA.fifa.Event(event_id) 
);
go
insert into Group_19_FIFA.fifa.Penalty(penalty_id,event_id, concerted)
select k.penalty_kick_id,
		e.event_id,
		k.converted
from messy_cvs..penalty_kicks k
join fifa.Event e
	on e.rand_id=k.penalty_kick_id;
go

update fifa.Event
set rand_id=null;
go




--insert substitutions into event
insert into Group_19_FIFA.fifa.Event(match_id, player_id_1, team_id, event_type, event_time, match_period,rand_id)
select m.match_id,
		p.player_id,
		t.team_id,
		'Substitution' as event_type,
		s.minute_regulation as event_time,
		s.match_period,
		s.substitution_id
from messy_cvs..substitutions s
join fifa.Matches m 
	on m.match_id=s.match_id
join fifa.Players p
	on p.player_id=s.player_id
join fifa.Team t 
	on t.team_id=s.team_id ;
go




---create Substitution		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Substitution;
go
create table Group_19_FIFA.fifa.Substitution(
	substitution_id nvarchar(50) primary key,
    event_id int not null,    
    going_off int null,
	coming_on int null
    FOREIGN KEY (event_id) REFERENCES Group_19_FIFA.fifa.Event(event_id)
);
go 
insert into Group_19_FIFA.fifa.Substitution(substitution_id,event_id,going_off,coming_on)
select s.substitution_id,
		e.event_id,
		s.going_off,
		s.coming_on
from messy_cvs..substitutions s
join fifa.Event e
	on e.rand_id=s.substitution_id;
go

update fifa.Event
set rand_id=null;
go




--insert bookings into event
insert into Group_19_FIFA.fifa.Event(match_id, player_id_1, team_id, event_type, event_time, match_period,rand_id)
select m.match_id,
		p.player_id,
		t.team_id,
		case
			when b.yellow_card > 0 then 'Yellow card' 
			when b.second_yellow_card>0 then 'Yellow card'
			when b.red_card > 0 then 'Red card'
			when b.sending_off > 0 then 'Red card'
		end as event_type ,
		b.minute_regulation as event_time,
		b.match_period,
		b.booking_id
from messy_cvs..bookings b
join fifa.Matches m 
	on m.match_id=b.match_id
join fifa.Players p
	on p.player_id=b.player_id
join fifa.Team t 
	on t.team_id=b.team_id ;
go





---create Bookings		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Bookings;
go
create table Group_19_FIFA.fifa.Bookings(
	bookings_id nvarchar(50) primary key,
    event_id int not null,    
    card_count int default 0,
    FOREIGN KEY (event_id) REFERENCES Group_19_FIFA.fifa.Event(event_id)
);
go 
insert into Group_19_FIFA.fifa.Bookings(bookings_id,event_id,card_count)
select b.booking_id,
		e.event_id,
		case 
			when b.yellow_card=1 then 1
			when b.red_card=1 then 1
			when b.second_yellow_card=1 then 2
			when b.sending_off = 1 then 2
		end as card_count
from messy_cvs..bookings b
join fifa.Event e
	on e.rand_id=b.booking_id;
go


alter table fifa.Event
drop column rand_id;
go








--creates team stats		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.team_statistics;
go
create table Group_19_FIFA.fifa.team_statistics(
	tournament_id nvarchar(50) not null,
	team_id nvarchar(50) not null,
	wins int default 0,
	losses int default 0,
	draws int default 0,
	goals_socred int default 0,
	points int default 0,
	primary key (tournament_id,team_id),
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (team_id) references fifa.Team(team_id),

);
/*
go
insert into Group_19_FIFA.fifa.team_statistics(tournament_id,team_id,group_id,wins,losses,draws,goals_socred)
select distinct tour.tournament_id,
	t.team_id,
	g.group_id,
	a.win,
	a.lose,
	a.draw,
	a.goals_for
	
from messy_cvs..team_appearances a
join fifa.Tournament tour 
	on tour.tournament_id=a.tournament_id
join fifa.Team t
	on t.team_id= a.team_id
join fifa.Groups g
	on g.group_name =a.group_name;
go

*/




--creates player stats		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.player_statistics;
go
create table Group_19_FIFA.fifa.player_statistics(
	tournament_id nvarchar(50) not null,
	player_id nvarchar(50) not null,
	goals int default 0,
	red_card int default 0,
	yellow_cards int default 0,
	primary key (tournament_id,player_id),
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (player_id) references fifa.Players(player_id)
);
go


--create Group standings		+ + + + + + +
drop table if exists Group_19_FIFA.fifa.Group_Standings;
go
create table Group_19_FIFA.fifa.Group_Standings (
	key_id int not null primary key,
	tournament_id nvarchar(50) not null,
	team_id nvarchar(50) null,
	group_id int not null,
	stage_number int default 0,
	matches_played int default 0,
	wins int  default 0,
	losses int default 0,
	draws int default 0,
	goals_socred int default 0,
	points int default 0,
	to_next_stage nvarchar(50) default 'no',
	--primary key (tournament_id,team_id,group_id),
	foreign key (tournament_id) references fifa.Tournament(tournament_id),
	foreign key (team_id) references fifa.Team(team_id),
	foreign key (group_id) references fifa.Groups(group_id)
);
go

insert into Group_19_FIFA.fifa.Group_Standings(key_id,tournament_id,team_id,group_id)
select distinct s.key_id,
				tour.tournament_id,
				t.team_id,
				g.group_id
from messy_cvs..group_standings s
join fifa.Tournament tour
	on tour.tournament_id =s.tournament_id
join fifa.Team t
	on t.team_id=s.team_id
join fifa.Groups g
	on g.group_name=s.group_name
	and g.tournament_id=s.tournament_id;
go


--Create Awards
drop table if exists Group_19_FIFA.fifa.Awards;
go
create table Group_19_FIFA.fifa.Awards(
	award_id nvarchar(50) not null primary key,
	award_name nvarchar(50) not null,
	award_description nvarchar(50) not null,
	year_introduced int not null
);

insert into Group_19_FIFA.fifa.Awards(award_id,award_name,award_description,year_introduced)
select a.award_id,
		a.award_name,
		a.award_description,
		a.year_introduced
from messy_cvs..awards a







use Group_19_FIFA;
go


drop table if exists Group_19_FIFA.fifa.yellow_card_log;
go
CREATE TABLE Group_19_FIFA.fifa.yellow_card_log(
	id INT IDENTITY(1,1) PRIMARY KEY,
    event_time DATETIME DEFAULT GETDATE(),
    player_id nvarchar(50),                              
    match_id nvarchar(50),               
    tournament_id nvarchar(50),         
    yellow_card_count INT
);
go

drop trigger if exists fifa.trg_YellowCard;
go
CREATE TRIGGER trg_YellowCard
ON Group_19_FIFA.fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
	declare @MatchID nvarchar(50);
	declare @PlayerID nvarchar(50);
	declare @TournamentID nvarchar(50);
	declare @EventType nvarchar(50);
	declare @YellowCard int;
	
	select @MatchID=ins.match_id,
		@PlayerID= ins.player_id_1,
		@EventType=ins.event_type
	from inserted ins;

	if @EventType='Yellow card'
	begin
		select @TournamentID =m.tournament_id
		from fifa.Matches m
		where m.match_id =@MatchID;

		if exists(select 1 from fifa.player_statistics where player_id =@PlayerID and tournament_id =@TournamentID)	
		begin	
			Update fifa.player_statistics
			set yellow_cards= yellow_cards +1
			where player_id = @PlayerID and tournament_id = @TournamentID;

			select @YellowCard= yellow_cards
			from fifa.player_statistics
			where player_id=@PlayerID and tournament_id=@TournamentID;
		end
		else
			begin
				insert fifa.player_statistics (player_id, tournament_id, yellow_cards)
				values (@PlayerID, @TournamentID, 1);
			end
			

			insert into fifa.yellow_card_log(
				player_id, match_id, tournament_id, yellow_card_count
			)

			values(@PlayerID,@MatchID,@TournamentID,@YellowCard);
		end
end;
go


drop table if exists Group_19_FIFA.fifa.red_card_log;
go
CREATE TABLE Group_19_FIFA.fifa.red_card_log(
	id INT IDENTITY(1,1) PRIMARY KEY,
    event_time DATETIME DEFAULT GETDATE(),
    player_id nvarchar(50),                              
    match_id nvarchar(50),               
    tournament_id nvarchar(50),         
    Red_card_count INT
);
go




drop table if exists Group_19_FIFA.fifa.Match_Results;
go
CREATE TABLE Group_19_FIFA.fifa.Match_Results (
    match_id NVARCHAR(50) PRIMARY KEY,
    tournament_id NVARCHAR(50),
    group_id int,
    home_team_id NVARCHAR(50),
    away_team_id NVARCHAR(50),
    home_team_goals INT,
    away_team_goals INT,
    match_date DATE,
	foreign key (match_id) references fifa.Matches(match_id),
    FOREIGN KEY (tournament_id) REFERENCES fifa.Tournament(tournament_id),
    FOREIGN KEY (group_id) REFERENCES fifa.Groups(group_id),
    FOREIGN KEY (home_team_id) REFERENCES fifa.Team(team_id),
    FOREIGN KEY (away_team_id) REFERENCES fifa.Team(team_id)
);
go


drop trigger if exists fifa.trg_RedCard;
go
CREATE TRIGGER trg_RedCard
ON fifa.Event 
AFTER INSERT, UPDATE
AS
BEGIN
	declare @MatchID nvarchar(50);
	declare @PlayerID nvarchar(50);
	declare @TournamentID nvarchar(50);
	declare @EventType nvarchar(50);
	declare @RedCardCount int;
	
	select @MatchID=ins.match_id,
		@PlayerID= ins.player_id_1,
		@EventType=ins.event_type
	from inserted ins;

	if @EventType='Red card'
	begin
		select @TournamentID =m.tournament_id
		from fifa.Matches m
		where m.match_id =@MatchID;

		if exists(select 1 from fifa.player_statistics where player_id =@PlayerID and tournament_id =@TournamentID)	
		begin	
			Update fifa.player_statistics
			set red_card= red_card +1
			where player_id = @PlayerID and tournament_id = @TournamentID;

			select @RedCardCount=red_card
			from fifa.player_statistics
			where player_id=@PlayerID and tournament_id=@TournamentID;
		end
		else
			begin
				insert fifa.player_statistics (player_id, tournament_id, red_card)
				values (@PlayerID, @TournamentID, 1);
			end
		
			

			insert into fifa.red_card_log(
				player_id, match_id, tournament_id, red_card_count
			)
		
			values(@PlayerID,@MatchID,@TournamentID,@RedCardCount);
		end
end;



DROP TABLE IF EXISTS [Group_19_FIFA].[fifa].[Goal_Scored_Log];
CREATE TABLE fifa.[Goal_Scored_Log] (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    tournament_id nvarchar(50) NOT NULL,
    player_id nvarchar(50) NOT NULL,
    team_id nvarchar(50) NOT NULL,
    match_id nvarchar(50) NOT NULL,
    goal_time DATETIME DEFAULT GETDATE()
)
go

drop trigger if exists fifa.trg_Goal_Scored;
go
CREATE TRIGGER fifa.trg_Goal_Scored
on fifa.Event
after insert, update
as
begin 
	DECLARE @PlayerID VARCHAR(50);
    DECLARE @MatchID VARCHAR(50);
    DECLARE @TournamentID VARCHAR(50);
    DECLARE @EventType VARCHAR(50);
	DECLARE @TeamID VARCHAR(50);
	DECLARE @Group_ID VARCHAR(50);

	SELECT @PlayerID = ins.player_id_1,
           @MatchID = ins.match_id,
           @EventType = ins.event_type
    FROM inserted ins;
	--needs another join group and team


	if @EventType='Goal'
	begin
		select @TournamentID=m.tournament_id
		from fifa.Matches m
		where m.match_id=@MatchID;

		select @TeamID =tp.team_id
		from fifa.Team_Players tp
		where tp.player_id =@PlayerID and tp.tournament_id =@TournamentID;

		--update player stuff
		if exists (select 1 from fifa.player_statistics where player_id=@PlayerID and tournament_id =@TournamentID)
			begin
				update fifa.player_statistics
				set goals =goals +1
				where player_id =@PlayerID and tournament_id = @TournamentID;
			end
		else 
			BEGIN
				INSERT INTO fifa.player_statistics (player_id, tournament_id, goals)
				VALUES (@PlayerID, @TournamentID, 1);
			END
		--update team stuff
		if Exists (select 1 from fifa.team_statistics where team_id=@TeamID and tournament_id =@TournamentID)
			begin
				update fifa.team_statistics 
				set goals_socred =goals_socred +1
				where team_id =@PlayerID and tournament_id = @TournamentID;
			end
		else 
			BEGIN
				INSERT INTO fifa.team_statistics (tournament_id, team_id, goals_socred)
				VALUES (@TournamentID, @TeamID, 1);
			END
		INSERT INTO fifa.Goal_Scored_Log(tournament_id, player_id, team_id, match_id)
        VALUES (@TournamentID, @PlayerID, @TeamID, @MatchID);
	eND
END;


/*
drop table if exists Group_19_FIFA.fifa.Tournament_Winner_Log;
create table Group_19_FIFA.fifa.Tournament_Winner_Log(
	log_id int identity(1,1) primary key,
    event_time DATETIME DEFAULT GETDATE(),
    tournament_id nvarchar(50),
    player_id nvarchar(50),
    award_description nvarchar(50),
	team_id nvarchar(50)
);



drop trigger if exists fifa.update_tournament_winner;
go
create trigger fifa.update_tournament_winner
on fifa.Matches
after insert, update 
as 
begin
	DECLARE @tournament_id nvarchar(50);
    DECLARE @RoundGroupID nvarchar(50);
	DECLARE @RoundName nvarchar(50);
    DECLARE @team1_id nvarchar(50);
    DECLARE @team2_id nvarchar(50);
	DECLARE @matchResult nvarchar(50);
	DECLARE @TeamName1 nvarchar(50);
	DECLARE @TeamName2 nvarchar(50);

	select  @team1_id = ins.home_team_id,
			@team2_id = ins.away_team_id,
			@matchResult=ins.match_result,
		   @tournament_id = ins.tournament_id, 
		   @RoundGroupID = ins.
	from inserted ins

	select @team1_id

	from 

	select * from  fifa.Matches
	*/



	INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES 

('M-2014-02', 'P-05805', 'T-11', 'Yellow card');


INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES 
('M-2014-02', 'P-05805', 'T-11', 'Red card');


select *
from fifa.player_statistics s;

select *
from fifa.team_statistics s;


insert into Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES 
('M-2014-02', 'P-05805', 'T-11', 'Goal');



select *
from fifa.player_statistics s;

select *
from fifa.team_statistics s;









