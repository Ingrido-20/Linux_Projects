#!/bin/bash

#Defining the variables
LOG_DIR="/home/$USER/logs"
BACKUP_DIR="/home/$USER/backups"
TIMESTAMP=$(date +"%Y-%m-%d")

cd $LOG_DIR || exit 1 #Enter the log directory. if not successful exit.

#Print the active logs
echo "Taking a backup snapshot of app.log..."
cp app.log app.log.$TIMESTAMP 

#Empty the log file
echo "Emptying the active log file..."
> app.log #empty the app.log file 

#Compress and zip the backup file
tar -czf $BACKUP_DIR/app.log.$TIMESTAMP.tar.gz app.log.$TIMESTAMP

#Remove the temporary file
rm app.log.$TIMESTAMP

echo "Succes! Log backup completed. "


