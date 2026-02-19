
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

--- trg_YellowCard      +	+	+	+	+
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
	declare @YellowCard int =1;
	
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
			
		if exists (select 1 from fifa.yellow_card_log where player_id=@PlayerID and match_id=@MatchID and tournament_id=@TournamentID)
		begin
			update fifa.yellow_card_log
			set yellow_card_count=@YellowCard
			where player_id=@PlayerID and tournament_id=@TournamentID and match_id=@MatchID
		end
		else 
		begin
		
			insert into fifa.yellow_card_log(
				player_id, match_id, tournament_id, yellow_card_count
			)
			values(@PlayerID,@MatchID,@TournamentID,1);
		end
	end
end;
go


-- yellow card inserts 
--will set to null if there are none 
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-02', 'P-05805', 'T-11', 'Yellow card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-01416', 'T-73', 'Yellow card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-21790', 'T-48', 'Yellow card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-21790', 'T-48', 'Yellow card');

select * from fifa.yellow_card_log;
go

select *from fifa.player_statistics;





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


--- trg_RedCard      +	+	+	+	+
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
	declare @RedCardCount int =1 ;
	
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
		
		if exists (select 1 from fifa.red_card_log where player_id=@PlayerID and match_id=@MatchID and tournament_id=@TournamentID)	
		begin 
			update fifa.red_card_log
			set Red_card_count =@RedCardCount
			where player_id=@PlayerID and match_id=@MatchID and tournament_id=@TournamentID;
		end 
		else 
		begin
			insert into fifa.red_card_log(
				player_id, match_id, tournament_id, red_card_count
			)
			values(@PlayerID,@MatchID,@TournamentID,@RedCardCount);
		end		
	end
end;
go
-- red card inserts 
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-02', 'P-05805', 'T-11', 'Red card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-01416', 'T-73', 'Red card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-21790', 'T-48', 'Red card');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-21790', 'T-48', 'Red card');

select * from fifa.red_card_log;
go

select *from fifa.player_statistics;





-- Drop and recreate the trigger
DROP table IF EXISTS fifa.Goal_Scored_Log;
go
CREATE TABLE fifa.Goal_Scored_Log (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    tournament_id NVARCHAR(50) NOT NULL,
    player_id NVARCHAR(50) NOT NULL,
    team_id NVARCHAR(50) NOT NULL,
    match_id NVARCHAR(50) NOT NULL,
    goal_time DATETIME DEFAULT GETDATE()
);
go


drop trigger if exists fifa.trg_Goal_Scored;
go
CREATE TRIGGER fifa.trg_Goal_Scored
ON fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
	--BEGIN TRANSACTION;
    DECLARE @PlayerID NVARCHAR(50);
    DECLARE @MatchID NVARCHAR(50);
    DECLARE @TournamentID NVARCHAR(50);
    DECLARE @EventType NVARCHAR(50);
    DECLARE @TeamID NVARCHAR(50);

    SELECT @PlayerID = ins.player_id_1,
           @MatchID = ins.match_id,
           @EventType = ins.event_type,
           @TeamID = ins.team_id
    FROM inserted ins;

    IF @EventType = 'Goal'
    BEGIN
        SELECT @TournamentID = m.tournament_id
        FROM fifa.Matches m
        WHERE m.match_id = @MatchID;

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
		END;

		if Exists (select 1 from fifa.team_statistics where team_id=@TeamID and tournament_id =@TournamentID)
		begin
			update fifa.team_statistics 
			set goals_scored =goals_scored +1
			--set goals_scored =goals_scored +1
			where team_id =@TeamID and tournament_id = @TournamentID;
		end
		else 
		BEGIN
			INSERT INTO fifa.team_statistics (tournament_id, team_id, goals_scored)
			VALUES (@TournamentID, @TeamID, 1);
		END;

			if exists(
			select 1
			from fifa.Matches m
			where @MatchID=m.match_id 
			and @TeamID=m.home_team_id
			and @TournamentID = m.tournament_id
			)
			begin 
				update fifa.Matches 
				set home_team_score = home_team_score +1
				where  @MatchID=match_id;
			end
			else if exists(
				select 1
				from fifa.Matches m
				where @MatchID=m.match_id 
				and @TeamID=m.away_team_id
				and @TournamentID = m.tournament_id
			)
			begin 
				update fifa.Matches 
				set away_team_score = away_team_score +1
				where  @MatchID=match_id;
			end;

        -- Insert into Goal_Scored_Log
        INSERT INTO Group_19_FIFA.fifa.Goal_Scored_Log (tournament_id, player_id, team_id, match_id)
        VALUES (@TournamentID, @PlayerID, @TeamID, @MatchID);
    END;
	--COMMIT TRANSACTION;
END;
go
--goals scored insert
insert into Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-02', 'P-05805', 'T-11', 'Goal');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-01', 'P-70650', 'T-18', 'Goal');
INSERT INTO Group_19_FIFA.fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES ('M-2014-03', 'P-21790', 'T-48', 'Goal');

select * from fifa.team_statistics
select * from fifa.player_statistics


select * from fifa.Goal_Scored_Log;
go





drop table if exists fifa.Tournament_Winner_Log;
create table fifa.Tournament_Winner_Log(
	log_id int identity(1,1) primary key,
    event_time DATETIME DEFAULT GETDATE(),
	match_id nvarchar(50),
    tournament_id nvarchar(50),
    stage_number int,
	team_id nvarchar(50),
	win_type nvarchar(50)
);

go

--- update_tournament_winner      +		+		+		+		+

drop trigger if exists fifa.update_tournament_winner;
go
create trigger fifa.update_tournament_winner
on fifa.Matches
after insert, update 
as 
begin
	 DECLARE @tournament_id NVARCHAR(50), 
		@match_id NVARCHAR(50), 
		@home_team_id NVARCHAR(50), 
        @away_team_id NVARCHAR(50), 
		@home_team_score INT, 
		@away_team_score INT, 
		@winner_team NVARCHAR(50);

	select  @tournament_id=ins.tournament_id,
			@match_id = ins.match_id,
           @home_team_id = ins.home_team_id,
           @away_team_id = ins.away_team_id,
           @home_team_score = ins.home_team_score,
           @away_team_score = ins.away_team_score
	from inserted ins

	--if stage num is 6
	if EXISTS(
		select 1
		from fifa.Groups g
		where g.tournament_id = @tournament_id
			and g.stage_name =1 --change to 1 to test 
			and g.group_id in (
				select tg.group_id
				from fifa.Team_Groups tg
				where team_id = @home_team_id
					or team_id =@away_team_id)
	)
	begin 
		IF @home_team_score > @away_team_score
		begin 
            set @winner_team = 'home team win';
		end
        ELSE IF @away_team_score > @home_team_score
		begin
            SET @winner_team = 'away team win';
		end
        ELSE
		begin
				SET @winner_team = 'draw'; 
		end;

		if exists (
			select 1
			from fifa.Tournament t
			where @tournament_id = t.tournament_id
		)
		begin
			update fifa.Tournament 
			set winner_team=@winner_team
			where tournament_id = @tournament_id;
		end
	
		

			insert into fifa.Tournament_Winner_Log(tournament_id,stage_number,team_id,win_type,match_id)
				values(@tournament_id,6,@away_team_id,@winner_team,@match_id);
	
	end;
end;
go
	
-- to test you need to change the condision to stage 1 cause they are all stage 1
---can only be run once because is inserting primary key tournament_id and match_id
--use update instead after first run 
INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ('WC-2022' ,'M-2014-88', 'T-18', 'T-47', 3,8);
go
INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ('WC-2022' ,'M-2014-89', 'T-11', 'T-47', 8,1);
go
INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ('WC-2022' ,'M-2014-87', 'T-11', 'T-47', 1,1);
go

update fifa.Matches
set home_team_score = 9,
	 away_team_score = 90
where tournament_id='WC-2022' and match_id='M-2014-87';

-- the log is supposed to make a new one each time 
--time stamp will show you what to choose 
select * from fifa.Tournament_Winner_Log;

select *from fifa.Tournament
where tournament_id='WC-2022'





drop table if exists fifa.Team_Points_Log;
go
create table fifa.Team_Points_Log(
	log_id int identity(1,1) primary key,
	match_id nvarchar(50) not null,
	tournament_id nvarchar(50) not null,
	winning_team nvarchar(50) not null,
	win_type nvarchar(50),
    stage_num int ,
    update_time DATETIME DEFAULT GETDATE()
);
go

--- update_team_points      +		+		+		+		+
DROP TRIGGER IF EXISTS fifa.update_team_points;
GO
CREATE TRIGGER fifa.update_team_points
ON fifa.Matches
AFTER INSERT, UPDATE
AS
BEGIN 
    DECLARE @tournament_id NVARCHAR(50),
            @match_id NVARCHAR(50),
            @team1_id NVARCHAR(50),
            @team2_id NVARCHAR(50),
            @team1_score INT,
            @team2_score INT,
            @Stage INT,
            @match_result NVARCHAR(50);

    BEGIN TRY
        -- Loop through each row in the inserted table
        DECLARE cur CURSOR FOR 
        SELECT tournament_id,
				home_team_id,
				away_team_id,
				home_team_score,
				away_team_score,
				match_id
        FROM inserted;

        OPEN cur;
        FETCH NEXT FROM cur INTO @tournament_id, @team1_id, @team2_id, @team1_score, @team2_score, @match_id;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Determine the stage based on the tournament and teams
            SELECT @Stage = g.stage_name
            FROM fifa.Groups g
            JOIN fifa.team_Groups t ON t.group_id = g.group_id
            WHERE g.tournament_id = @tournament_id
            AND (t.team_id = @team1_id OR t.team_id = @team2_id);

            IF @team1_score > @team2_score 
            BEGIN 
                SET @match_result = 'home team win';
                -- Update team statistics for home team
                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team1_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET wins = wins + 1, points = points + 3
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, wins, points)
                    VALUES (@tournament_id, @team1_id, 1, 3);

                -- Update team statistics for away team
                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team2_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET losses = losses + 1
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, losses)
                    VALUES (@tournament_id, @team2_id, 1);

                -- Log the result
                INSERT INTO fifa.Team_Points_Log (match_id, tournament_id, winning_team, stage_num)
                VALUES (@match_id, @tournament_id, @team1_id, @Stage);
            END
            ELSE IF @team1_score < @team2_score
            BEGIN 
                SET @match_result = 'away team win';
                -- Update team statistics for away team
                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team2_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET wins = wins + 1, points = points + 3
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, wins, points)
                    VALUES (@tournament_id, @team2_id, 1, 3);

                -- Update team statistics for home team
                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team1_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET losses = losses + 1
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, losses)
                    VALUES (@tournament_id, @team1_id, 1);

                -- Log the result
                INSERT INTO fifa.Team_Points_Log (match_id, tournament_id, winning_team, stage_num)
                VALUES (@match_id, @tournament_id, @team2_id, @Stage);
            END
            ELSE
            BEGIN 
                SET @match_result = 'draw';

                -- Update statistics for both teams in case of draw
                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team1_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET draws = draws + 1, points = points + 1
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, draws, points)
                    VALUES (@tournament_id, @team1_id, 1, 1);

                MERGE INTO fifa.team_statistics AS target
                USING (SELECT @tournament_id AS tournament_id, @team2_id AS team_id) AS source
                ON target.tournament_id = source.tournament_id AND target.team_id = source.team_id
                WHEN MATCHED THEN
                    UPDATE SET draws = draws + 1, points = points + 1
                WHEN NOT MATCHED THEN
                    INSERT (tournament_id, team_id, draws, points)
                    VALUES (@tournament_id, @team2_id, 1, 1);

                -- Log the result for both teams
                INSERT INTO fifa.Team_Points_Log (match_id, tournament_id, winning_team, stage_num)
                VALUES (@match_id, @tournament_id, @team1_id, @Stage);

                INSERT INTO fifa.Team_Points_Log (match_id, tournament_id, winning_team, stage_num)
                VALUES (@match_id, @tournament_id, @team2_id, @Stage);
            END;

            -- Update the match result in the Matches table
            UPDATE fifa.Matches 
            SET match_result = @match_result
            WHERE match_id = @match_id; 

            FETCH NEXT FROM cur INTO @tournament_id, @team1_id, @team2_id, @team1_score, @team2_score, @match_id;
        END;

        CLOSE cur;
        DEALLOCATE cur;
    END TRY
    BEGIN CATCH
        -- Handle errors
        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH;
END;
GO

INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ( 'WC-2022','M-2014-90', 'T-18', 'T-47', 3,8);
INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ( 'WC-2022','M-2014-91', 'T-18', 'T-47', 8,3);
INSERT into Group_19_FIFA.fifa.Matches(tournament_id, match_id, home_team_id, away_team_id, home_team_score,away_team_score)
VALUES ('WC-2022' ,'M-2014-92', 'T-11', 'T-47', 1,1);
select * from fifa.Team_Points_Log;
select * from fifa.Matches where match_id='M-2014-92'






drop table if exists fifa.awards_log;
go
create table fifa.awards_log (
	log_id INT IDENTITY(1,1) PRIMARY KEY,
	player_id nvarchar(50) not null,
	award_description nvarchar(50), 
	team_id nvarchar(50)not null
);
go
drop trigger if exists fifa.trg_UpdateAwards;
go

CREATE TRIGGER fifa.trg_UpdateAwards
ON fifa.player_statistics
AFTER INSERT, UPDATE
AS
BEGIN

    DECLARE @AwardedPlayers TABLE (
        player_id nvarchar(50),
        award_description VARCHAR(50),
        team_id VARCHAR(50)
    );

    DECLARE @PlayerRankings TABLE (
        player_id nvarchar(50),
        tournament_id nvarchar(50),
        goals INT,
        Ranking INT,
        team_id VARCHAR(50)
    );

	INSERT INTO @PlayerRankings (player_id, tournament_id, goals, Ranking, team_id)
    SELECT 
        ps.player_id, 
        ps.tournament_id, 
        ps.goals,
        RANK() OVER (PARTITION BY ps.tournament_id ORDER BY ps.goals DESC) AS Ranking,
        tp.team_id
    FROM fifa.player_statistics ps
	inner join fifa.Players p
		on p.player_id=ps.player_id
    INNER JOIN fifa.Team_Players tp 
        ON ps.player_id = tp.player_id AND ps.tournament_id = tp.tournament_id
    WHERE ps.tournament_id IN (SELECT DISTINCT tp.tournament_id FROM inserted);

        
	DELETE FROM fifa.Award_Winner
	WHERE Tournament_id IN (SELECT DISTINCT Tournament_id FROM inserted)
    AND award_id IN ('A-4'		,'A-5'		,'A-6');
	--				Golden Boot ,Silver Boot ,Bronze Boot

	--Golden boot
	INSERT INTO fifa.Award_Winner(Tournament_id,award_id, Player_id, team_id)
	SELECT pr.tournament_id, pr.player_id, 'Golden Boot', pr.team_id
	FROM @PlayerRankings pr
	WHERE pr.Ranking = 1;



    INSERT INTO @AwardedPlayers (player_id, award_description, team_id)
    SELECT pr.player_id, 'Golden Boot', pr.team_id
    FROM @PlayerRankings pr
    WHERE pr.Ranking = 1;

    --Silver Boot
    INSERT INTO fifa.Award_Winner(Tournament_id,award_id, Player_id, team_id)
    SELECT pr.tournament_id, pr.player_id, 'Silver Boot', pr.team_id
    FROM @PlayerRankings pr
    WHERE pr.Ranking = 2;

    INSERT INTO @AwardedPlayers (player_id, award_description, team_id)
    SELECT pr.player_id, 'Silver Boot', pr.team_id
    FROM @PlayerRankings pr
    WHERE pr.Ranking = 2;

    --Bronze Boot
    INSERT INTO fifa.Award_Winner(Tournament_id,award_id, Player_id, team_id)
    SELECT pr.tournament_id, pr.player_id, 'Bronze Boot', pr.team_id
    FROM @PlayerRankings pr
    WHERE pr.Ranking = 3;

    INSERT INTO @AwardedPlayers (player_id, award_description, team_id)
    SELECT pr.player_id, 'Bronze Boot', pr.team_id
    FROM @PlayerRankings pr
    WHERE pr.Ranking = 3;

    -- Log for awards
    INSERT INTO fifa.awards_log (player_id,team_id)
    SELECT i.player_id, p.team_id
    FROM inserted i
	join fifa.Team_Players p
		on p.player_id = i.player_id;
END;
go
INSERT into Group_19_FIFA.fifa.player_statistics(tournament_id,player_id,goals)
VALUES ( 'WC-2018', 'P-00981', 10);
INSERT into Group_19_FIFA.fifa.player_statistics(tournament_id,player_id,goals)
VALUES ( 'WC-2018', 'P-14758', 15);
INSERT into Group_19_FIFA.fifa.player_statistics(tournament_id,player_id,goals)
VALUES ( 'WC-2018', 'P-22992', 1);
select * from fifa.awards_log;


select * from fifa.player_statistics where  player_id='P-00981';

select * from fifa.Award_Winner;

select * from fifa.Team_Players where tournament_id='WC-2018';