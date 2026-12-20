#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER=/var/log/roboshop
LOGS_FILE=$LOGS_FOLDER/$0.log

CHECK_ROOT() {
    if [ $USER_ID -ne 0 ];
    then 
        echo "please execute with root user access"
        exit 1
    fi
}

VALIDATE() {
    if [ $1 -ne 0 ];
    then
        echo "$2 FAILURE"
        exit 1
    else
        echo "$2 SUCCESS"
    fi
}

CHECK_ROOT

dnf install mysql-server -y
VALIDATE $? "Installing mysql"

systemctl enable mysqld
systemctl start mysqld  
VALIDATE $? "Starting mysql"

mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Setting Password"