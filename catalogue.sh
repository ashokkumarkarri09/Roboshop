#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER=/var/log/roboshop
LOGS_FILE=$LOGS_FOLDER/$0.log
SOURCE_DIR=$PWD

CHECK_ROOT() {
    if [ $USER_ID -ne 0 ];
    then
        echo "require root access"
        exit 1
    fi
}

VALIDATE() {
    if [ $1 -ne 0 ];
    then
        echo "$2 Failure"
        exit 1
    else 
        echo "$2 Success"
    fi
}

CHECK_ROOT

dnf install nodejs -y
VALIDATE $? "Installing NodeJs"

id roboshop
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    VALIDATE $? "Adding user"
else 
    echo "roboshop already exists"
fi

mkdir -p /app
VALIDATE $? "Creating Directory"

rm -rf /tmp/catalogue.zip

curl -o /tmp/catalogue.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip 
cd /app 

rm -rf /app/*
unzip /tmp/catalogue.zip
VALIDATE $? "Unzip the app config file"

npm install 
VALIDATE $? "Installing Dependencies"

cp $SOURCE_DIR/catalogue.service /etc/systemd/system/catalogue.service
VALIDATE $? "Copying Service Conifguration"

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable catalogue 
systemctl start catalogue
VALIDATE $? "Starting Catalogue"

cp $SOURCE_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongosh -y

INDEX=$(mongosh --host $MONGODB_HOST --quiet  --eval 'db.getMongo().getDBNames().indexOf("catalogue")')

if [ $INDEX -le 0 ]; then
    mongosh --host $MONGODB_HOST </app/db/master-data.js
    VALIDATE $? "Loading products"
else
    echo -e "Products already loaded ... $Y SKIPPING $N"
fi

systemctl restart catalogue
VALIDATE $? "Restarting catalogue"



