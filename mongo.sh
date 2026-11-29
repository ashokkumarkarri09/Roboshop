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

cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "copying file"

dnf install mongodb-org -y 
VALIDATE $? "Installing mongodb"

systemctl enable mongod 
VALIDATE $? "Enabling mongodb"

systemctl start mongod 
VALIDATE $? "Starting mongodb"

sed -i '/s/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "opened traffic on 0.0.0.0"

systemctl restart mongod
VALIDATE $? "Restarting mongodb"