#!/bin/bash

INTERVAL=600
LOG_DIR="./logs"
PID_FILE="/tmp/system_monitor.pid"

mkdir -p "$LOG_DIR"

get_status() {
    if [[ -f "$PID_FILE" ]]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "Скрипт запущен (PID: $PID)"
            exit 0
        else
            rm -f "$PID_FILE"
            echo "Скрипт не запущен."
            exit 1
        fi
    else
        echo "Скрипт не запущен."
        exit 1
    fi
}

monitor_loop() {
    echo $$ > "$PID_FILE"
    while true; do
        DATE=$(date '+%Y-%m-%d')
        TS=$(date '+%Y-%m-%d %H:%M:%S')
        LOG_FILE="${LOG_DIR}/system_report_${DATE}.csv"

        [[ ! -f "$LOG_FILE" ]] && printf "timestamp;all_memory;free_memory;%memory_used;%cpu_used;%disk_used;load_average_1m\n" > "$LOG_FILE"

        MEM_TOTAL=$(sysctl -n hw.memsize)
        MEM_TOTAL=$((MEM_TOTAL/1024/1024))
        MEM_FREE=$(vm_stat | awk '/Pages free/ {free=$3} END {print int(free*4096/1024/1024)}')
        MEM_USED_PCT=$(awk "BEGIN {printf \"%.1f\", ($MEM_TOTAL-$MEM_FREE)/$MEM_TOTAL*100}")

        CPU_USED_PCT=$(top -l 1 | awk -F',' '/CPU usage/ {
            split($2,a," "); 
            sub("%","",a[2]); 
            used=100 - a[2]; 
            printf "%.1f", used
        }')


        DISK_USED_PCT=$(df / | awk 'END{print $5}' | tr -d '%')
        LOAD_AVG=$(uptime | awk -F'load averages: ' '{print $2}' | awk -F', ' '{print $1}')

        printf "%s;%s;%s;%s;%s;%s;%s\n" "$TS" "$MEM_TOTAL" "$MEM_FREE" "$MEM_USED_PCT" "$CPU_USED_PCT" "$DISK_USED_PCT" "$LOAD_AVG" >> "$LOG_FILE"

        sleep "$INTERVAL"
    done
}

start_monitor() {
    if [[ -f "$PID_FILE" ]]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "Скрипт уже запущен (PID: $PID)"
            exit 1
        else
            rm -f "$PID_FILE"
        fi
    fi

    monitor_loop &
    echo $! > "$PID_FILE"
    echo "Мониторинг запущен в фоне (PID: $!)"
}

stop_monitor() {
    if [[ -f "$PID_FILE" ]]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            kill "$PID"
            echo "Мониторинг остановлен (PID: $PID)"
        fi
        rm -f "$PID_FILE"
    else
        echo "Скрипт не запущен."
    fi
}

case "$1" in
    START) start_monitor ;;
    STOP) stop_monitor ;;
    STATUS) get_status ;;
    *) echo "Использование: $0 {START|STOP|STATUS}" ; exit 1 ;;
esac
