Chat GPTrees — Working Draft of the GitHub README



How to use this draft: everything in normal text is written and ready for review. Everything marked <!-- TODO --> needs the team's input. When you're happy, copy this into the repo's README.md and delete the TODO comments.



Project State
Software License
Hardware License
Docs License
Platform





Chat GPTrees



🌳 Chat GPTrees

Chat GPTrees gives trees a voice. Sensor nodes strapped to living trees measure the tiny electrical potential a tree naturally produces, along with soil, light, and weather conditions. The data is fed to a large language model (LLM) that interprets it, and the tree speaks its own health report out loud through an on-device text-to-speech speaker — no cloud TTS, no laptop, just the tree.

Built by students of the Open Source Hardware Enterprise (oshe.io) at Michigan Technological University, sponsored by Dr. Robert Schneider, and advised by Dr. Shane Oberloier. It builds on the earlier OSHE Plant-Saver project.

Project state: functional prototype (Fall 2026). Tree voltage is measured and logged, environmental data is collected, and the tree's voice (LLM text → on-device Piper TTS → speaker) works end to end on the Arduino UNO Q.

🛠️ What it does (demonstrated, Fall 2026)











Result





Tree electrical potential



Measured at 1 mV resolution, logged continuously with timestamps 





V/I/P characterization



Multiple loads tested, voltage/current/power computed per load 





Environmental data



Soil moisture, temperature, humidity, light logged alongside electrical data





Combined dataset



Single CSV readable by both humans and the LLM (ChatGPTrees_Master_Experimental_Data.csv)





LLM interpretation



Dataset fed to an LLM; answers 3 predefined questions using real recorded values 





Tree voice



LLM response converted to audible speech entirely on the UNO Q via Piper TTS





Energy harvesting







📖 Table of Contents





How It Works



Design Decisions & Methodology



Bill of Materials



Tools Used



Assembly Instructions



Software Setup



Characterization Data



Known Issues & Workarounds



Constraints Considered (ABET)



Future Work



Acknowledgements



References



🔭 How It Works

flowchart LR
    A[Tree electrodes<br>trunk-to-soil] --> B[UNO Q sensor node<br>voltage + soil + light + env]
    B --> C[Combined CSV dataset<br>timestamped, tree ID'd]
    C --> D[LLM<br>interprets the data]
    D --> E[Piper TTS<br>on-device]
    E --> F[🔊 The tree speaks]

The system in one sentence: sense → log → interpret → speak.





Sense: electrodes on the tree trunk and soil measure the tree's natural electrical potential (hundreds of mV). Environmental sensors record soil moisture, temperature, humidity, and light at the same time.



Log: all readings flow into one timestamped CSV with a tree ID and electrode configuration metadata, so results are traceable to a specific tree and test setup.



Interpret: the dataset is provided to an LLM, which answers questions about the tree's condition using the actual recorded values — no invented data.



Speak: the LLM's text response is converted to speech with Piper TTS running on the Arduino UNO Q itself and played through the audio subsystem.

🧠 Design Decisions & Methodology

Why measure tree voltage at all?

Trees maintain a small electrical potential between trunk and soil (first demonstrated publicly by University of Washington research in 2009 [1]). We measure it to (a) characterize it as a potential energy source and (b) correlate it with environmental stress.

Design alternatives we considered







On-tree LLM vs. relay to a hub: running an LLM on the UNO Q is not realistic for continuous inference; the design uses the UNO Q as a sensor/voice node with LLM inference handled separately. (Reviewer feedback during design review pushed us here.)



Cloud TTS vs. on-device TTS: cloud TTS (e.g. commercial APIs) would add latency, cost, and a network dependency; Piper TTS runs fully on the board's Linux side, so the tree can speak even offline.



Headphone jack vs. Line Out: the Media Carrier's Line Out is a differential output that is silent into single-ended loads (see Known Issues). The combined headphone jack is the verified output path.



Power: tree-harvested energy is far too weak to run the system; the design assumes conventional power near the tree (campus tree near an outlet), with harvesting characterized as a feasibility study for next semester.

Key constraint: the tree is a terrible battery



🧾 Bill of Materials







Component



Purpose



Qty



Source / Part No.



Est. Cost





Arduino UNO Q



Main board (Linux MPU + real-time MCU)



1



Arduino



$





Arduino UNO Media Carrier



Audio I/O breakout



1



Arduino



$





PAM8302A Class-D amp



2.5 W mono speaker driver



1



Adafruit 2130



$





3 W 4 Ω speaker



Tree voice output



1



—



$





3.5mm stereo terminal block



Rewirable audio connection



1



—



$





USB lavalier mic (LV1)



Future voice input



1



—



$





2S LiPo 1150 mAh 7.4 V JST



Portable power (future)



1



—



$





Electrodes + wiring



Tree potential measurement











$





Soil moisture / temp / humidity / light sensors



Environmental data











$





Breadboard + jumpers



Prototyping



—



—



$

🔧 Tools Used



🛠️ Assembly Instructions

1. Attach the electrodes to the tree



2. Connect the sensor node



3. Seat the Media Carrier

Firmly seat the Arduino UNO Media Carrier on the JMEDIA/JMISC connectors of the UNO Q. If aplay -l later reports "no soundcards found", reseat the carrier and reboot.

4. Wire the audio output (verified path)

Plug earbuds, headphones, or an amplified speaker into the combined headphone/mic jack on the Media Carrier. This is the verified working audio path.

Optional: Line Out → PAM8302A → speaker (designed, not yet verified)

The Media Carrier Line Out is a differential mono output (LINEOUT_P / LINEOUT_M). Wire it differentially into the amp — do not tie A− to ground:

Line Out jack → 3.5mm terminal block
  Tip  (LINEOUT_P) → PAM8302A A+
  Ring (LINEOUT_M) → PAM8302A A−
PAM8302A VIN → 5V
PAM8302A GND → common ground
PAM8302A + / − → speaker red / black

Status: designed but not verified — a Semester 2 item.



💻 Software Setup

The UNO Q runs Linux (Debian). Full setup from a fresh board:

0. Prerequisites





UNO Q booted and connected to Wi-Fi. Use a phone hotspot — campus networks quarantine unknown devices.



Terminal: in Arduino App Lab, click the >_ icon on the left side of the window.

1. Fix the clock first (the board has no RTC)

The clock resets to 1970 on every boot, which breaks apt signature verification:

timedatectl status   # wait for "System clock synchronized: yes"

2. Fix the apt signature bug (Debian Trixie)

echo 'APT::Key::gpgvcommand "gpgv";' | sudo tee /etc/apt/apt.conf.d/99force-gpgv
sudo apt update

3. Enable the Media Carrier

sudo apt install arduino-linux-config
sudo arduino-linux-config carrier enable media-carrier
sudo reboot

Verify the sound card:

aplay -l
# card 0: ArduinoImolaHPH [Arduino-Imola-HPH-LOUT], device 0: MultiMedia1 ...

4. Install Piper TTS (on-device text-to-speech)

sudo apt install -y python3-venv python3-pip espeak-ng
python3 -m venv ~/piper-env
source ~/piper-env/bin/activate
pip install piper-tts

Verified versions (aarch64, no compilation): piper-tts 1.8.0, onnxruntime 1.31.1, numpy 2.5.4.

5. Download the voice model

mkdir -p ~/piper-voices && cd ~/piper-voices
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx.json

6. The tree's voice — speak.sh

A self-healing script: it sets the mixer volume (which resets on every reboot) and speaks any text in one command.

cat > ~/speak.sh << 'EOF'
#!/bin/bash
source ~/piper-env/bin/activate
amixer -c 0 cset numid=3 20 >/dev/null 2>&1
amixer -c 0 cset numid=4 20 >/dev/null 2>&1
amixer -c 0 cset numid=7 on  >/dev/null 2>&1
amixer -c 0 cset numid=8 on  >/dev/null 2>&1
echo "$1" | piper --model ~/piper-voices/en_US-lessac-medium.onnx --output_file /tmp/speak.wav 2>/dev/null
aplay /tmp/speak.wav
EOF
chmod +x ~/speak.sh

~/speak.sh "Hello, I am Tree One. Systems online."

If you hear the words, the tree's voice is fully operational.

7. Sensor firmware



Data format

The combined dataset is a single CSV (ChatGPTrees_Master_Experimental_Data.csv) with the schema:

record_type, tree_id, electrode_setup, run_id, mode, trial, load_ohm,
start_local, elapsed_s, samples, raw_adc, voltage_mV, min_mV, max_mV,
current_uA, power_uW, soil_raw_adc, light_raw_als, capacitor_mV,
delta_energy_mJ, observation_notes

Every row carries a tree ID and electrode configuration, so any measurement can be traced back to the tree and setup that produced it.

8. Asking the tree questions (LLM)



Predefined questions demonstrated:





"How has Tree One's voltage changed over the last hour?" (time-series trend)



"Is there a relationship between soil moisture and voltage?" (correlation)



"Is Tree One under any environmental stress right now?" (judgment from ≥2 measured variables)

📊 Characterization Data











⚠️ Known Issues & Workarounds

Honest documentation of what fights back, so builders aren't surprised:







Issue



Root cause



Workaround





plughw:0,X returns "Invalid argument"



ALSA hardware constraint not exposed by the driver



Use the default device: aplay file (no -D flag)





apt fails with sqv signature errors



No RTC (clock resets to 1970) + Debian Trixie bug



Sync clock via NTP; apply the gpgv override above





Wi-Fi won't scan after network switching



UNO Q Wi-Fi stack immaturity



Full reflash (EDL jumper on JCTL, two pins furthest from USB-C, then arduino-flasher-cli.exe flash latest); use a phone hotspot, not campus Wi-Fi





Line Out silent with earbuds



Differential output vs. single-ended load



Use the combined headphone jack





Mixer volume resets on reboot



ALSA state not persisted



speak.sh sets the mixer on every run





App Lab can't find the board



mDNS blocked by Windows Firewall



Allow App Lab through the firewall, or use ADB over USB





Setup wizard hangs on keyboard layout after reflash



Incomplete locale package on fresh image



ADB shell + dpkg-reconfigure locales

⚖️ Constraints Considered (ABET)







Public health, safety, and welfare: low-voltage measurements on a living tree; no hazards to the public. 



Global factors: 



Cultural factors: 



Social factors: 



Environmental factors: non-invasive, removable attachment to living trees; no damage to the tree; characterizes a renewable energy source.



Economic factors: 



Standards used: 

🔮 Future Work





Verify the Line Out → PAM8302A → 3 W speaker path (differential wiring is designed, untested).



Microphone input: let users talk to the tree — voice in → LLM → voice out, using the USB lavalier mic.



Dynamic tree voice: vary Piper's pitch/rate with live sensor values; full "tree music" sonification.



Localized LLM: migrate inference from cloud to an independent local server (Ollama + small models such as Granite/Phi-3/Gemma on a Pi 5 or mini-PC).



Power architecture: tree-harvested energy is insufficient for continuous compute; next semester should quantify what a boosted tree source could actually power (boost → storage → buck, per prior BQ25504-style harvesting work).



Multi-tree network: tree-to-tree communication as originally envisioned in the abstract.

🙏 Acknowledgements





Sponsor: Dr. Robert Schneider



Advisor: Dr. Shane Oberloier



Team (Fall 2026): Sebastian Stauber, Robert Brownell, Andres Salinas, Noki Heroux, Aidan Tubb



Prior art: the OSHE Plant-Saver project



This project uses Piper TTS (GPL-3.0, OHF-Voice/piper1-gpl) by Michael Hansen. Voice model en_US-lessac-medium from the rhasspy/piper-voices collection, used under the Blizzard 2013 research license (research use, not commercial).

📚 References



[1] University of Washington, "Electrical circuit runs entirely off power in trees," UW News, Sep. 8, 2009. [Online]. Available: https://www.washington.edu/news/2009/09/08/electrical-circuit-runs-entirely-off-power-in-trees/

[2] LiveScience Staff, "Electricity Harvested from Trees," LiveScience, Sep. 15, 2009. [Online]. Available: https://www.livescience.com/5711-electricity-harvested-from-trees.html

[3] Arduino, "Arduino Ventuno Q — Where AI Takes Action." [Online]. Available: https://www.arduino.cc/product-ventuno-q

[4] OSHE, "Plant-Saver." [Online]. Available: https://github.com/OSHE-Github/Plant-Saver

[5] Piper TTS (OHF-Voice/piper1-gpl). [Online]. Available: https://github.com/OHF-Voice/piper1-gpl

[6] rhasspy/piper-voices voice model collection. [Online]. Available: https://huggingface.co/rhasspy/piper-voices







Open Source Hardware Enterprise · oshe.io · Michigan Technological University


