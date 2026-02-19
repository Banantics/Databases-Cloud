
-- Use the appropriate database
USE Group_19_FIFA;
GO

-- Create necessary log tables
DROP TABLE IF EXISTS fifa.team_statistics_log;
GO
CREATE TABLE fifa.team_statistics_log (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    team_id NVARCHAR(50) NOT NULL,
    tournament_id NVARCHAR(50) NOT NULL,
    event_time DATETIME DEFAULT GETDATE(),
    goals_scored INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    red_cards INT DEFAULT 0
);
GO

DROP TABLE IF EXISTS fifa.player_statistics_log;
GO
CREATE TABLE fifa.player_statistics_log (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    player_id NVARCHAR(50) NOT NULL,
    tournament_id NVARCHAR(50) NOT NULL,
    event_time DATETIME DEFAULT GETDATE(),
    goals INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    red_cards INT DEFAULT 0
);
GO

DROP TABLE IF EXISTS fifa.award_winners_log;
GO
CREATE TABLE fifa.award_winners_log (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    tournament_id NVARCHAR(50) NOT NULL,
    player_id NVARCHAR(50) NOT NULL,
    award_description NVARCHAR(50) NOT NULL,
    event_time DATETIME DEFAULT GETDATE()
);
GO

-- Triggers implementation
-- Trigger to update team statistics
drop trigger if exists fifa.update_team_statistics;
GO

CREATE TRIGGER fifa.update_team_statistics
ON fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
    -- Update team statistics for existing teams
    UPDATE fifa.team_statistics
    SET 
        goals_scored = goals_scored + subquery.goals
    FROM fifa.team_statistics ts
    INNER JOIN (
        SELECT
            e.team_id,
            m.tournament_id,
            SUM(CASE WHEN e.event_type = 'Goal' THEN 1 ELSE 0 END) AS goals,
            SUM(CASE WHEN e.event_type = 'Yellow card' THEN 1 ELSE 0 END) AS yellow_cards,
            SUM(CASE WHEN e.event_type = 'Red card' THEN 1 ELSE 0 END) AS red_cards
        FROM inserted e
        INNER JOIN fifa.Matches m ON e.match_id = m.match_id
        GROUP BY e.team_id, m.tournament_id
    ) AS subquery
    ON ts.team_id = subquery.team_id AND ts.tournament_id = subquery.tournament_id;

    -- Insert logs for updated team statistics
    -- ����������� � update_team_statistics
		INSERT INTO fifa.team_statistics_log (team_id, tournament_id, goals_scored, yellow_cards, red_cards)
		SELECT 
			ts.team_id, ts.tournament_id, ts.goals_scored, subquery.yellow_cards, subquery.red_cards
		FROM fifa.team_statistics ts
		INNER JOIN (
			SELECT
				e.team_id,
				m.tournament_id,
				SUM(CASE WHEN e.event_type = 'Goal' THEN 1 ELSE 0 END) AS goals,
				SUM(CASE WHEN e.event_type = 'Yellow card' THEN 1 ELSE 0 END) AS yellow_cards,
				SUM(CASE WHEN e.event_type = 'Red card' THEN 1 ELSE 0 END) AS red_cards
			FROM inserted e
			INNER JOIN fifa.Matches m ON e.match_id = m.match_id
			GROUP BY e.team_id, m.tournament_id
		) AS subquery
		ON ts.team_id = subquery.team_id AND ts.tournament_id = subquery.tournament_id;
END;
GO

-- Trigger to update player statistics
Drop trigger if EXISTS fifa.update_player_statistics;
go
CREATE TRIGGER fifa.update_player_statistics
ON fifa.Event
AFTER INSERT, UPDATE
AS
BEGIN
    -- Update player statistics for existing players
    -- ����������� � update_player_statistics
		UPDATE fifa.player_statistics
		SET 
			goals = ps.goals + subquery.goals,
			yellow_cards = ps.yellow_cards + subquery.yellow_cards,
			red_card = ps.red_card + subquery.red_cards
		FROM fifa.player_statistics ps
		INNER JOIN (
			SELECT
				e.player_id_1 AS player_id,
				m.tournament_id,
				SUM(CASE WHEN e.event_type = 'Goal' THEN 1 ELSE 0 END) AS goals,
				SUM(CASE WHEN e.event_type = 'Yellow card' THEN 1 ELSE 0 END) AS yellow_cards,
				SUM(CASE WHEN e.event_type = 'Red card' THEN 1 ELSE 0 END) AS red_cards
			FROM inserted e
			INNER JOIN fifa.Matches m ON e.match_id = m.match_id
			GROUP BY e.player_id_1, m.tournament_id
		) AS subquery
		ON ps.player_id = subquery.player_id AND ps.tournament_id = subquery.tournament_id;


    -- Insert logs for updated player statistics
    INSERT INTO fifa.player_statistics_log (player_id, tournament_id, goals, yellow_cards, red_cards)
    SELECT 
        ps.player_id, ps.tournament_id, ps.goals, ps.yellow_cards, ps.red_card
    FROM fifa.player_statistics ps
    INNER JOIN inserted e ON ps.player_id = e.player_id_1;
END;
GO

-- Trigger to update award winners
DROP TRIGGER IF EXISTS fifa.update_award_winners;
GO
CREATE TRIGGER fifa.update_award_winners
ON fifa.player_statistics
AFTER INSERT, UPDATE
AS
BEGIN
    -- Determine top players based on goals
    WITH RankedPlayers AS (
        SELECT 
            ps.tournament_id, ps.player_id, ps.goals,
            RANK() OVER (PARTITION BY ps.tournament_id ORDER BY ps.goals DESC) AS rank
        FROM fifa.player_statistics ps
    )
    -- Insert logs for award winners
    INSERT INTO fifa.award_winners_log (tournament_id, player_id, award_description)
    SELECT 
        rp.tournament_id, rp.player_id, 
        CASE rp.rank 
            WHEN 1 THEN 'Golden Boot'
            WHEN 2 THEN 'Silver Boot'
            WHEN 3 THEN 'Bronze Boot'
        END
    FROM RankedPlayers rp
    WHERE rp.rank IN (1, 2, 3);
END;
GO

drop trigger if exists fifa.update_group_classification;
go
CREATE TRIGGER fifa.update_group_classification
ON fifa.Event
AFTER INSERT
AS
BEGIN
    -- Update group standings for teams
    UPDATE fifa.Group_Standings
    SET 
        matches_played = subquery.matches_played,
        wins = subquery.wins,
        losses = subquery.losses,
        draws = subquery.draws,
        goals_socred = subquery.goals_socred,
        points = subquery.points
    FROM fifa.Group_Standings gs
    INNER JOIN (
        SELECT 
            tg.group_id,
            m.tournament_id,
            tg.team_id,
            COUNT(CASE WHEN m.home_team_id = tg.team_id OR m.away_team_id = tg.team_id THEN 1 ELSE NULL END) AS matches_played,
            SUM(CASE WHEN m.match_result = 'Win' AND m.home_team_id = tg.team_id THEN 1 ELSE 0 END) AS wins,
            SUM(CASE WHEN m.match_result = 'Lose' AND m.away_team_id = tg.team_id THEN 1 ELSE 0 END) AS losses,
            SUM(CASE WHEN m.match_result = 'Draw' THEN 1 ELSE 0 END) AS draws,
            SUM(CASE WHEN m.home_team_id = tg.team_id THEN m.home_team_score ELSE m.away_team_score END) AS goals_socred,  
            SUM(CASE 
                WHEN m.match_result = 'Win' AND m.home_team_id = tg.team_id THEN 3
                WHEN m.match_result = 'Win' AND m.away_team_id = tg.team_id THEN 3
                WHEN m.match_result = 'Draw' THEN 1
                ELSE 0 END) AS points
        FROM inserted e
        INNER JOIN fifa.Matches m ON e.match_id = m.match_id
        INNER JOIN fifa.Team_Groups tg ON tg.team_id = m.home_team_id OR tg.team_id = m.away_team_id
        GROUP BY tg.group_id, m.tournament_id, tg.team_id
    ) AS subquery
    ON gs.group_id = subquery.group_id AND gs.team_id = subquery.team_id;

    -- Determine advancing teams
    WITH RankedTeams AS (
        SELECT 
            group_id,
            team_id,
            points,
            goals_socred, -- Используем правильное имя столбца
            RANK() OVER (PARTITION BY group_id ORDER BY points DESC, goals_socred DESC) AS team_rank
        FROM fifa.Group_Standings
    )
    UPDATE fifa.Group_Standings
    SET to_next_stage = CASE 
        WHEN RankedTeams.team_rank <= 2 THEN 'yes'
        ELSE 'no'
    END
    FROM fifa.Group_Standings gs
    INNER JOIN RankedTeams
    ON gs.group_id = RankedTeams.group_id AND gs.team_id = RankedTeams.team_id;
END;
GO

-- Test data
INSERT INTO fifa.Event (match_id, player_id_1, team_id, event_type)
VALUES 
('M-2014-92', 'P-05805', 'T-01', 'Goal'),
('M-2014-92', 'P-05805', 'T-01', 'Red card'),
('M-2014-92', 'P-01416', 'T-01', 'Yellow card'),
('M-2014-92', 'P-21790', 'T-46', 'Goal'),
('M-2014-92', 'P-21790', 'T-09', 'Goal'),
('M-2014-92', 'P-70650', 'T-01', 'Red card');

SELECT * FROM fifa.team_statistics;
SELECT * FROM fifa.player_statistics;

select * from fifa.Group_Standings;

SELECT name, parent_id, is_disabled
FROM sys.triggers;



