#!/bin/bash

output=$(solaar show "G502" 2>/dev/null)

if [ $? -ne 0 ]; then
  echo '{"text": "", "class": "offline", "tooltip": "G502 not connected"}'
  exit 0
fi

battery_line=$(echo "$output" | grep -i "Battery:" | tail -1)

if [ -z "$battery_line" ]; then
  echo '{"text": "", "class": "offline", "tooltip": "No battery info"}'
  exit 0
fi

percentage=$(echo "$battery_line" | grep -oP '\d+(?=%)')
status=$(echo "$battery_line" | grep -oP 'BatteryStatus\.\K\w+')

case "$status" in
  CHARGING|RECHARGING)
    circle="charging"
    icon="🔌"
    ;;
  FULL|100%)
    circle="full"
    icon="⚡"
    ;;
  DISCHARGING)
    circle="discharging"
    icon=""
    ;;
  NOT_CHARGING)
    circle="not_charging"
    icon="🔌"
    ;;
  *)
    circle="discharging"
    icon=""
    ;;
esac

tooltip="G502: ${percentage}% - ${status}"

echo "{\"text\": \"● ${percentage}%\", \"class\": \"${circle}\", \"tooltip\": \"${tooltip}\"}"
