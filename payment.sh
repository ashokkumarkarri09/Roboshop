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

dnf install python3 gcc python3-devel -y
VALIDATE $? "Installing python"

id roboshop
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    VALIDATE $? "creating system user"
else
    echo "system user exists"
fi

mkdir -p /app

rm -rf /tmp/payment.zip
VALIDATE $? "removing code"

rm -rf /app/*
curl -L -o /tmp/payment.zip https://roboshop-artifacts.s3.amazonaws.com/payment-v3.zip 
cd /app 
unzip /tmp/payment.zip
VALIDATE $? "unzipping code"

pip3 install -r requirements.txt
VALIDATE $? "Installing requirements"

cp $SOURCE_DIR/payment.service /etc/systemd/system/payment.service
VALIDATE $? "Copying code"

systemctl daemon-reload
systemctl enable payment 
systemctl start payment
VALIDATE $? "Enabled and Started payment"