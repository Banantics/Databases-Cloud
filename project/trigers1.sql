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

