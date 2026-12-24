#!/bin/sh
# Builds the stand-in window and tests Borderless Fullscreen on it, on a few
# screen shapes, and with the game's scripts on their own thread.
cd "$(dirname "$0")" || exit 1
W=../work/window
mkdir -p $W
[ -d "/run/user/$(id -u)" ] || mkdir -p "/run/user/$(id -u)"   # Ubuntu's Wine crashes without it
export WINEPREFIX="$(realpath $W)/wine" WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml="
python3 -m ziglang cc -target x86-windows-gnu -O1 -fno-sanitize=all -Wno-everything -o $W/stand_in.exe stand_in.c -lws2_32 -luser32 -lgdi32 || exit 1
[ -d "$WINEPREFIX" ] || xvfb-run -a wineboot -i >/dev/null 2>&1
bad=0
for t in "0 1920x1080" "1 1920x1080" "0 1280x1024" "0 3440x1440" "0 1920x1080 old" "1 1920x1080 old"; do
  set -- $t
  echo "== $2, thread $1 $3"
  timeout 150 xvfb-run -a -s "-screen 0 ${2}x24" ruby -W0 window_test.rb $1 $2 $3 || bad=1
  timeout 10 wineserver -k
done
exit $bad
