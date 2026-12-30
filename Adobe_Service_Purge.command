#!/bin/bash
# Adobe Service Purge for macOS

LABEL="com.r1uw.adobeservicepurge"
DIR="$HOME/Library/Application Support/AdobeServicePurge"
APP="$DIR/purge.sh"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

G=$'\033[92m'; R=$'\033[91m'; Y=$'\033[93m'; M=$'\033[95m'; D=$'\033[90m'; N=$'\033[0m'

# Format: "name|pattern matched against the full command line"
SAFE=(
  "Creative Cloud|Creative Cloud\.app/Contents/MacOS/Creative Cloud"
  "Creative Cloud Helper|/Creative Cloud Helper"
  "Adobe CEF Helper|/Adobe CEF Helper"
  "CCXProcess|/CCXProcess\.app/"
  "CCLibrary|/CCLibrary\.app/"
  "Core Sync|/Core Sync\.app/"
  "AdobeNotificationClient|/AdobeNotificationClient"
)
FULL=(
  "Adobe Desktop Service|/Adobe Desktop Service"
  "AdobeIPCBroker|/AdobeIPCBroker"
  "CEPHtmlEngine|/CEPHtmlEngine"
  "AdobeCRDaemon|/AdobeCRDaemon"
)
APPS=("Photoshop" "After Effects" "Premiere" "Illustrator" "InDesign" "Media Encoder" "Lightroom" "Audition" "Animate" "Acrobat")

running() { pgrep -u "$(id -u)" -f "$1" >/dev/null 2>&1; }

purge_one() {
  local name="${1%%|*}" pattern="${1#*|}"
  if ! running "$pattern"; then
    echo "  ${D}[NOT RUNNING]  $name${N}"; SKIPPED=$((SKIPPED+1)); return
  fi
  pkill -u "$(id -u)" -f "$pattern" 2>/dev/null
  sleep 1
  if running "$pattern"; then
    pkill -9 -u "$(id -u)" -f "$pattern" 2>/dev/null
    sleep 1
  fi
  if running "$pattern"; then
    echo "  ${R}[FAILED]${N}       $name"; FAILED=$((FAILED+1))
  else
    echo "  ${G}[CLOSED]${N}       $name"; CLOSED=$((CLOSED+1))
  fi
}

purge_list() { local item; for item in "$@"; do purge_one "$item"; done; }

watch() {
  local seen="|" now app new
  CLOSED=0; SKIPPED=0; FAILED=0
  while true; do
    now="|"; new=""
    for app in "${APPS[@]}"; do
      if running "Adobe $app[^/]*\.app/Contents/MacOS/"; then
        now="$now$app|"
        [[ "$seen" == *"|$app|"* ]] || new=1
      fi
    done
    seen="$now"
    if [ -n "$new" ]; then
      sleep 30
      purge_list "${SAFE[@]}" >/dev/null
    fi
    sleep 5
  done
}

enable_auto() {
  mkdir -p "$DIR" "$HOME/Library/LaunchAgents"
  [ "$0" -ef "$APP" ] || cp "$0" "$APP"
  cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$APP</string><string>--watch</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict>
</plist>
PL
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
  if launchctl bootstrap "gui/$(id -u)" "$PLIST"; then
    echo "${G}Automation enabled.${N}"
  else
    rm -f "$PLIST"
    echo "${R}Could not enable automation.${N}"
  fi
}

disable_auto() {
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
  rm -f "$PLIST"
  rm -rf "$DIR"
  echo "Automation disabled."
}

pause() { echo; read -r -p "Press Enter to continue..." _ || exit 0; }

[ "$1" = "--watch" ] && watch

while true; do
  clear
  if [ -f "$PLIST" ]; then STATE="${G}ON${N}"; TOGGLE="Disable"; else STATE="${R}OFF${N}"; TOGGLE="Enable"; fi
  echo
  echo "${M}---------------- Adobe Service Purge ----------------${N}"
  echo
  echo "  Automation: $STATE"
  echo
  echo "  [1] Purge now"
  echo "  [2] $TOGGLE automation"
  echo "  [3] About"
  echo "  [4] Exit"
  echo
  read -r -p "Choose an option (1-4): " choice || exit 0
  case "$choice" in
    1)
      clear
      echo "${Y}Save your work and close your Adobe apps first.${N}"
      read -r -p "Continue? (y/N): " ok
      [[ "$ok" == [Yy] ]] || continue
      echo
      CLOSED=0; SKIPPED=0; FAILED=0
      purge_list "${SAFE[@]}" "${FULL[@]}"
      echo
      echo "Done.  ${G}Closed: $CLOSED${N}   ${D}Not running: $SKIPPED${N}   ${R}Failed: $FAILED${N}"
      pause ;;
    2) clear; if [ -f "$PLIST" ]; then disable_auto; else enable_auto; fi; pause ;;
    3)
      clear
      echo "Adobe Service Purge v1.0"
      echo "Closes unnecessary Adobe background processes to free memory and CPU."
      echo
      echo "Created by: r1uw"
      echo "GitHub:     https://github.com/r1uw"
      echo "Discord:    r1uw"
      pause ;;
    4) exit 0 ;;
  esac
done
