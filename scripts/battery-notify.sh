#!/usr/bin/env bash
# Battery notifications (full / low / critical). Runs as a single instance
# instead of waybar's battery "events", which fire once per bar and again
# every time waybar restarts (e.g. when a dock is plugged in).

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/battery-notify.lock"
flock -n 9 || exit 0

bat=/sys/class/power_supply/BAT0
[[ -d $bat ]] || exit 0

level() {
	local cap status
	cap=$(<"$bat/capacity")
	status=$(<"$bat/status")
	if [[ $status == Discharging ]]; then
		if   (( cap <= 15 )); then echo critical
		elif (( cap <= 25 )); then echo low
		else echo ok
		fi
	elif (( cap >= 100 )) || [[ $status == Full ]]; then
		echo full
	else
		echo charging
	fi
}

# Start from the current level so launching doesn't immediately notify.
last=$(level)

while sleep 10; do
	now=$(level)
	[[ $now == "$last" ]] && continue
	case $now in
		full)     notify-send 'Battery Full (100%)' -i battery-100-charged ;;
		low)      [[ $last != critical ]] && notify-send 'Battery Low (25%)' -u critical -i battery-020 ;;
		critical) notify-send 'Battery Critical (15%)' -u critical -i battery-010 ;;
	esac
	last=$now
done
