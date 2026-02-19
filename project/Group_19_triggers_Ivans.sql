
USE Group_19_FIFA;
GO

drop table if exists fifa.player_statistics_log
CREATE TABLE fifa.player_statistics_log (
    statistic_id INT identity(1,1),
    player_id NVARCHAR(50) NOT NULL,
    tournament_id NVARCHAR(50) NOT NULL,
    goals INT NULL,
    red_card INT NULL,
    yellow_cards INT NULL,
    added_time DATETIME NOT NULL DEFAULT GETDATE()
);


drop table if exists fifa.team_statistics_log
CREATE TABLE fifa.team_statistics_log (
    statistic_id INT identity (1,1),
    team_id NVARCHAR(50) NOT NULL,
    tournament_id NVARCHAR(50) NOT NULL,
    goals_scored INT NULL,
    added_time DATETIME NOT NULL DEFAULT GETDATE()
);

ALTER TABLE fifa.Group_Standings
ADD goals_against INT DEFAULT 0,
    goal_difference INT DEFAULT 0;




DROP TRIGGER IF EXISTS fifa.update_team_statistics;
GO
CREATE TRIGGER fifa.update_team_statistics
ON fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @MatchID NVARCHAR(50);
    DECLARE @PlayerID NVARCHAR(50);
    DECLARE @TeamID NVARCHAR(50);
    DECLARE @EventType NVARCHAR(50);
    DECLARE @TournamentID NVARCHAR(50);
    DECLARE @GoalsScored INT;

    
    SELECT 
        @MatchID = ins.match_id,
        @PlayerID = ins.player_id_1,
        @TeamID = ins.team_id,
        @EventType = ins.event_type
    FROM inserted ins;

   
    IF @EventType = 'Goal'
    BEGIN
        
        SELECT @TournamentID = m.tournament_id
        FROM fifa.Matches m
        WHERE m.match_id = @MatchID;

        
        IF EXISTS (SELECT 1 FROM fifa.team_statistics WHERE team_id = @TeamID AND tournament_id = @TournamentID)
        BEGIN
            
            UPDATE fifa.team_statistics
            SET goals_scored = goals_scored + 1
            WHERE team_id = @TeamID AND tournament_id = @TournamentID;

            
            SELECT @GoalsScored = goals_scored
            FROM fifa.team_statistics
            WHERE team_id = @TeamID AND tournament_id = @TournamentID;
        END
        ELSE
        BEGIN
            
            INSERT INTO fifa.team_statistics (tournament_id, team_id, goals_scored)
            VALUES (@TournamentID, @TeamID, 1);

            
            SET @GoalsScored = 1;
        END

        
        INSERT INTO fifa.team_statistics_log (
            team_id, tournament_id, goals_scored
        )
        VALUES (@TeamID, @TournamentID, @GoalsScored);
    END
END;
GO



insert into fifa.Event(match_id, team_id, event_type, player_id_1)
values
('M-2014-02', 'T-31', 'Goal', 'P-44926');
insert into fifa.Event(match_id, team_id, event_type, player_id_1)
values
('M-2014-02', 'T-31', 'Goal', 'P-43350');

select * from fifa.team_statistics;
select * from fifa.team_statistics_log;

 
insert into fifa.event(match_id, team_id, event_type, player_id_1)
values
('M-2014-04', 'T-04', 'Goal', 'P-44926');
insert into fifa.event(match_id, team_id, event_type, player_id_1)
values
('M-2014-04', 'T-04', 'Goal', 'P-44926'); 

select * from fifa.team_statistics;
select * from fifa.team_statistics_log;


INSERT into fifa.Event (match_id, team_id, event_type, player_id_1)
VALUES
('M-2014-06', 'T-38', 'Goal', 'P-29398');
insert into fifa.Event (match_id, team_id, event_type, player_id_1)
values
('M-2014-06', 'T-38', 'Goal', 'P-29398');

select * from fifa.team_statistics;
select * from fifa.team_statistics_log;




DROP TRIGGER IF EXISTS fifa.update_player_statistics;
GO

CREATE TRIGGER fifa.update_player_statistics
ON fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @MatchID NVARCHAR(50);
    DECLARE @PlayerID NVARCHAR(50);
    DECLARE @EventType NVARCHAR(50);
    DECLARE @TournamentID NVARCHAR(50);
    DECLARE @GoalsScored INT;

    SELECT 
        @MatchID = ins.match_id,
        @PlayerID = ins.player_id_1,
        @EventType = ins.event_type
    FROM inserted ins;

   
    IF @EventType = 'Goal'
    BEGIN
        
        SELECT @TournamentID = m.tournament_id
        FROM fifa.Matches m
        WHERE m.match_id = @MatchID;

        
        IF EXISTS (SELECT 1 FROM fifa.player_statistics WHERE player_id = @PlayerID AND tournament_id = @TournamentID)
        BEGIN
            
            UPDATE fifa.player_statistics
            SET goals = goals + 1
            WHERE player_id = @PlayerID AND tournament_id = @TournamentID;

           
            SELECT @GoalsScored = goals
            FROM fifa.player_statistics
            WHERE player_id = @PlayerID AND tournament_id = @TournamentID;
        END
        ELSE
        BEGIN
            
            INSERT INTO fifa.player_statistics (player_id, tournament_id, goals)
            VALUES (@PlayerID, @TournamentID, 1);

           
            SET @GoalsScored = 1;
        END

        
        INSERT INTO fifa.player_statistics_log (
            player_id, tournament_id, goals
        )
        VALUES (@PlayerID, @TournamentID, @GoalsScored);
    END
END;
GO




INSERT into fifa.event(match_id, player_id_1, team_id, event_type)
VALUES
('M-2014-08', 'P-25745', 'T-18', 'Goal');

select * from fifa.player_statistics;
select * from fifa.player_statistics_log; 

select * from fifa.Players; 


INSERT into fifa.event(match_id, player_id_1, team_id, event_type)
VALUES
('M-2014-06', 'P-02465', 'T-18', 'Goal');
INSERT into fifa.event(match_id, player_id_1, team_id, event_type)
VALUES
('M-2014-06', 'P-02465', 'T-18', 'Goal');
INSERT into fifa.event(match_id, player_id_1, team_id, event_type)
VALUES
('M-2014-06', 'P-02839', 'T-18', 'Goal');

select * from fifa.player_statistics;
select * from fifa.player_statistics_log; 


INSERT into fifa.Event (match_id, player_id_1, event_type, team_id)
VALUES 
('M-2014-11','P-05805', 'Goal','T-01');
INSERT into fifa.Event (match_id, player_id_1, event_type, team_id)
VALUES 
('M-2014-11','P-05805', 'Goal', 'T-01');
INSERT into fifa.Event (match_id, player_id_1, event_type, team_id)
VALUES 
('M-2014-11','P-44926', 'Goal', 'T-01');

select * from fifa.player_statistics;
select * from fifa.player_statistics_log; 



DROP TRIGGER IF EXISTS update_group_standings;
GO

CREATE TRIGGER update_group_standings
ON fifa.Matches
AFTER INSERT, UPDATE
AS
BEGIN
    
    UPDATE fifa.Group_Standings
    SET 
        matches_played = matches_played + 1,
        wins = wins + CASE 
                        WHEN (INSERTED.home_team_id = fifa.Group_Standings.team_id AND INSERTED.home_team_score > INSERTED.away_team_score)
                             OR (INSERTED.away_team_id = fifa.Group_Standings.team_id AND INSERTED.away_team_score > INSERTED.home_team_score) THEN 1
                        ELSE 0
                      END,
        losses = losses + CASE 
                            WHEN (INSERTED.home_team_id = fifa.Group_Standings.team_id AND INSERTED.home_team_score < INSERTED.away_team_score)
                                 OR (INSERTED.away_team_id = fifa.Group_Standings.team_id AND INSERTED.away_team_score < INSERTED.home_team_score) THEN 1
                            ELSE 0
                          END,
        draws = draws + CASE 
                         WHEN (INSERTED.home_team_score = INSERTED.away_team_score) THEN 1
                         ELSE 0
                       END,
        goals_socred = goals_socred + CASE 
                                         WHEN fifa.Group_Standings.team_id = INSERTED.home_team_id THEN INSERTED.home_team_score
                                         ELSE INSERTED.away_team_score
                                       END,
        goals_against = ISNULL(goals_against, 0) + CASE 
                                         WHEN fifa.Group_Standings.team_id = INSERTED.home_team_id THEN INSERTED.away_team_score
                                         ELSE INSERTED.home_team_score
                                       END,
        goal_difference = ISNULL(goal_difference, 0) + CASE 
                                              WHEN fifa.Group_Standings.team_id = INSERTED.home_team_id THEN (INSERTED.home_team_score - INSERTED.away_team_score)
                                              ELSE (INSERTED.away_team_score - INSERTED.home_team_score)
                                            END,
        points = points + CASE 
                          WHEN (INSERTED.home_team_id = fifa.Group_Standings.team_id AND INSERTED.home_team_score > INSERTED.away_team_score)
                               OR (INSERTED.away_team_id = fifa.Group_Standings.team_id AND INSERTED.away_team_score > INSERTED.home_team_score) THEN 3
                          WHEN (INSERTED.home_team_score = INSERTED.away_team_score) THEN 1
                          ELSE 0
                        END,
          to_next_stage = CASE
                           WHEN points >= 6 THEN 'yes'
                           ELSE 'no'
                        END
    FROM fifa.Group_Standings
    JOIN INSERTED
        ON (fifa.Group_Standings.team_id = INSERTED.home_team_id AND fifa.Group_Standings.tournament_id = INSERTED.tournament_id)
        OR (fifa.Group_Standings.team_id = INSERTED.away_team_id AND fifa.Group_Standings.tournament_id = INSERTED.tournament_id);
END;
GO


--1st time running - expected draw = 1 (true)
insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-112', 'WC-2014', 'T-08', 'T-03', 4, 4, '2014-12-02', '17:00:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-08';

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-03';

--

--1st time running - expected t-42 win = 1, t-31 loss = 1 (true)
insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-111', 'WC-2014', 'T-31', 'T-42', 1, 7, '2014-12-02', '18:00:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-31'; 
--goals scored = 1, goals against = 7 

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-42';



insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-101', 'WC-2014', 'T-71', 'T-38', 3, 4, '2024-12-02', '18:00:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-71';

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-38';



--team t-46 won multiple matches (3) received 9 points therefore to_next_stage is yes
insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-104', 'WC-2014', 'T-09', 'T-46', 3, 14, '2024-12-02', '18:00:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-09';

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-46';


insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-105', 'WC-2014', 'T-09', 'T-46', 3, 14, '2024-12-02', '18:30:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-09';

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-46';

insert into fifa.Matches (match_id, tournament_id,
home_team_id, away_team_id, home_team_score, away_team_score, match_date, match_time)
VALUES
('M-2014-106', 'WC-2014', 'T-09', 'T-46', 1, 2, '2024-12-02', '18:30:00');

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-09';

SELECT * 
FROM fifa.Group_Standings
WHERE team_id = 'T-46';