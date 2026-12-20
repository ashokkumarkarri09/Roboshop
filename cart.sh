#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER=/var/log/roboshop
LOGS_FILE=$LOGS_FOLDER/$0.log
SOURCE_DIR=$PWD
CHECK_ROOT() {
    if [ $USER_ID -ne 0 ]; then
        echo "require root access"
        exit 1
    fi
}

VALIDATE() {
    if [ $1 -ne 0 ]; then
        echo "$2 is failure"
    else 
        echo "$2 is success"
    fi
}

CHECK_ROOT

dnf module disable nodejs -y &>>$LOGS_FILE
dnf module enable nodejs:20 -y &>>$LOGS_FILE
VALIDATE $? "Enabling Nodejs"

dnf install nodejs -y &>>$LOGS_FILE
VALIDATE $? "Installing Nodejs"

id roboshop
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
else
    echo "id already exists"
fi

mkdir -p /app &>>$LOGS_FILE

rm -rf /tmp/cart.zip/* &>>$LOGS_FILE
curl -L -o /tmp/cart.zip https://roboshop-artifacts.s3.amazonaws.com/cart-v3.zip &>>$LOGS_FILE

rm -rf /app/* &>>$LOGS_FILE
cd /app 
unzip /tmp/cart.zip &>>$LOGS_FILE
VALIDATE $? "Downloading Code"

npm install &>>$LOGS_FILE
VALIDATE $? "Installing Dependecies"

cp $SOURCE_DIR/cart.service /etc/systemd/system/cart.service &>>$LOGS_FILE
VALIDATE $? "copying code"

systemctl daemon-reload &>>$LOGS_FILE
systemctl enable cart &>>$LOGS_FILE
systemctl start cart &>>$LOGS_FILE
VALIDATE $? "Starting cart"


