#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# enter username
ENTER_USERNAME() {
  echo "Enter your username:"
  read USERNAME

  while [[ -z $USERNAME  ]]
  do
    echo "Enter your username:"
    read USERNAME
    
  done

  RETURNING_USER=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")
  if [[ -z $RETURNING_USER ]]
  then
    INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
    
    echo "Welcome, $USERNAME! It looks like this is your first time here."
  else
    USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
    USERNAME_QUERY=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")

    GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games INNER JOIN users USING(user_id) WHERE username='$USERNAME'")
    BEST_GAME=$($PSQL "SELECT MIN(number_of_guesses) FROM games INNER JOIN users USING(user_id) WHERE username='$USERNAME'")
    
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi

  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  if [[ -z $USER_ID ]]
  then
    echo "error"
  else
    PLAY_GAME $USER_ID
  fi
}

PLAY_GAME() {

  echo "Guess the secret number between 1 and 1000:"
  read GUESS_NUMBER
  NUMBER_OF_GUESSES=1
  
  while [[ $GUESS_NUMBER -ne $SECRET_NUMBER ]]
  do
  
    if [[ $GUESS_NUMBER =~ ^[0-9]+$ ]]
    then
      # check guess number less than secret number
      if (( $GUESS_NUMBER < $SECRET_NUMBER ))
      then
        echo "It's higher than that, guess again:"
      # check guess number great than secret number
      else
        echo "It's lower than that, guess again:"
      fi

      read GUESS_NUMBER
      NUMBER_OF_GUESSES=$(( NUMBER_OF_GUESSES + 1 ))

    else
      echo "That is not an integer, guess again:"
      read GUESS_NUMBER
      NUMBER_OF_GUESSES=$(( NUMBER_OF_GUESSES + 1 ))

    fi
      
  done
  INSERTED_GAME=$($PSQL "INSERT INTO games(number_of_guesses, user_id) VALUES($NUMBER_OF_GUESSES, $1)")
  
  echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
}

ENTER_USERNAME
