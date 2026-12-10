#!/usr/bin/env bash

wpctl subscribe | while read -r _; do
    pkill -RTMIN+8 waybar
done
