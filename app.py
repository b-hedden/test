# Citation for the Configuration and Listener sections of this app (indicated with a preceding comment)
# Date: 12/10/2023
# Copied from the CS340 flask-starter-app, available here: https://github.com/osu-cs340-ecampus/flask-starter-app
# All code in the Routes section is original to Allie Rose and Byron Hedden.

from flask import Flask, render_template, json, request, redirect
import os
from flask_mysqldb import MySQL
from dotenv import load_dotenv, find_dotenv
load_dotenv(find_dotenv())

# Configuration

app = Flask(__name__)
app.config['MYSQL_HOST'] = os.environ.get("340DBHOST")
app.config['MYSQL_USER'] = os.environ.get("340DBUSER")
app.config['MYSQL_PASSWORD'] = os.environ.get("340DBPW")
app.config['MYSQL_DB'] = os.environ.get("340DB")
app.config['MYSQL_CURSORCLASS'] = "DictCursor"
mysql = MySQL(app)

# Routes 

@app.route('/')
def root():
    return render_template("main.j2")

# Routes for Episodes_challenges
@app.route('/Episodes_challenges', methods=["POST", "GET"])
def Episodes_challenges():
    if request.method == "GET":
        
        # SELECT for main table 
        query = "SELECT Episodes_challenges.episode_challenge_id AS 'ID', Episodes.title AS 'Episode Title', Challenges.name AS 'Challenge' FROM Episodes INNER JOIN Episodes_challenges ON Episodes.episode_id = Episodes_challenges.episode_id INNER JOIN Challenges ON Challenges.challenge_id = Episodes_challenges.challenge_id ORDER BY 'Episode Title', 'Challenge';"
        
        # SELECTs for the add form drop-downs
        query2 = "SELECT episode_id, title FROM Episodes;"
        query3 = "SELECT challenge_id, name FROM Challenges;"

        cursor = mysql.connection.cursor()
        cursor.execute(query)
        episodes_challenges_data = cursor.fetchall()

        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        episode_list = cursor2.fetchall()

        cursor3 = mysql.connection.cursor()
        cursor3.execute(query3)
        challenge_list = cursor3.fetchall()

        return render_template("episodes_challenges.j2", episodes_challenges=episodes_challenges_data, episode_list=episode_list, challenge_list=challenge_list)

    if request.method == "POST":
        if request.form.get("addEpisodeChallenge"):
            episode = request.form["episode"]
            challenge = request.form["challenge"]

            #check for duplicate data
            check_query = "SELECT episode_id, challenge_id FROM Episodes_challenges WHERE episode_id=%s and challenge_id=%s;"
            cursor = mysql.connection.cursor()
            cursor.execute(check_query, (episode, challenge))
            duplicates = cursor.fetchall()

            if not duplicates:
                query = "INSERT INTO Episodes_challenges (episode_id, challenge_id) VALUES ( %s, %s);" %(episode, challenge)
                cursor = mysql.connection.cursor()
                cursor.execute(query)
                mysql.connection.commit()

            return redirect("/Episodes_challenges")

@app.route('/editEpisodeChallenge/<int:id>', methods=["POST", "GET"])
def editEpisodeChallenge(id):
    if request.method == "GET":
        # data to prefill form for selected entry to edit
        query = "SELECT Episodes_challenges.episode_challenge_id AS 'ID', Episodes.title, Challenges.name FROM Episodes INNER JOIN Episodes_challenges ON Episodes.episode_id = Episodes_challenges.episode_id INNER JOIN Challenges ON Challenges.challenge_id = Episodes_challenges.challenge_id WHERE Episodes_challenges.episode_challenge_id = %s;" % (id)
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        data = cursor.fetchall()

        # SELECT for add form drop downs
        query2 = "SELECT episode_id, title FROM Episodes;"
        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        episode_list = cursor2.fetchall()

        query3 = "SELECT challenge_id, name FROM Challenges;"
        cursor3 = mysql.connection.cursor()
        cursor3.execute(query3)
        challenge_list = cursor3.fetchall()
        
        return render_template("editEpisodeChallenge.j2", data=data, episode_list=episode_list, challenge_list=challenge_list)
    
    if request.method == "POST":
        if request.form.get("editEpisodeChallenge"):
            episode_challenge_id = request.form["episode_challenge_id"]
            episode_title = request.form["episode"]
            challenge_name = request.form["challenge"]

            #check for duplicate data
            check_query = "SELECT episode_id, challenge_id FROM Episodes_challenges WHERE episode_id=%s and challenge_id=%s;"
            cursor = mysql.connection.cursor()
            cursor.execute(check_query, (episode_title, challenge_name))
            duplicates = cursor.fetchall()

            if not duplicates:
                query = "UPDATE Episodes_challenges SET episode_id=%s, challenge_id=%s WHERE episode_challenge_id=%s;" % (episode_title, challenge_name, episode_challenge_id)
                cursor = mysql.connection.cursor()
                cursor.execute(query)
                mysql.connection.commit()

            return redirect("/Episodes_challenges")

@app.route('/deleteEpisodeChallenge/<int:id>')
def deleteEpisodeChallenge(id):
    query = "DELETE FROM Episodes_challenges WHERE episode_challenge_id=%s;" % (id)
    cursor = mysql.connection.cursor()
    cursor.execute(query)
    mysql.connection.commit()
    return redirect("/Episodes_challenges")

# Routes for Seasons
@app.route('/Seasons', methods=["POST", "GET"])
def Seasons():
    if request.method == "GET":
        # SELECT for main table
        query = "SELECT title as 'Title', location as 'Location', country as 'Country' FROM Seasons ORDER BY season_id ASC;"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        season_data = cursor.fetchall()
        return render_template("Seasons.j2", seasons=season_data)
    
    if request.method == "POST":
        if request.form.get("addSeason"):
            title = request.form["title"]
            location = request.form["location"]
            country = request.form["country"]

            query = "INSERT INTO Seasons (title, location, country) VALUES (%s, %s, %s);"
            cursor = mysql.connection.cursor()
            cursor.execute(query, (title, location, country))
            mysql.connection.commit()

            return redirect("/Seasons")

# Routes for Contestants
@app.route('/Contestants', methods=["GET", "POST"])
def Contestants():
    if request.method == "GET":
        query = "SELECT Contestants.first_name as 'First Name', Contestants.last_name as 'Last Name', COUNT(Contestant_season_performances.contestant_id) as 'Number of Seasons' FROM Contestants LEFT JOIN Contestant_season_performances ON Contestant_season_performances.contestant_id = Contestants.contestant_id GROUP BY Contestants.first_name, Contestants.last_name;"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        contestant_data = cursor.fetchall()
        return render_template("Contestants.j2", contestants=contestant_data)
    
    if request.method == "POST":
        if request.form.get("addContestant"):
            first_name = request.form["first_name"]
            last_name = request.form["last_name"]

            query = "INSERT INTO Contestants (first_name, last_name) VALUES (%s, %s);"
            cursor = mysql.connection.cursor()
            cursor.execute(query, (first_name, last_name))
            mysql.connection.commit()
            
            return redirect("/Contestants")

# Routes for Episodes        
@app.route('/Episodes', methods=["GET", "POST"])
def Episodes():
    if request.method == "GET":
        # query for main table
        query = "SELECT Episodes.episode_id as 'ID', Episodes.title as 'Title', Seasons.title as 'Season', Episodes.air_date as 'Air Date', Episodes.rating as 'Rating (IMDb)', Episodes.mil_view as 'Viewership (in millions)' FROM Episodes LEFT JOIN Seasons ON Seasons.season_id = Episodes.season_id;"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        episode_data = cursor.fetchall()

        # query for season drop-down
        query2 = "SELECT season_id, title FROM Seasons;"
        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        season_list = cursor2.fetchall()

        return render_template("Episodes.j2", episodes=episode_data, season_list=season_list)
    
    if request.method == "POST":
        if request.form.get("addEpisode"):
            episode_title = request.form["episode"]
            season = request.form["season"]
            air_date = request.form["air_date"]
            rating = request.form["rating"]
            viewership = request.form["viewership"]

            if season == 'NULL':
                query = "INSERT INTO Episodes (title, air_date, rating, mil_view) VALUES (%s, %s, %s, %s);"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (episode_title, air_date, rating, viewership))
                mysql.connection.commit()
            else:
                query = "INSERT INTO Episodes (title, season_id, air_date, rating, mil_view) VALUES (%s, %s, %s, %s, %s);"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (episode_title, season, air_date, rating, viewership))
                mysql.connection.commit()

            return redirect("/Episodes")

@app.route('/editEpisode/<int:id>', methods=["GET", "POST"])
def editEpisode(id):
    if request.method == "GET":
        query = "SELECT episode_id as 'ID', title as 'Title', season_id as 'Season Number', air_date as 'Air Date', rating as 'Rating (IMDb)', mil_view as 'Viewership (in millions)' FROM Episodes WHERE Episodes.episode_id = %s;" %(id)
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        data = cursor.fetchall()

        query2 = "SELECT season_id, title FROM Seasons;"
        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        season_list = cursor2.fetchall()

        return render_template("editEpisode.j2", data=data, season_list=season_list)
    
    if request.method == "POST":
        if request.form.get("editEpisode"):
            episode_id = request.form["episode_id"]
            episode_title = request.form["episode"]
            season = request.form["season"]
            air_date = request.form["air_date"]
            rating = request.form["rating"]
            viewership = request.form["viewership"]

            if season == "NULL":
                query = "UPDATE Episodes SET title = %s, season_id = NULL, air_date = %s, rating = %s, mil_view = %s WHERE episode_id = %s;"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (episode_title, air_date, rating, viewership, episode_id))
                mysql.connection.commit() 
            else:
                query = "UPDATE Episodes SET title = %s, season_id = %s, air_date = %s, rating = %s, mil_view = %s WHERE episode_id = %s;"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (episode_title, season, air_date, rating, viewership, episode_id))
                mysql.connection.commit()
            return redirect("/Episodes")

@app.route('/deleteEpisode/<int:id>')
def deleteEpisode(id):
    query = "DELETE FROM Episodes WHERE episode_id=%s;" %(id)
    cursor = mysql.connection.cursor()
    cursor.execute(query)
    mysql.connection.commit()
    return redirect("/Episodes")

# Routes for Challenges
@app.route('/Challenges', methods=["GET", "POST"])
def Challenges():
    if request.method == "GET":
        query = "SELECT name as 'Name', is_team_challenge as 'Team Challenge?', description as 'Description' FROM Challenges;"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        challenge_data = cursor.fetchall()
        return render_template("Challenges.j2", challenges=challenge_data)
    
    if request.method == "POST":
        if request.form.get("addChallenge"):
            challenge = request.form["name"]
            is_team_challenge = request.form["is_team_challenge"]
            description = request.form["description"]

            query = "INSERT INTO Challenges (name, is_team_challenge, description) VALUES (%s, %s, %s);"
            cursor = mysql.connection.cursor()
            cursor.execute(query, (challenge, is_team_challenge, description))
            mysql.connection.commit()
            return redirect("/Challenges")

# Routes for ContestantSeasonPerformances
@app.route('/ContestantSeasonPerformances', methods=["GET", "POST"])
def ContestantSeasonPerformances():
    if request.method == "GET":
        # query for main table
        query = "SELECT Contestants.first_name as 'First Name', Contestants.last_name 'Last Name', Seasons.title as 'Season Title', Contestant_season_performances.age as 'Age', Contestant_season_performances.on_jury as 'On jury?', Contestant_season_performances.thousands_winning * 1000 as 'Winnings' FROM Contestant_season_performances INNER JOIN Contestants on Contestants.contestant_id = Contestant_season_performances.contestant_id INNER JOIN Seasons on Seasons.season_id = Contestant_season_performances.season_id;"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        csp_data = cursor.fetchall()

        # queries for add form drop-downs
        query2 = "SELECT contestant_id as 'ID', CONCAT(first_name, ' ', last_name) as 'Name' FROM Contestants;"
        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        contestants = cursor2.fetchall()

        query3 = "SELECT season_id, title FROM Seasons;"
        cursor3 = mysql.connection.cursor()
        cursor3.execute(query3)
        seasons = cursor3.fetchall()

        return render_template("ContestantSeasonPerformances.j2", csp_data = csp_data, contestants = contestants, seasons = seasons)
    
    if request.method == "POST":
        if request.form.get("addCSP"):
            contestant = request.form["contestant"]
            season = request.form["season"]
            age = request.form["age"]
            on_jury = request.form["on_jury"]
            winnings = int(request.form["winnings"]) // 1000 # revert value into smaller form for database
            
            #check for duplicate data
            check_query = "SELECT contestant_id, season_id FROM Contestant_season_performances WHERE contestant_id=%s and season_id=%s;"
            cursor = mysql.connection.cursor()
            cursor.execute(check_query, (contestant, season))
            duplicates = cursor.fetchall()

            if not duplicates:
                query = "INSERT INTO Contestant_season_performances (contestant_id, season_id, age, on_jury, thousands_winning) VALUES (%s, %s, %s, %s, %s);"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (contestant, season, age, on_jury, winnings))
                mysql.connection.commit()

            return redirect("/ContestantSeasonPerformances")
        
# Routes for Episodes_contestants
@app.route('/Episodes_contestants', methods=["GET", "POST"])
def Episodes_contestants():
    if request.method == "GET":
        query = "SELECT CONCAT(Contestants.first_name, ' ', Contestants.last_name) AS 'Contestant', Episodes.title AS 'Episode Title' FROM Episodes INNER JOIN Episodes_contestants ON Episodes.episode_id = Episodes_contestants.episode_id INNER JOIN Contestants ON Contestants.contestant_id = Episodes_contestants.contestant_id ORDER by 'Contestant', 'Episode Title';"
        cursor = mysql.connection.cursor()
        cursor.execute(query)
        episode_contestants_data = cursor.fetchall()

        query2 = "SELECT contestant_id, CONCAT(first_name, ' ', last_name) AS 'Name' FROM Contestants;"
        cursor2 = mysql.connection.cursor()
        cursor2.execute(query2)
        contestant_list = cursor2.fetchall()

        query3 = "SELECT episode_id, title FROM Episodes;"
        cursor3 = mysql.connection.cursor()
        cursor3.execute(query3)
        episode_list = cursor3.fetchall()

        return render_template("Episodes_contestants.j2", episode_contestants=episode_contestants_data, contestant_list=contestant_list, episode_list=episode_list)

    if request.method == "POST":
        if request.form.get("addEpisodeContestant"):
            episode = request.form["episode"]
            contestant = request.form["contestant"]
            
            #check for duplicate data
            check_query = "SELECT episode_id, contestant_id FROM Episodes_contestants WHERE episode_id=%s and contestant_id=%s;"
            cursor = mysql.connection.cursor()
            cursor.execute(check_query, (episode, contestant))
            duplicates = cursor.fetchall()

            if not duplicates:
                query = "INSERT INTO Episodes_contestants (contestant_id, episode_id) VALUES (%s, %s);"
                cursor = mysql.connection.cursor()
                cursor.execute(query, (contestant, episode))
                mysql.connection.commit()

            return redirect("/Episodes_contestants")
# Listener

if __name__ == "__main__":
    port = int(os.environ.get('PORT', 3051)) 
    #                                 ^^^^
    #              You can replace this number with any valid port
    
    app.run(port=port, debug=True) 