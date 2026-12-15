# Voice output setup

[Home](../README.md) · [Documentation index](../README.md#documentation)

With power disconnected, seat the Media Carrier on JMEDIA/JMISC. Connect headphones or a powered speaker to its combined headphone/mic jack. On the UNO Q Linux terminal, bring up a network connection for the installation, check `timedatectl status`, and wait for clock synchronization before fetching packages.

```bash
sudo apt update
sudo apt install arduino-linux-config alsa-utils python3-venv espeak-ng wget
sudo arduino-linux-config carrier enable media-carrier
sudo reboot
```

Reconnect, run `aplay -l` and confirm the carrier appears. Install Piper and its voice files:

```bash
python3 -m venv ~/piper-env
source ~/piper-env/bin/activate
pip install piper-tts
mkdir -p ~/piper-voices
cd ~/piper-voices
voice=https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium
wget "$voice.onnx" "$voice.onnx.json"
```

Test playback with a sentence you can check against the [characterization results](testing-and-results.md). (This example is a playback and data-reading exercise written for this guide, not a transcript of the team’s original checkoff demo; the exact demo configuration still requires team confirmation.)

```bash
echo "After five minutes, the yucca measured five point nine millivolts across one megohm." |
  piper --model ~/piper-voices/en_US-lessac-medium.onnx --output_file /tmp/tree.wav
aplay /tmp/tree.wav
```

If the WAV exists but playback is silent, use the default ALSA device, check the combined jack, and inspect playback switches and levels with `alsamixer`. The team's mixer settings reset after reboot. The [original playback script](../software/speak.sh) restores the team's card-0 mixer settings on each run. Confirm the card number and mixer controls match before relying on the script: it was written for the team’s card-0 layout. On the same carrier configuration, use `bash software/speak.sh "Hello from Tree One"` from the repository root after installing Piper and the voice model.

For live playback, open a Bash shell on the board in the repository root. Check card 0 first. Run these lines separately, pasting only the reply text when prompted:

```bash
read -r -p "Paste one line of verified text: " reply
bash software/speak.sh "$reply"
```

For a data-grounded answer, give the model the [feasibility table](data/ChatGPTrees_Feasibility_GoogleSheets.tsv) and ask, **"What was TREE_01's voltage after five minutes across 1 MΩ? Give the value, unit and test condition."** Compare the answer to the source row, then pass the checked text to Piper. This is a manual reproduction path. See [Granite on the UNO Q](ollama.md) for local inference. The team copied the generated text into Piper manually. The [selected exchange](data/tree_observations.csv) does not identify the spoken reply. The supplied script takes text and speaks it; it does not call an LLM. The replay helper uses saved data, not a live pipeline. The [combined log screenshot](verification.md#combined-log) comes from another session. Use the [three-question replay guide](ai-check.md) for a documented manual test.
