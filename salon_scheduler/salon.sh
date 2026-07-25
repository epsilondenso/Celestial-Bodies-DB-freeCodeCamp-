#! /bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

#Function to query the salon db
QUERY(){
  echo "$($PSQL "$1")"
}

SERVICES_MENU(){
  
  if [[ $1 ]]
  then
    echo $1
  fi

  echo -e "These are the available services:\n"

  echo -e "$(QUERY "SELECT * FROM services")" | 
  while read SERVICE_ID BAR SERVICE_NAME
  do
    echo -e "$SERVICE_ID) $SERVICE_NAME"
  done

  echo -e "\nSelect a service by entering it's number"
  read SERVICE_ID_SELECTED

  SERVICE_NAME=$(QUERY "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  
  if [[ -z $SERVICE_NAME ]]
  then
    SERVICES_MENU "Please input a valid service number"
  fi
}

echo -e "\n~~ Welcome to our salon! ~~\n"
SERVICES_MENU
SERVICE=$(QUERY "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
#Get customer's data or register them
echo -e "Please enter your phone number to register the appointment\nExample: 556-784-5620"
read CUSTOMER_PHONE

CUSTOMER_NAME=$(QUERY "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

if [[ -z $CUSTOMER_NAME ]]
then
  echo -e "Seems like you are a new client!\nPlease enter your first name as the las step."
  read CUSTOMER_NAME
  INSERT_NEW_CUSTOMER_RESULT=$(QUERY "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
fi

CUSTOMER_ID=$(QUERY "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

#Insert appointment
echo -e "What time do you want your $SERVICE?\nExample: 13:45"
read SERVICE_TIME

INSERT_APPOINTMENT_RESULT=$(QUERY "INSERT INTO appointments(time, customer_id, service_id) VALUES ('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED)")
if [[ $INSERT_APPOINTMENT_RESULT = "INSERT 0 1" ]]
then
  echo I have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME.
fi