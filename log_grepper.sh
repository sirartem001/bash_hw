#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Использование: $0 <лог-файл> <ключевое слово>"
    exit 1
fi

LOG_FILE="$1"
KEYWORD="$2"
OUTPUT_FILE="$KEYWORD _found.txt"

if [ ! -f "$LOG_FILE" ]; then
    echo "Файл $LOG_FILE не найден!"
    exit 1
fi

grep "$KEYWORD" "$LOG_FILE" > "$OUTPUT_FILE"

COUNT=$(wc -l < "$OUTPUT_FILE")

echo "Найдено строк с ключевым словом '$KEYWORD': $COUNT"
echo "Строки сохранены в файл: $OUTPUT_FILE"
