#!/usr/bin/env bash

# Query first so a failed AeroSpace connection never clears the buttons.
workspaces="$(aerospace list-workspaces --monitor all)" || exit 1
existing="$(sketchybar --query bar | /usr/bin/python3 -c '
import json, sys
for item in json.load(sys.stdin)["items"]:
    if item.startswith("space."):
        print(item[6:])
')" || exit 1

contains_line() {
    printf '%s\n' "$1" | /usr/bin/grep -Fxq -- "$2"
}

plugin_dir="$(cd "$(dirname "$0")" && pwd)"
args=()
numbered=()
named=()

while IFS= read -r sid; do
    [ -n "$sid" ] || continue
    case "$sid" in
        *[!0-9]*) named+=("space.$sid"); active_color=0xffc4b5fd ;;
        *) numbered+=("space.$sid"); active_color=0xffdbeafe ;;
    esac
    if ! contains_line "$existing" "$sid"; then
        if [ -z "${focused_workspace:-}" ]; then
            focused_workspace="$(aerospace list-workspaces --focused)" || exit 1
        fi
        background=off
        highlight=off
        if [ "$sid" = "$focused_workspace" ]; then
            background=on
            highlight=on
        fi
        printf -v click_script 'aerospace workspace %q' "$sid"
        printf -v highlight_script '%q %q' "$plugin_dir/aerospace.sh" "$sid"
        args+=(--add item "space.$sid" left
            --subscribe "space.$sid" aerospace_workspace_change
            --set "space.$sid"
            padding_left=2
            padding_right=2
            "background.color=$active_color"
            background.corner_radius=10
            background.height=20
            "background.drawing=$background"
            icon.drawing=off
            label="$sid"
            label.font="Hack Nerd Font:Bold:13.0"
            label.color=0xffb8c0d0
            label.highlight_color=0xff161925
            "label.highlight=$highlight"
            "click_script=$click_script"
            "script=$highlight_script")
    fi
done <<< "$workspaces"

while IFS= read -r sid; do
    [ -n "$sid" ] || continue
    if ! contains_line "$workspaces" "$sid"; then
        args+=(--remove "space.$sid")
    fi
done <<< "$existing"

add_group() {
    local group="$1" caption="$2" fill="$3" border="$4" accent="$5"
    shift 5
    [ "$#" -gt 0 ] || return 0
    local heading="workspace_heading.$group"
    local bracket="workspace_group.$group"

    order+=("$heading" "$@")
    args+=(--add item "$heading" left
        --set "$heading"
        icon.drawing=off "label=$caption"
        label.font="Hack Nerd Font:Bold:10.0" "label.color=$accent"
        padding_left=1 padding_right=3 label.padding_left=9 label.padding_right=4
        --add bracket "$bracket" "$heading" "$@"
        --set "$bracket" background.drawing=on background.height=27
        background.corner_radius=13 background.border_width=1
        "background.color=$fill" "background.border_color=$border")
}

if [ "${#args[@]}" -gt 0 ]; then
    args+=(--remove '/^workspace_(heading|group)\./' --remove '/^workspace_gap$/')
    order=()
    add_group numbered DESKS 0xcc1e2636 0x70546b89 0xff9cb6d5 "${numbered[@]}"
    if [ "${#numbered[@]}" -gt 0 ] && [ "${#named[@]}" -gt 0 ]; then
        args+=(--add item workspace_gap left --set workspace_gap
            width=9 padding_left=0 padding_right=0 icon.drawing=off label.drawing=off)
        order+=(workspace_gap)
    fi
    add_group named APPS 0xcc282139 0x706f5a91 0xffbaa8e3 "${named[@]}"
    if [ "${#order[@]}" -gt 0 ]; then
        args+=(--reorder "${order[@]}")
    fi
    sketchybar "${args[@]}"
fi
