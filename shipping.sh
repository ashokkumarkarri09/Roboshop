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

id roboshop
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
else
    echo "roboshop user already exists"
fi

mkdir -p /app

rm -rf /tmp/shipping.zip
curl -L -o /tmp/shipping.zip https://roboshop-artifacts.s3.amazonaws.com/shipping-v3.zip 
cd /app 

rm -rf /app/*
unzip /tmp/shipping.zip
VALIDATE $? "downloading code"

mvn clean package 
mv target/shipping-1.0.jar shipping.jar 
VALIDATE $? "Installing Dependencies"

cp $SOURCE_DIR/shipping.service /etc/systemd/system/shipping.service
VALIDATE $? "copying code"

systemctl daemon-reload
systemctl enable shipping 
systemctl start shipping
VALIDATE $? "Starting Service"

dnf install mysql -y 
VALIDATE $? "Installing mysql"

mysql -h $MYSQL_HOST -uroot -pRoboShop@1 -e 'use cities'
if [ $? -ne 0 ]; then

    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/schema.sql &>>$LOGS_FILE
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/app-user.sql &>>$LOGS_FILE
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/master-data.sql &>>$LOGS_FILE
    VALIDATE $? "Loaded data into MySQL"
else
    echo -e "data is already loaded ... $Y SKIPPING $N"
fi



