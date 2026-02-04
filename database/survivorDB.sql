/*
Survivor DB Project
By Team 101: Allie Rose and Byron Hedden
10/26/2023
*/

-- disable foreign key checks and commits
SET FOREIGN_KEY_CHECKS=0;
SET AUTOCOMMIT = 0;

CREATE OR REPLACE TABLE Seasons (
    season_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    title varchar(100) NOT NULL,
    location varchar(100) NOT NULL,
    country varchar(60) NOT NULL,
    PRIMARY KEY (season_id)
);

CREATE OR REPLACE TABLE Episodes (
    episode_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    season_id int(11) DEFAULT NULL,
    title varchar(100) NOT NULL,
    air_date date NOT NULL,
    rating decimal(3,1) NOT NULL,
    mil_view decimal(6,2) NOT NULL,
    PRIMARY KEY (episode_id),
    FOREIGN KEY (season_id) REFERENCES Seasons(season_id)
        ON DELETE CASCADE -- if the season is deleted, all of its episodes are deleted
);

CREATE OR REPLACE TABLE Challenges (
    challenge_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    name varchar(100) NOT NULL,
    is_team_challenge Boolean DEFAULT 1, -- default TRUE for team challenge
    description varchar(1000),
    PRIMARY KEY (challenge_id)
);

CREATE OR REPLACE TABLE Episodes_challenges ( -- transition table
    episode_challenge_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    episode_id int(11) NOT NULL,
    challenge_id int(11) NOT NULL,
    CONSTRAINT ep_challenge UNIQUE (episode_id, challenge_id),
    PRIMARY KEY (episode_challenge_id),
    FOREIGN KEY (episode_id) REFERENCES Episodes(episode_id)
        ON DELETE CASCADE,
    FOREIGN KEY (challenge_id) REFERENCES Challenges(challenge_id)
        ON DELETE CASCADE
    -- if the episode or challenge is deleted, the related Episode_challenges entries are deleted
);

CREATE OR REPLACE TABLE Contestants (
    contestant_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    PRIMARY KEY (contestant_id)
);

CREATE OR REPLACE TABLE Episodes_contestants ( -- transition table
    episode_contestant_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    episode_id int(11) NOT NULL,
    contestant_id int(11) NOT NULL,
    CONSTRAINT ep_contestant UNIQUE (episode_id, contestant_id),
    PRIMARY KEY (episode_contestant_id),
    FOREIGN KEY (episode_id) REFERENCES Episodes(episode_id)
        ON DELETE CASCADE,
    FOREIGN KEY (contestant_id) REFERENCES Contestants(contestant_id)
        ON DELETE CASCADE
    -- if the episode or contestant is deleted, the related Episodes_contestants entries are deleted
);

CREATE OR REPLACE TABLE Contestant_season_performances (
    contestant_performance_id int(11) AUTO_INCREMENT UNIQUE NOT NULL,
    contestant_id int(11) NOT NULL,
    season_id int(11) NOT NULL,
    age int(11) NOT NULL,
    on_jury Boolean NOT NULL DEFAULT 0, -- default FALSE for being on the jury
    thousands_winning int(11) NOT NULL DEFAULT 0, -- default no winnings
    CONSTRAINT contestant_season UNIQUE (contestant_id, season_id),
    PRIMARY KEY (contestant_performance_id),
    FOREIGN KEY (contestant_id) REFERENCES Contestants(contestant_id)
        ON DELETE CASCADE,
    FOREIGN KEY (season_id) REFERENCES Seasons(season_id)
        ON DELETE CASCADE 
    -- if the contestant or season is deleted, the related Contestant_season_performances entries are deleted 
);

-- insert data into Seasons table
INSERT INTO Seasons ( title, location, country ) VALUES
    ( 'Borneo', 'Pulau Tiga, Sabah', 'Malaysia' ),
    ( 'The Australian Outback', 'Herbert River at Goshen Station, Queensland', 'Australia' ),
    ( 'Africa', 'Shaba National Reserve', 'Kenya' ),
    ( 'Marquesas', 'Nuka Hiva, Marquesas Islands', 'French Polynesia' ),
    ( 'Thailand', 'Ko Tarutao, Satun Province', 'Thailand' ),
    ( 'Cambodia - Second Chance', 'Koh Rong', 'Cambodia' );

-- insert data into Episodes table
INSERT INTO Episodes ( season_id, title, air_date, rating, mil_view ) VALUES
    ( ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ), 'The Marooning', 20000531, 8.0, 15.51 ),
    ( ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ), 'The Generation Gap', 20000607, 7.4, 18.10 ),
    ( ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ), 'The Final Four', 20000823, 8.6, 51.69 ),
    ( ( SELECT season_id FROM Seasons WHERE title = 'The Australian Outback' ), 'Stranded', 20010128, 7.7, 45.37 ),
    ( ( SELECT season_id FROM Seasons WHERE title = 'Africa' ), 'The Twist', 20011108, 7.8, 20.55  ),
    ( NULL, 'Survivor at 40: Greatest Episodes and Players', 20200205, 8.0, 3.82 );

-- insert data into Challenges table
INSERT INTO Challenges ( name, is_team_challenge, description ) VALUES
    ( 'Quest for Fire', 1, 'Each team navigates a vehicle with a fire source and two torches while all team members keep one hand 
    on the vehicle. The first team to light all torches on a path on land and in the water wins.' ),
    ( 'Get Your Goat', 1, 'Each team attempts to transport animals into a pen. First team to get all animals into their pin wins.' ),
    ( 'Fallen Comrades', 0, 'Each remaining contestant answers questions about the eliminated contestants. The contestant with the 
    most correct answers or first to 10 correct answers wins.' ),
    ( 'Hands on a Hard Idol', 0, 'Each contestant stands on a small log and keeps one hand on the Immunity Idol at all times. Taking
    a hand off the Idol, falling off the log, or lifting a foot off the log eliminates the contestant. The final player left standing 
    wins.' );

INSERT INTO Contestants ( first_name, last_name ) VALUES
    ( 'Richard', 'Hatch' ),
    ( 'Sonja', 'Christopher' ),
    ( 'Kelly', 'Wiglesworth' ),
    ( 'Tina', 'Wesson' ),
    ( 'Jerri', 'Manthey' );

-- insert data into Episode_challenges table
INSERT INTO Episodes_challenges ( episode_id, challenge_id ) VALUES
    ( 
        ( SELECT episode_id FROM Episodes WHERE title = 'The Marooning' ), 
        ( SELECT challenge_id FROM Challenges WHERE name = 'Quest for Fire' ) 
    ),
    ( 
        ( SELECT episode_id FROM Episodes WHERE title = 'The Generation Gap' ),
        ( SELECT challenge_id FROM Challenges WHERE name = 'Quest for Fire' ) 
    ),
    (  
        ( SELECT episode_id FROM Episodes WHERE title = 'The Final Four' ),
        ( SELECT challenge_id FROM Challenges WHERE name = 'Fallen Comrades' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Twist' ),
        ( SELECT challenge_id FROM Challenges WHERE name = 'Get Your Goat' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Final Four' ),
        ( SELECT challenge_id FROM Challenges WHERE name = 'Hands on a Hard Idol' )
    );

-- insert data into Episode_contestants table
INSERT INTO Episodes_contestants ( episode_id, contestant_id ) VALUES
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Marooning' ),
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Richard' and last_name = 'Hatch' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Marooning' ),
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Sonja' and last_name = 'Christopher' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Marooning' ),
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Kelly' and last_name = 'Wiglesworth' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Final Four' ),
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Richard' and last_name = 'Hatch' )
    ),
    (
        ( SELECT episode_id FROM Episodes WHERE title = 'The Final Four' ),
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Kelly' and last_name = 'Wiglesworth' )
    );

-- insert data into Contestant_season_performances table
INSERT INTO Contestant_season_performances ( contestant_id, season_id, age, on_jury, thousands_winning  ) VALUES
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Richard' AND last_name = 'Hatch' ),
        ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ),
        39, 0, 1000
    ),
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Sonja' AND last_name = 'Christopher' ),
        ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ),
        63, 0, 0
    ),
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Kelly' AND last_name = 'Wiglesworth' ),
        ( SELECT season_id FROM Seasons WHERE title = 'Borneo' ),
        22, 0, 100
    ),
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Tina' AND last_name = 'Wesson' ),
        ( SELECT season_id FROM Seasons WHERE title = 'The Australian Outback' ),
        39, 0, 1000
    ),
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Jerri' AND last_name = 'Manthey' ),
        ( SELECT season_id FROM Seasons WHERE title = 'The Australian Outback' ),
        30, 1, 0
    ),
    (
        ( SELECT contestant_id FROM Contestants WHERE first_name = 'Kelly' AND last_name = 'Wiglesworth' ),
        ( SELECT season_id FROM Seasons WHERE title = 'Cambodia - Second Chance' ),
        37, 1, 0
    );

-- enable foreign key checks and commits
SET FOREIGN_KEY_CHECKS = 1;
COMMIT;