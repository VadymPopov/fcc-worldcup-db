#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE games, teams");

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT W_GOALS O_GOALS
#teams table
do
  # skip header
  if [[ $YEAR != "year" ]]
  then 
    for TEAM in "$WINNER" "$OPPONENT"
    do
      # check if team already exists
      TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM'")

      if [[ -z $TEAM_ID ]] 
      then
        # insert new team
        INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM')")
        if [[ $INSERT_RESULT == "INSERT 0 1" ]]
        then
          echo "Inserted into teams: $TEAM"
        fi
      fi
    done
  fi
done

#games table
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT W_GOALS O_GOALS
do
#skip heaader 
if [[ $YEAR != "year" ]]
  then 
  WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'");
  OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'");
  
  #insert game 
   if [[ -z $WINNER_ID && -z $OPPONENT_ID ]] 
      then
        echo "$WINNER_ID and $OPPONENT_ID does not exist"
      else
       INSERT_RESULT=$($PSQL "INSERT INTO games(year,round,winner_id, winner_goals,opponent_id, opponent_goals) VALUES('$YEAR', '$ROUND', '$WINNER_ID','$W_GOALS','$OPPONENT_ID','$O_GOALS' )")
        if [[ $INSERT_RESULT == "INSERT 0 1" ]]
        then
          echo -e "Inserted into games: $YEAR - $ROUND \n $WINNER $W_GOALS : $OPPONENT $O_GOALS "
        fi
      fi

fi
done