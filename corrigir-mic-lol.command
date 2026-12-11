#!/bin/bash
# corrigir-mic-lol.command
#
# Resets the LoL/Riot microphone permissions and relaunches the client
# so you can grant access again. Also restores the macOS input volume
# if it got zeroed (the bug that silently kills the mic).
#
# Usage: double-click in Finder, or from a terminal:
#   ~/Desktop/corrigir-mic-lol.command

set -u

BUNDLE_IDS=(
  com.riotgames.leagueoflegends
  com.riotgames.LeagueofLegends.LeagueClientUx
  com.riotgames.LeagueofLegends.LeagueClient
  com.riotgames.RiotGames.RiotClient
)

echo "==> 1/5 Checking for a running match..."
if pgrep -f 'MacOS/LeagueofLegends' >/dev/null 2>&1; then
  echo "    WARNING: the game is running. Quitting now will kill the match."
  read -r -p "    Continue anyway? [y/N] " ans
  case "$ans" in
    y|Y) ;;
    *) echo "Aborted."; exit 1 ;;
  esac
fi

echo "==> 2/5 Quitting Riot Client and League Client..."
pkill -f 'Riot Games/Riot Client.app' 2>/dev/null
pkill -f 'League of Legends.app/Contents/LoL' 2>/dev/null
sleep 2
# force whatever is left
pkill -9 -f 'Riot Games/Riot Client.app' 2>/dev/null
pkill -9 -f 'League of Legends.app/Contents/LoL' 2>/dev/null
sleep 1

echo "==> 3/5 Resetting microphone permissions..."
for id in "${BUNDLE_IDS[@]}"; do
  tccutil reset Microphone "$id" >/dev/null 2>&1 \
    && echo "    reset: $id" \
    || echo "    failed: $id"
done

echo "==> 4/5 Checking macOS input volume..."
vol=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null || echo 0)
if [ "$vol" -lt 50 ]; then
  osascript -e 'set volume input volume 100'
  echo "    was $vol -> set to 100"
else
  echo "    ok ($vol)"
fi

echo "==> 5/5 Relaunching Riot Client..."
open "/Users/Shared/Riot Games/Riot Client.app"

cat <<'EOF'

Done. Now, inside the client:

  1. Click the MICROPHONE ICON on the bottom-right corner
     of the client (icon bar next to the settings gear)
  2. On the macOS "would like to access the microphone"
     prompt -> Allow
  3. The mic joins MUTED -> click the icon again to unmute
  4. Verify: System Settings > Sound > Input -> the level
     meter should move when you speak

Recommended: test in a CUSTOM game before queueing --
hold C, talk, and check the mic registers.

Reminder: Team Voice is push-to-talk on the C key (hold to talk).
EOF
