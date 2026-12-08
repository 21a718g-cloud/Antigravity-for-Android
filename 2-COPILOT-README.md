# Copilot for Android (Termux)

Fork-and-rebuild of the Antigravity-for-Android idea with GitHub Copilot CLI as the baseline, plus spoken replies.

## Phone steps
1. Install Termux and Termux:API from F-Droid (not the Play Store build).
2. In Termux: `pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/21a718g-cloud/Antigravity-for-Android/copilot-android/copilot-install.sh -o i.sh && bash i.sh`
3. Sign in once: `copilot auth login` (your own GitHub Copilot plan).
4. Start the web terminal: `copilot-service start`, then open http://localhost:4400 in Chrome (Add to home screen).
5. Spoken replies: `copilot-ask "your question"` prints the answer and speaks it. `echo "hello" | copilot-speak` speaks any text.

## Voice (VelvetVoice)
`copilot-speak` tries VelvetVoice first, then the Android system voice.
- VelvetVoice is the open TTS model (YatharthS/VelvetVoice) that the Voice Terminal app bundles as ONNX (small and mini). Termux has no ready ONNX runtime for it, so this script calls a VelvetVoice server: set `export VELVET_TTS_URL=http://HOST:PORT/tts` (POST plain text, returns WAV).
- If `VELVET_TTS_URL` is not set or not reachable, it falls back to `termux-tts-speak`.

## Status
- Engine: `@bash0816/copilot-termux`. GUI: `ttyd` on 127.0.0.1:4400 (a web terminal; Copilot CLI has no chat GUI of its own).
- `bash -n` syntax check only. Not run on a phone. The VelvetVoice server endpoint is not built here.
