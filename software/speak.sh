#!/bin/bash
# Chat GPTrees tree voice - restores card-0 mixer settings and speaks text via Piper TTS.
# The UNO Q Media Carrier mixer state resets on every reboot; this script self-heals it.
TEXT="${1:-Hello from Tree One.}"
VENV="$HOME/piper-env"
MODEL="$HOME/piper-voices/en_US-lessac-medium.onnx"
OUT="/tmp/tree_say.wav"

# Restore mixer settings on card 0 (documented Fall 2026 configuration)
amixer -c 0 cset numid=3 20 >/dev/null 2>&1   # HPHL volume
amixer -c 0 cset numid=4 20 >/dev/null 2>&1   # HPHR volume
amixer -c 0 cset numid=7 on  >/dev/null 2>&1  # left switch
amixer -c 0 cset numid=8 on  >/dev/null 2>&1  # right switch

# Activate the Piper virtual environment (created during setup)
if [ -f "$VENV/bin/activate" ]; then
  source "$VENV/bin/activate"
else
  echo "piper-env not found at $VENV - follow docs/voice-setup.md first" >&2
  exit 1
fi

echo "$TEXT" | piper --model "$MODEL" --output_file "$OUT" || exit 1
aplay "$OUT"   # default ALSA device; plughw:0,X fails "Invalid argument" on this carrier
