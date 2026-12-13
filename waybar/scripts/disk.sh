#!/usr/bin/env bash
# Waybar disk module: shows usage of the root partition, with every
# mounted real filesystem listed in the tooltip.

primary="${1:-/}"

read -r pct used size < <(df -h --output=pcent,used,size "$primary" | tail -n1 | tr -d '%')

if   (( pct >= 90 )); then class=critical
elif (( pct >= 75 )); then class=warning
else class=normal
fi

tooltip="<b>Disk Usage</b>"$'\n'
tooltip+=$(df -h --output=target,used,size,pcent,fstype \
	-x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs -x ramfs \
	| tail -n +2 | sort -u -k1,1 \
	| awk '{ printf "%-14s %6s / %-6s %5s  %s\n", $1, $2, $3, $4, $5 }')
tooltip+=$'\n\n'"<i>Click: Open disk usage (ncdu)</i>"

jq -cn --arg text "󰋊 ${pct}%" --arg tooltip "$tooltip" \
	--arg class "$class" --argjson percentage "$pct" \
	'{text: $text, tooltip: $tooltip, class: $class, percentage: $percentage}'
