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
    if [ $1 -ne 0 ];
    then
        echo "$2 FAILURE"
        exit 1
    else
        echo "$2 SUCCESS"
    fi
}

CHECK_ROOT

dnf module disable redis -y &>>$LOGS_FILE
dnf module enable redis:7 -y &>>$LOGS_FILE
VALIDATE $? "Enabling Redis"

dnf install redis -y &>>$LOGS_FILE
VALIDATE $? "Installing Redis"

sed -i '/s/127.0.0.1/0.0.0.0/g' /etc/redis/redis.conf &>>$LOGS_FILE
sed -i '/protected-mode/ c protected-mode no' /etc/redis/redis.conf &>>$LOGS_FILE

systemctl enable redis &>>$LOGS_FILE
systemctl start redis &>>$LOGS_FILE
VALIDATE $? "Starting Redis"

