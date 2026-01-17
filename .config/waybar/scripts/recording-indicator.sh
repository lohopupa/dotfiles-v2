#!/bin/bash

# Check if any PipeWire stream is capturing screen
if pw-dump | jq -e '.[] | select(.info.props."media.class" == "Stream/Input/Video")' > /dev/null 2>&1; then
    echo '{"text": "󰻃", "class": "recording", "tooltip": "Screen recording active"}'
else
    echo '{"text": "", "class": "idle", "tooltip": ""}'
fi
