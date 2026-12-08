#!/data/data/com.termux/files/usr/bin/bash
# Copilot for Android (Termux): GitHub Copilot CLI baseline, web terminal on localhost:4400.
# Derived in shape from dsundaravadhanan/Antigravity-for-Android (Apache-2.0). UNTESTED on a device.
set -e
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
BIN_DIR="$PREFIX/bin"
PORT="${COPILOT_GUI_PORT:-4400}"

echo "[1/5] Packages (nodejs, ttyd, curl)"
pkg install -y nodejs ttyd curl

echo "[2/5] GitHub Copilot CLI for Termux (@bash0816/copilot-termux)"
npm install -g @bash0816/copilot-termux
copilot-termux setup

echo "[3/5] Browser bridge and fast DNS"
command -v termux-open >/dev/null 2>&1 && ln -sf "$BIN_DIR/termux-open" "$BIN_DIR/xdg-open" || true
grep -q 'NODE_OPTIONS.*ipv4first' ~/.bashrc 2>/dev/null || echo 'export NODE_OPTIONS="--dns-result-order=ipv4first"' >> ~/.bashrc

echo "[4/5] Voice (copilot-speak, copilot-ask)"
pkg install -y termux-api sox 2>/dev/null || true
cat > "$BIN_DIR/copilot-speak" <<'SPEAK'
#!/data/data/com.termux/files/usr/bin/bash
# Speak text (args or stdin). Engine order:
#  1. VelvetVoice server at $VELVET_TTS_URL (POST text -> WAV), if set and reachable
#  2. Android system voice via termux-tts-speak (needs the Termux:API app)
TEXT="${*:-$(cat)}"
[ -z "$TEXT" ] && exit 0
if [ -n "$VELVET_TTS_URL" ]; then
  WAV="$(mktemp --suffix=.wav)"
  if curl -fsS -m 60 -X POST -H 'content-type: text/plain' --data-binary "$TEXT" "$VELVET_TTS_URL" -o "$WAV" 2>/dev/null; then
    if command -v play >/dev/null 2>&1; then play -q "$WAV"; else termux-media-player play "$WAV" >/dev/null; fi
    rm -f "$WAV"; exit 0
  fi
  rm -f "$WAV"
fi
command -v termux-tts-speak >/dev/null 2>&1 && printf '%s' "$TEXT" | termux-tts-speak
SPEAK
cat > "$BIN_DIR/copilot-ask" <<'ASK'
#!/data/data/com.termux/files/usr/bin/bash
# One-shot question: prints the Copilot reply and speaks it.  Usage: copilot-ask "your question"
OUT="$(copilot -p "$* Answer in short spoken sentences, no markdown." 2>&1)"
printf '%s\n' "$OUT"
printf '%s' "$OUT" | copilot-speak
ASK
chmod +x "$BIN_DIR/copilot-speak" "$BIN_DIR/copilot-ask"

echo "[5/5] Launchers"
cat > "$BIN_DIR/copilot-gui" <<LAUNCH
#!/data/data/com.termux/files/usr/bin/bash
# Web terminal running the Copilot CLI TUI. Local only (127.0.0.1).
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock
mkdir -p "\$HOME/work" && cd "\$HOME/work"
exec ttyd -i 127.0.0.1 -p $PORT -W -t fontSize=15 -t 'theme={"background":"#0d1117"}' copilot
LAUNCH
cat > "$BIN_DIR/copilot-service" <<'SVC'
#!/data/data/com.termux/files/usr/bin/bash
case "$1" in
  start) nohup copilot-gui > "$HOME/.copilot-gui.log" 2>&1 & echo "started" ;;
  stop)  pkill -f "ttyd .*copilot" && echo "stopped" ;;
  status) pgrep -f "ttyd .*copilot" >/dev/null && echo running || echo stopped ;;
  *) echo "usage: copilot-service start|stop|status" ;;
esac
SVC
chmod +x "$BIN_DIR/copilot-gui" "$BIN_DIR/copilot-service"
echo "Done. Sign in once: copilot auth login   Then: copilot-service start, open http://localhost:$PORT"
