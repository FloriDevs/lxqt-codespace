#!/bin/sh
# Startet VNC-Server, LXQt und noVNC (nur auf localhost; Codespaces leitet privat weiter)
export DISPLAY=:1
if ! pgrep -x Xtigervnc >/dev/null; then
  rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
  setsid Xtigervnc :1 -geometry 1600x900 -depth 24 -localhost yes \
    -SecurityTypes None >/tmp/vnc.log 2>&1 &
  sleep 2
  setsid dbus-launch --exit-with-session startlxqt >/tmp/lxqt.log 2>&1 &
fi
if ! pgrep -f "websockify.*6080" >/dev/null; then
  # Startseite verbindet automatisch
  echo '<meta http-equiv="refresh" content="0;url=vnc.html?autoconnect=1&resize=remote">' \
    | sudo tee /usr/share/novnc/index.html >/dev/null
  setsid websockify --web=/usr/share/novnc 127.0.0.1:6080 127.0.0.1:5901 >/tmp/novnc.log 2>&1 &
fi
