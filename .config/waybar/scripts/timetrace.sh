#!/bin/bash

STATUS=$(timetrace status --output json 2>/dev/null)

if [ -z "$STATUS" ]; then
  echo '{"text": "No timer", "tooltip": "Start a timer"}'
  exit 0
fi

PROJECT=$(echo "$STATUS" | jq -r '.project // empty')
CURRENT=$(echo "$STATUS" | jq -r '.trackedTimeCurrent // empty')
TODAY=$(echo "$STATUS" | jq -r '.trackedTimeToday // empty')
BREAK=$(echo "$STATUS" | jq -r '.breakTimeToday // empty')

if [ -z "$PROJECT" ]; then
  echo '{"text": "No timer", "tooltip": "Start a timer"}'
else
  TOOLTIP=$(printf "Project: %s\nCurrent: %s\nToday: %s\nBreak: %s" "$PROJECT" "$CURRENT" "$TODAY" "$BREAK")
  TOOLTIP_ESCAPED=$(echo "$TOOLTIP" | jq -Rs .)
  echo "{\"text\": \"$PROJECT - $CURRENT\", \"tooltip\": $TOOLTIP_ESCAPED}"
fi
