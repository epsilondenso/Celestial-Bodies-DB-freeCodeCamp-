#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=periodic_table --tuples-only -c"

QUERY(){
  echo "$($PSQL "$1")"
}

QUERY_NUMBER(){

  QUERY "SELECT symbol, name FROM elements WHERE atomic_number = $1" | 
  while read SYMBOL BAR NAME
  do
    if [[ ! -z $SYMBOL ]]
    then
      QUERY "SELECT atomic_mass, melting_point_celsius, boiling_point_celsius, type_id FROM properties WHERE atomic_number = $1" |
      while read MASS BAR MELT BAR BOIL BAR TYPE_ID
      do
        TYPE=$(QUERY "SELECT type FROM types WHERE type_id=$TYPE_ID")
        echo "The element with atomic number $1 is $NAME ($SYMBOL). It's a$TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
      done
    else
      echo "I could not find that element in the database."
    fi 
  done

}

QUERY_SYMBOL(){

  QUERY "SELECT atomic_number, name FROM elements WHERE symbol = '$1'" | 
  while read NUMBER BAR NAME
  do
    if [[ ! -z $NAME ]]
    then
      QUERY "SELECT atomic_mass, melting_point_celsius, boiling_point_celsius, type_id FROM properties WHERE atomic_number = $NUMBER" |
      while read MASS BAR MELT BAR BOIL BAR TYPE_ID
      do
        TYPE=$(QUERY "SELECT type FROM types WHERE type_id=$TYPE_ID")
        echo "The element with atomic number $NUMBER is $NAME ($1). It's a$TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."

      done
    else
     echo "I could not find that element in the database."
    fi
  done

}

QUERY_NAME(){

  QUERY "SELECT atomic_number, symbol FROM elements WHERE name = '$1'" | 
  while read NUMBER BAR SYMBOL
  do
    if [[ ! -z $NUMBER ]]
    then
      QUERY "SELECT atomic_mass, melting_point_celsius, boiling_point_celsius, type_id FROM properties WHERE atomic_number = $NUMBER" |
      while read MASS BAR MELT BAR BOIL BAR TYPE_ID
      do
        TYPE=$(QUERY "SELECT type FROM types WHERE type_id=$TYPE_ID")
        echo "The element with atomic number $NUMBER is $1 ($SYMBOL). It's a$TYPE, with a mass of $MASS amu. $1 has a melting point of $MELT celsius and a boiling point of $BOIL celsius."

      done
    else
     echo "I could not find that element in the database."
    fi
  done

}

TYPE_ARGUMENT(){
  if [[ $1 =~ ^[1-9][0-9]{0,2}$ ]]
  then
    echo "TNUMBER"
  elif [[ $1 =~ ^[A-Z][a-z]$ || $1 =~ ^[A-Z]$ ]] 
  then
    echo "TSYMBOL"
  elif [[ $1 =~ ^[A-Z][a-z]*$ ]]
  then
    echo "TNAME"
  fi
}

if [[ ! $1 ]]
then
  echo "Please provide an element as an argument."
else
  ARGUMENT_TYPE=$(TYPE_ARGUMENT "$1")

  case "$ARGUMENT_TYPE" in
    TNUMBER) 
      QUERY_NUMBER "$1";;
    TSYMBOL)
      QUERY_SYMBOL "$1";;
    TNAME)
      QUERY_NAME "$1";;
    *)
      echo "I could not find that element in the database.";;
  esac
fi
