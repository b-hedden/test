/*
Group 101 - Survivor DB
Step 3 Data Manipulation Queries
By Allie Rose and Byron Hedden

Note: all variable name placeholders are indicated by a preceeding :colon
*/


/* 
DMQs for Contestants
Note: Left join used in SELECT statement so that contestants that haven't been assigned to any seasons (in Contestant_season_performances) 
    will show up in the table with a count of 0 seasons
*/
SELECT Contestants.first_name as 'First Name', Contestants.last_name as 'Last Name', COUNT(Contestant_season_performances.contestant_id) as 'Number of Seasons'
FROM Contestants
LEFT JOIN Contestant_season_performances ON Contestant_season_performances.contestant_id = Contestants.contestant_id
GROUP BY Contestants.first_name, Contestants.last_name;

-- Add data to Contestants
INSERT INTO Contestants (first_name, last_name)
VALUES (:first_name, :last_name);


/*
DMQs for Seasons
*/
SELECT title as 'Title', location as 'Location', country as 'Country' 
FROM Seasons 
ORDER BY season_id ASC;

-- Add data to Seasons
INSERT INTO Seasons (title, location, country)
VALUES (:title, :location, :country);


/*
DMQs for Contestant_season_performances (Contestant Performance by Season webpage)
Note: 'Contestant_season_performances.thousands_winnings * 1000' enables display as actual amount in table
*/
SELECT Contestants.first_name as 'First Name', Contestants.last_name 'Last Name', Seasons.title as 'Season Title', 
    Contestant_season_performances.age as 'Age', Contestant_season_performances.on_jury as 'On jury?', 
    Contestant_season_performances.thousands_winning * 1000 as 'Winnings' 
FROM Contestant_season_performances 
INNER JOIN Contestants on Contestants.contestant_id = Contestant_season_performances.contestant_id 
INNER JOIN Seasons on Seasons.season_id = Contestant_season_performances.season_id;

-- get contestant data for CREATE/UPDATE form drop-down
SELECT contestant_id as 'ID', CONCAT(first_name, ' ', last_name) as 'Name' 
FROM Contestants;

-- get season data for CREATE/UPDATE form drop-down
SELECT season_id, title 
FROM Seasons;

-- check for duplicate data when adding data (avoid issue with UNIQUE constraint)
SELECT contestant_id, season_id 
FROM Contestant_season_performances 
WHERE contestant_id=:contestant_id and season_id=:season_id;

-- Add data to Contestant_season_performances
INSERT INTO Contestant_season_performances (contestant_id, season_id, age, on_jury, thousands_winning)
VALUES (:contestant_id, :season_id, :age, :on_jury, :winnings);


/*
DMQs for Episodes
*/
SELECT Episodes.episode_id as 'ID', Episodes.title as 'Title', Seasons.title as 'Season', Episodes.air_date as 'Air Date', 
    Episodes.rating as 'Rating (IMDb)', Episodes.mil_view as 'Viewership (in millions)' 
FROM Episodes 
LEFT JOIN Seasons ON Seasons.season_id = Episodes.season_id;

-- get season data for CREATE/UPDATE form drop-down
SELECT season_id, title 
FROM Seasons;

-- Add data to Episodes with NULL season_id
INSERT INTO Episodes (title, air_date, rating, mil_view) 
VALUES (:title, :air_date, :rating, :mil_view);

-- Add data to Episodes with non-NULL season_id
INSERT INTO Episodes (title, season_id, air_date, rating, mil_view)
VALUES (:title, :season_id, :air_date, :viewership);

-- Pull data to edit in Episodes
SELECT episode_id as 'ID', title as 'Title', season_id as 'Season Number', air_date as 'Air Date', 
    rating as 'Rating (IMDb)', mil_view as 'Viewership (in millions)' 
FROM Episodes 
WHERE Episodes.episode_id = :episode_id;

-- Update data in Episodes with NULL season_id
UPDATE Episodes 
SET title = :title, season_id = NULL, air_date = :air_date, rating = :rating, mil_view = :mil_view 
WHERE episode_id = :episode_id;

-- Update data in Episodes with non-NULL season_id
UPDATE Episodes
SET title=:title, 
    season_id=:season_id,
    air_date=:air_date,
    rating=:rating, 
    mil_view=:viewership
WHERE episode_id=:episode_id;

-- Delete data from Episodes
DELETE FROM Episodes
WHERE episode_id=:episode_id;


/*
DMQs for Challenges
*/
SELECT name as 'Name', is_team_challenge as 'Team Challenge?', description as 'Description' 
FROM Challenges;

-- Add data to Challenges
INSERT INTO Challenges (name, is_team_challenge, description)
VALUES (:name, :team_challenge, :description);


/*
DMQs for Episodes_challenges
*/
-- get all associated episodes and challenges
SELECT Episodes_challenges.episode_challenge_id AS 'ID', Episodes.title AS 'Episode Title', Challenges.name AS 'Challenge' 
FROM Episodes 
INNER JOIN Episodes_challenges ON Episodes.episode_id = Episodes_challenges.episode_id 
INNER JOIN Challenges ON Challenges.challenge_id = Episodes_challenges.challenge_id 
ORDER BY 'Episode Title', 'Challenge';

-- get episode data for CREATE/UPDATE form drop-down
SELECT episode_id, title 
FROM Episodes;

-- get challenge data for CREATE/UPDATE form drop-down
SELECT challenge_id, name 
FROM Challenges;

-- check for duplicate data before adding/editing data (to avoid issue with UNIQUE constraint)
SELECT episode_id, challenge_id 
FROM Episodes_challenges 
WHERE episode_id=:episode_id and challenge_id=:challenge_id;

-- CREATE an episode-challenge link
INSERT INTO Episodes_challenges (episode_id, challenge_id)
VALUES  (:episode_id, :challenge_id);

-- SELECT to pre-fill form fields in UPDATE form
SELECT Episodes_challenges.episode_challenge_id AS 'ID', Episodes.title, Challenges.name 
FROM Episodes 
INNER JOIN Episodes_challenges ON Episodes.episode_id = Episodes_challenges.episode_id 
INNER JOIN Challenges ON Challenges.challenge_id = Episodes_challenges.challenge_id 
WHERE Episodes_challenges.episode_challenge_id = :ID;

-- UPDATE data in Episodes_challenges
UPDATE Episodes_challenges
SET episode_id=:episode_id, challenge_id=:challenge_id
WHERE episode_challenge_id=:episode_challenge_id;

-- delete data from Episodes_challengs
DELETE FROM Episodes_challenges
WHERE episode_challenge_id=:episode_challenge_id;


/*
DMQs for Episodes_contestants
*/
-- get all associated contestants and episodes
SELECT CONCAT(Contestants.first_name, ' ', Contestants.last_name) AS 'Contestant', Episodes.title AS 'Episode Title'
FROM Episodes
INNER JOIN Episodes_contestants ON Episodes.episode_id = Episodes_contestants.episode_id
INNER JOIN Contestants ON Contestants.contestant_id = Episodes_contestants.contestant_id
ORDER by 'Contestant', 'Episode Title';

-- get contestant data for add form drop-down
SELECT contestant_id, CONCAT(first_name, ' ', last_name) AS 'Name' 
FROM Contestants;

-- get episode data for add form drop-down
SELECT episode_id, title 
FROM Episodes;

-- check for duplicate data before adding data (to avoid issue with UNIQUE constraint)
SELECT episode_id, contestant_id 
FROM Episodes_contestants 
WHERE episode_id=:episode_id and contestant_id=:contestant_id;

-- add a contestant-episode data point
INSERT INTO Episodes_contestants (contestant_id, episode_id)
VALUES (:contestant_id, :episode_id);