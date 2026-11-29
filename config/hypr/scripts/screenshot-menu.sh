#!/bin/bash

SCREENSHOT_DIR="$HOME/Pictures/Screenshots"

mkdir -p "$SCREENSHOT_DIR"

FUZZEL="fuzzel --config=$HOME/.config/fuzzel/screenshot.ini --dmenu"

type=$(printf "󰩭  Area\n󰖲  Window\n󰍹  Full Screen\n󰍹  Current Monitor" | \
    $FUZZEL --prompt="Capture  ")

[ -z "$type" ] && exit 0

action=$(printf "󰆏  Copy\n󰉍  Save\n󰆏 󰉍  Copy + Save" | \
    $FUZZEL --prompt="Action  ")

[ -z "$action" ] && exit 0

filename="$SCREENSHOT_DIR/$(date '+%Y-%m-%d_%H-%M-%S').png"

case "$type" in
    "󰩭  Area")
        target="area"
        ;;

    "󰖲  Window")
        target="active"
        ;;

    "󰍹  Full Screen"|"󰍹  Current Monitor")
        target="output"
        ;;

esac

# Give the compositor time to finish closing fuzzel
sleep 0.15

case "$action" in
    "󰆏  Copy")
        grimblast copy "$target"
        ;;

    "󰉍  Save")
        grimblast save "$target" "$filename"
        ;;

    "󰆏 󰉍  Copy + Save")
        grimblast copysave "$target" "$filename"
        ;;

esac