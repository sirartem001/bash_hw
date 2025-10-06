#!/usr/bin/env bash

REPO_URL="$1"
BRANCH1="$2"
BRANCH2="$3"
REPORT_FILE="diff_report_${BRANCH1}_vs_${BRANCH2}.txt"

START_DIR=$(pwd)

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

git clone --quiet --no-checkout "$REPO_URL" "$TMP_DIR" >/dev/null 2>&1
cd "$TMP_DIR" || exit 1

git fetch --quiet origin "$BRANCH1" "$BRANCH2"

DIFF_OUTPUT=$(git diff --name-status origin/"$BRANCH1" origin/"$BRANCH2")

ADDED=$(echo "$DIFF_OUTPUT" | grep -c "^A" || true)
DELETED=$(echo "$DIFF_OUTPUT" | grep -c "^D" || true)
MODIFIED=$(echo "$DIFF_OUTPUT" | grep -c "^M" || true)
TOTAL=$((ADDED + DELETED + MODIFIED))

REPORT_CONTENT=$(cat <<EOF
Отчет о различиях между ветками
================================
Репозиторий: $REPO_URL
Ветка 1: $BRANCH1
Ветка 2: $BRANCH2
Дата генерации: $(date '+%Y-%m-%d %H:%M:%S')
================================

СПИСОК ИЗМЕНЕННЫХ ФАЙЛОВ:
$DIFF_OUTPUT

СТАТИСТИКА:
Всего измененных файлов: $TOTAL
Добавлено (A): $ADDED
Удалено (D): $DELETED
Изменено (M): $MODIFIED
EOF
)

echo "$REPORT_CONTENT" > "$START_DIR/$REPORT_FILE"


cd "$START_DIR" || exit 1
