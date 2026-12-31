#!/bin/bash

xrdb -merge ~/.Xresources &
# 内屏在不同驱动下可能叫 eDP1 或 eDP-1。
outputs=$(xrandr --query)
panel=$(awk '$2 == "connected" && $1 ~ /^eDP-?[0-9]+$/ {print $1; exit}' <<< "$outputs")
hdmi=$(awk '$2 == "connected" && $1 ~ /^HDMI/ {print $1; exit}' <<< "$outputs")
if [[ -n $panel && -n $hdmi ]]; then
    xrandr --output "$panel" --auto --primary --output "$hdmi" --auto --right-of "$panel"
fi

# 基础环境
picom -b --config ~/.config/picom/picom.conf
fcitx5 -d
"$HOME/Applications/flclash-linux-amd64.AppImage" --silent-launch &

# 随机桌面
while true; do
    feh --bg-max --recursive --randomize ~/Pictures/feh_wallpapers/
    sleep 600
done &

# 其他应用
dwmblocks &
dunst &
xset s 6000 6000
xset dpms 0 0 6000
xss-lock -- slock &

# mpc监听切歌事件
mpc_listener.sh &
