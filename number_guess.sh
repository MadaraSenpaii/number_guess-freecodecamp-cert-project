#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
MIN=1
MAX=1000
SECRET=$(( RANDOM % (MAX - MIN + 1) + MIN ))
echo "Enter your username:"
read USER_NAME
USER_ID=$($PSQL "SELECT user_id FROM users WHERE user_name = '$USER_NAME'")
if [[ -z $USER_ID ]]
then
echo "Welcome, $USER_NAME! It looks like this is your first time here."
INSERT_USER_NAME=$($PSQL "INSERT INTO users(user_name) VALUES('$USER_NAME');")
USER_ID=$($PSQL "SELECT user_id FROM users WHERE user_name = '$USER_NAME'")
else
GAMES_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE user_id = $USER_ID")
BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id = $USER_ID")
echo "Welcome back, $USER_NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
echo "Guess the secret number between 1 and 1000:"
GUESSES=0
read GUESS
((GUESSES++))

while [[ $SECRET != $GUESS ]]
do
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $SECRET ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $SECRET ]]
  then
    echo "It's higher than that, guess again:"
  fi
  read GUESS
  ((GUESSES++))
done
echo "You guessed it in $GUESSES tries. The secret number was $SECRET. Nice job!"
INSERT_INTO_GAMES=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $GUESSES)")
