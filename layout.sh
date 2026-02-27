#!/usr/bin/env bash

hyprctl dispatch focusmonitor 2
hyprctl dispatch exec Telegram 
hyprctl dispatch exec spotify
sleep 1
hyprctl dispatch focusmonitor 1
hyprctl dispatch exec google-chrome-stable
hyprctl dispatch exec kitty
sleep 1
hyprctl dispatch focusmonitor 0
hyprctl dispatch exec Discord
