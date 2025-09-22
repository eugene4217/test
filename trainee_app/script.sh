#!/bin/bash
if [ "$USER" == ! 'root' ]; then
 exit 1
fi

SERVICE_NAME="script.service"
VAR_LOG="/var/log/monitoring.log"
URL="https://test.com/monitoring/test/api"
LAST_PID=$(systemctl show -p MainPID "$SERVICE_NAME" | cut -d= -f2)

if [ ! -e "$VAR_LOG" ]; then
 touch "$VAR_LOG"
 chmod 644 "$VAR_LOG"
fi

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    CURRENT_PID=$(systemctl show -p MainPID "$SERVICE_NAME" | cut -d= -f2)
    
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        if ! curl -sSf --max-time 5 -o /dev/null "$URL"; then
            http_code=$?
            echo "$TIMESTAMP - ERROR: Сервер недоступен | URL: $URL | Код: $http_code" >> "$VAR_LOG"
        fi

        if [ "$CURRENT_PID" -ne "$LAST_PID" ] && [ "$CURRENT_PID" -ne 0 ]; then
            echo "$TIMESTAMP - INFO: Перезапуск службы | Старый PID: $LAST_PID | Новый PID: $CURRENT_PID" >> "$VAR_LOG"
            LAST_PID="$CURRENT_PID"
        fi
    else
        echo "$TIMESTAMP - WARNING: Служба неактивна" >> "$VAR_LOG"
        LAST_PID=0
    fi

    sleep 1
done


