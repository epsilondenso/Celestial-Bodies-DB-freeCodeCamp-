#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=number_guess --tuples-only -t -c"

QUERY(){
  echo $($PSQL "$1")
}

WELCOME(){
  echo "Enter your username:"
  read USERNAME
  USER_ID=$(QUERY "SELECT user_id FROM users WHERE username='$USERNAME'")
  if [[ -z $USER_ID ]]
  then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    INSERT_USER_RESULT=$(QUERY "INSERT INTO users(username) VALUES('$USERNAME')")
    GAMES_PLAYED=0
    BEST_GAME=0
  else
    GAMES_PLAYED=$(QUERY "SELECT games_played FROM users WHERE username='$USERNAME'") #| sed 's/^ *//'
    if [[ -z $GAMES_PLAYED ]]
    then
      GAMES_PLAYED=0
    fi
    BEST_GAME=$(QUERY "SELECT best_game FROM users WHERE username='$USERNAME'") #| sed 's/^ *//'
    if [[ -z $BEST_GAME ]]
    then
      BEST_GAME=0
    fi
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
}

NOT_AN_INTEGER(){
  
  GUESS=$1
  while [[ ! $GUESS =~ ^[0-9]+$ ]]
    do
      echo "That is not an integer, guess again:"
      read GUESS
  done
  #echo $GUESS

}

ASK_FOR_NUMBER(){

  echo "Guess the secret number between 1 and 1000:"
  read GUESS
  NOT_AN_INTEGER "$GUESS"
  #echo $GUESS
}

SECRET_NUMBER=$(( $RANDOM % 1000 ))

WELCOME
ASK_FOR_NUMBER

ATTEMPTS=1

until [[ $GUESS == $SECRET_NUMBER ]]
  do 
    if [[ $GUESS -lt $SECRET_NUMBER ]]
      then
        ATTEMPTS=$((ATTEMPTS + 1))
        echo "It's higher than that, guess again:"
        read GUESS
        NOT_AN_INTEGER "$GUESS"
    fi

    if [[ $GUESS -gt $SECRET_NUMBER ]]
      then
        ATTEMPTS=$((ATTEMPTS + 1))
        echo "It's lower than that, guess again:"
        read GUESS
        NOT_AN_INTEGER "$GUESS"
    fi

done
echo "You guessed it in $ATTEMPTS tries. The secret number was $SECRET_NUMBER. Nice job!"
NEW_GAMES_PLAYED=$(($GAMES_PLAYED + 1))
UPDATE_GAMES_RESULT=$(QUERY "UPDATE users SET games_played=$NEW_GAMES_PLAYED WHERE username='$USERNAME'")
if [[ $ATTEMPTS -lt $BEST_GAME || $BEST_GAME == 0 ]]
then
  UPDATE_BEST_RESULT=$(QUERY "UPDATE users SET best_game=$ATTEMPTS WHERE username='$USERNAME'")
fi
