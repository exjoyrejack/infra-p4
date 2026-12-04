#!/bin/bash

URL="http://192.168.100.21/"

while true
do
    CODE=$(curl -s --max-time 3 -o /dev/null \
        -w "%{http_code}" "$URL") || CODE=000

    printf "%s HTTP %s\n" \
        "$(date '+%F %T.%3N')" "$CODE"

    sleep 0.2
done
