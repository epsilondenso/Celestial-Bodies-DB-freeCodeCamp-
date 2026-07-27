#!/bin/bash

PSQL="psql --username=postgres --dbname=periodic_table -t --no-align -c"

QUERY(){
  echo "$($PSQL "$1")"
}

for ((i=1; i<11; i++))
do
  TYPE=$(QUERY "SELECT type FROM properties WHERE atomic_number=$i")

  case "$TYPE" in
    metal) 
      TYPE_ID=1;;
   metalloid)
     TYPE_ID=2;;
    nonmetal) 
      TYPE_ID=3;;
    *) 
      echo -e "Typo inválido";;
  esac
  QUERY "UPDATE properties SET type_id=$TYPE_ID WHERE type='$TYPE'"
done