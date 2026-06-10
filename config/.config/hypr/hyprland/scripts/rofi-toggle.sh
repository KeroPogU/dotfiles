#!/bin/sh
if pgrep -x rofi > /dev/null; then
    pkill rofi
else
    rofi -show drun -show-icons
fi
