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

dnf module disable nginx -y &>>$LOGS_FILE
dnf module enable nginx:1.24 -y &>>$LOGS_FILE
dnf install nginx -y &>>$LOGS_FILE
VALIDATE $? "Installing nginx" 

systemctl enable nginx &>>$LOGS_FILE
systemctl start nginx &>>$LOGS_FILE 
VALIDATE $? "Starting nginx"

rm -rf /usr/share/nginx/html/* &>>$LOGS_FILE
VALIDATE $? "Removing existing code"

curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip &>>$LOGS_FILE
cd /usr/share/nginx/html 
unzip /tmp/frontend.zip &>>$LOGS_FILE
VALIDATE $? "Downloading Comifuration"

cp $SOURCE_DIR/nginx.conf /etc/nginx/nginx.conf &>>$LOGS_FILE
VALIDATE $? "Copying Conifguration"

systemctl restart nginx &>>$LOGS_FILE
VALIDATE $? "Restarting nginx"

