#!/bin/bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
filename="$SCRIPT_DIR/Passwords.kdbx"
timestampfile="$SCRIPT_DIR/timestamp.txt"
logfile="$SCRIPT_DIR/rclone_log.txt"

# time when to check cloud version and file reference
minTime="03:00"
maxTime="03:02"
checkCloudFile="$SCRIPT_DIR/CheckCloud.txt"

function compareModTime {
    # Checks if the cloud version is more recent or not

    cloudFile="remote_gdrive:Passwords.kdbx"

    cloudModTime=$(rclone lsjson -M "$cloudFile" | jq -r '.[0]["ModTime"]')
    localModTime=$(rclone lsjson -M "$filename" | jq -r '.[0]["ModTime"]')

    if [[ $cloudModTime > $localModTime ]]; then
        echo "$cloudFile is newer than $filename. Downloading cloud version..."
        file_path=$(dirname "$filename")
        rclone sync "$cloudFile" "$file_path" --log-file "$logfile" --log-level INFO
    fi
}

# Infinite loop
while true; do
    # Check if the Password file exists, if not download from cloud...
    if [[ ! -f $filename ]]; then
        compareModTime
        continue
    fi

    # Get the last modified timestamp of the file
    lastmodified=$(date -r "$filename" +'%Y-%m-%d %T')

    # Check if the timestamp file exists
    if [[ ! -f $timestampfile ]]; then
        echo "$lastmodified" > "$timestampfile"
        echo "File timestamp recorded. No modification detected."
        continue
    fi

    # Read the previous timestamp from the file
    previous=$(<"$timestampfile")

    # Compare the current and previous timestamps
    if [[ $lastmodified == $previous ]]; then
        echo "No modification detected."
    else
        echo "File has been modified."
        rclone sync "$filename" remote_gdrive: --log-file "$logfile" --log-level INFO
        echo "$lastmodified" > "$timestampfile"
    fi

    # Update the timestamp file with the new timestamp
    echo "$lastmodified" > "$timestampfile"

    sleep 5

    now=$(date +'%T')
    if [[ (( $now > "$minTime" && $now < "$maxTime" )) || -f "$checkCloudFile" ]]; then
        compareModTime
        rm -f "$checkCloudFile"
    fi
done
