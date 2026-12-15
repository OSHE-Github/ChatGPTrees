# Chat GPTrees

![Project State](https://img.shields.io/badge/State-Functional_Prototype-yellow)
![Software License](https://img.shields.io/badge/Software-GNU%20GPL%20v3-blue)
![Platform](https://img.shields.io/badge/Platform-Arduino_UNO_Q-teal)

![Three potted test plants connected to a breadboard logger beside the capture laptop](docs/images/prototype.jpg)

*Figure 1. Fall 2026 bench setup at Michigan Technological University. The leads run from contacts in the plants and potting soil to a common Arduino UNO Q. The laptop captures the measurements over USB.*

<a id="description"></a>

## Project description

Can a tree power a sensor, and can someone ask what that sensor measured? Chat GPTrees explores both questions. The electrical experiment measures the voltage between a trunk contact and a soil contact. Separate sketches measure soil moisture, air temperature, humidity, and light. The voice demonstration gives a reader another way to hear a result: the team's audio setup runs Piper text-to-speech on the UNO Q and plays it through the Media Carrier.

**Start with the one-minute wiring and capture test.** It exercises all three electrode channels and saves a CSV that you can inspect before committing to a full day of logging. Our 24-hour run captured 13,860 readings. In a separate yucca test, calculated power across a 1 MΩ resistor fell from 0.986 nW to 0.0348 nW in five minutes. We kept electrodes for sensing and selected solar plus storage for the next power-design iteration.

**Contents:** [Methodology](#methodology-in-brief) · [Bill of materials](#bill-of-materials) · [Tools](#tools-used) · [Assembly and first run](#assembly-instructions) · [Characterization data](#characterization-data) · [Known issues](#known-issues-and-workarounds) · [Constraints (ABET)](#constraints-considered-abet) · [Future work](#future-work) · [Acknowledgements](#sponsors-and-acknowledgements) · [References](#references)

<a id="design-decisions--methodology"></a>

## Methodology in brief

| Design question | Experiment or decision | Consequence for a builder |
|---|---|---|
| How can we tell if the electrodes are connected? | The early overnight ADC run averaged 819.38 mV. A disconnected input averaged 808.59 mV and a grounded input averaged 2.69 mV. Thin extension wires later failed continuity checks. | Use 20 AWG copper extensions. Check each contact with a meter before connecting it. A stable-looking serial reading can come from a floating pin. |
| Can one board monitor three plants? | The yucca signal went to A0. The spruce electrode pairs were reversed at A1 and A2 so the ADC could read positive voltages. | Preserve the wiring label and signed estimate in each record. All pots share the board's ground, so coupling between channels is possible. |
| Does open-circuit voltage translate into usable power? | We measured a resistor sweep, then compared a capacitor connected to the electrodes with a disconnected control. | Select a power source from loaded measurements and energy over time. Size the proposed solar supply after measuring node demand and local sunlight. |
| How should a reader interpret a spoken answer? | A spoken number can be checked against the same saved CSV. The team's playback test used the combined headphone/mic jack. | Keep the source record, tree ID, units, and time window with the answer. A moisture percentage or voltage alone cannot establish plant health. |

**Design constraints.** Run the bench setup on a dry surface and keep the board, cable connections, and computer away from watering. Secure leads around the pots. Trunk electrodes penetrate tissue; obtain the plant steward's permission and record placement so repeat measurements can reuse a site. Species, soil chemistry, electrode material and climate can all change the reading. A future deployment needs a local baseline, a weather-resistant assembly and an energy budget. Retaining CSV output alongside speech lets other teams inspect or translate the measurements and reuse existing lab equipment.

## Bill of materials

Quantities below cover one three-plant bench setup; sensor modules can be reused between experiments. USD figures are reference prices checked December 10, 2026. The four priced lines total **$107.70** before shipping and tax. The remaining items were owned or in stock from a prior-semester project; $107.70 is the full new cash outlay for this build.

| Part or specification | Qty | Use | Reference cost for listed qty |
|---|---:|---|---:|
| Arduino UNO Q, 4 GB [1] | 1 | Shared logger and Linux audio host | $79.00 |
| AHT20 breakout, Adafruit 4566 or compatible [2] | 1 | Air temperature and relative humidity | $4.50 |
| LTR390 breakout, Adafruit 4831 [3] | 1 | UV and ambient light | $4.95 |
| Capacitive soil-moisture probe, v1.2 marking on team photo | 1 | Analog soil channel | Owned / in stock |
| Metal nail/screw contacts; 20 AWG copper extension leads | 2 contacts and 2 leads per plant | Trunk and soil electrodes; stainless contacts documented in later load testing | Owned / in stock |
| Breadboard, jumpers, USB-C data cable | 1 set | Signal connections, board power and serial capture | Owned / in stock |
| 1 kΩ, 100 kΩ and 1 MΩ resistors | 1, 1 and 8 respectively | Make 2 MΩ or 8 MΩ by reusing 1 MΩ parts in series | Owned / in stock |
| 1,000 µF capacitor | 1 | Thirty-minute storage test | Owned / in stock |
| Arduino UNO Media Carrier, ASX00083 [7] | 1 | Audio interface | $19.25 |
| Headphones or powered speaker with 3.5 mm connection | 1 | Playback through the combined jack | Owned / in stock |

The draft amplifier design uses an Adafruit 2130 PAM8302A, a 3 W / 4 Ω speaker and a 3.5 mm terminal block. It awaits bench verification. The USB lavalier microphone and portable battery belong to future voice-input and power experiments.

## Tools used

| Tool | What to use it for |
|---|---|
| Digital multimeter with DC millivolt, resistance and continuity modes | Check leads with the circuit disconnected. Measure electrode polarity and loaded voltage. The original meter model and input impedance were unrecorded. |
| Windows PC, USB data connection and Windows PowerShell 5.1 | Run the supplied three-tree capture utility and save the CSV. |
| Arduino IDE with UNO Q board support | Select the board and port, verify the selected sketch, and upload it. |
| Python 3 with pyserial and SciPy | Capture the separate environmental experiments. |
| Arduino App Lab terminal, ALSA utilities and Piper | Configure the Media Carrier and play speech from the UNO Q's Linux side. |

The meter, lab computer and other tools were owned or in stock; no additional tool purchases were recorded for this build.

## Assembly instructions

### 1. Choose the sketch before wiring

| Experiment | Firmware or host files | Analog inputs |
|---|---|---|
| Three-plant run and 60-second checkout | [Three-tree sketch and Windows capture utility](firmware/ChatGPTrees_24h_Logger_Complete/) | A0 yucca, A1 spruce 1, A2 spruce 2 |
| Single-tree voltage, resistor or capacitor test | [Electrical test sketch](ChatGPTrees_ArduinoIDE_Voltage_getting.ino) | A0 electrode, A1 optional soil sensor, A3 capacitor sense |
| Soil moisture, air temperature and humidity | [Sensor sketch](Moist_Temp_Hum.ino) and [host logger](logger.py) | A0 soil sensor, AHT20 on I²C |
| UV and ambient light | [Light sketch and Python monitor](UVandLight/) | LTR390 over I²C |

Upload one sketch at a time. For a top-level single-sketch file, copy it into its own folder with the same base name before opening it in Arduino IDE. The three-tree sketch is already in a matching folder. Export buffered measurements before switching sketches.

### 2. Connect and verify the electrodes

![Yucca pot showing the routed electrode leads](docs/images/electrodes.jpg)

*Figure 2. Yucca measurement setup. Follow the table for electrical polarity. The original insertion height, soil depth and contact spacing were unrecorded. Measure and photograph those dimensions for your run.*

1. Disconnect the board. Label both ends of the two leads for each plant. Check continuity from the exposed contact to the board end of each extension.
2. Place one contact in the trunk and one in the soil of the same pot. Record the tree ID, species, contact material, placement, moisture conditions and time.
3. Measure DC millivolts with the red meter probe at the trunk and black at the soil. Record the signed reading. Then meter the proposed ADC lead relative to board ground using the wiring below. Verify every input stays within 0–3.3 V. If polarity drifts outside that range, disconnect; unattended use under variable polarity requires input protection or conditioning.
4. Connect the board as shown. All ground connections in this table share one electrical node.

| Tree | Analog pin and lead | Ground lead | Convert measured magnitude to trunk minus soil |
|---|---|---|---|
| TREE_01, yucca cane | A0 ← trunk | Soil | Positive |
| TREE_02, spruce 1 | A1 ← soil | Trunk | Negative |
| TREE_03, spruce 2 | A2 ← soil | Trunk | Negative |

![Three-tree logger wiring diagram showing the three signal leads and their shared return](docs/images/three-tree-wiring.svg)

*Wiring detail for Figure 2. The yucca and spruces use opposite lead orientations. The three return leads meet at the same ground.*

### 3. Capture a minute, then a day

1. Connect USB, select **Arduino UNO Q** and the correct port, then upload the three-tree sketch. Note the COM port and close Serial Monitor and Serial Plotter so the Windows logger can open it.
2. From the sketch folder, run **START_ChatGPTrees_Logger.cmd**. Enter the port and choose **1** for a 60-second test. The utility starts the run, stops it, exports the buffer and saves a session under **Logs**.
3. Open **Three_Tree_Samples.csv** in that session. Look for all three tree IDs at each sample index, increasing elapsed time, and the expected orientation on each signed estimate. If a channel looks like the disconnected control, check continuity and repeat the direct meter reading.
4. Save the short run. Follow the bundled instructions to clear the test buffer only after verifying its export. Launch again and choose **2** for the 24-hour run. Keep the PC awake and USB connected. The firmware samples about once per second for the first 30 minutes and about once every 30 seconds thereafter.
5. At completion, check for **24H_COMPLETE**, the missed-slot count, and one record per tree per index. The Fall 2026 reference has **4,620 sets**. Use Arduino elapsed time for duration; the wall-clock timestamps are estimates. [Capture and recovery instructions](firmware/ChatGPTrees_24h_Logger_Complete/READ_ME_FIRST.txt)

### 4. Reproduce a single-tree load or charge test

Use the single-tree sketch with a verified positive electrode on A0 and its reference on GND. Open Serial Monitor at **115200 baud** with **Newline**. Send each command separately. Replace the example local start time with your actual time.

```text
TREE TREE_01
ELECTRODES TRUNK_TO_SOIL
TIME 2026-11-03T10:00:00
CSV ON
START VOLTAGE
```

Record the open-circuit reading and send **STOP**. For a load test, measure the resistor first, then connect it **across the two electrode contacts**. Read the DMM across that same resistor. Refresh **TIME**, send **START LOAD 1000000 1** for a 1 MΩ first trial, and record the initial, one-minute and five-minute values. Send **STOP** before changing loads. Repeat with trial IDs 2 and 3; record recovery time and any changes in contact or illumination.

Use **STATUS** to inspect counts, then **EXPORT MIN 0 100** for the first 100 minute summaries and **EXPORT SNAP 0 100** for voltage snapshots. Increase the starting index by 100 for each subsequent page. Save one CSV header and the data rows. Verify your export before resetting the board; the firmware buffer is volatile.

For the capacitor comparison, use the same nominal 1,000 µF capacitor and meter in both runs. Match the initial voltage, observe capacitor polarity, measure every five minutes for 30 minutes with the electrodes connected, then repeat from the matched start with the electrodes disconnected. Keep external supplies off the storage element. Record both curves and calculate the difference in stored-energy change.

### 5. Run the environmental sensors

![Bench assembly with breadboard and capacitive soil probe](docs/images/sensor-rig.jpg)

*Figure 3. Separate environmental-sensor assembly. The long probe at right measures soil moisture. In this sketch its analog output occupies A0, which the voltage sketch uses for the tree.*

- **Moisture and AHT20.** Wire the moisture module's analog output to A0, use a compatible 3.3 V supply and common ground, and wire AHT20 SDA/SCL to the header bus used by Arduino `Wire`. Install the **Adafruit AHTX0** library and dependencies. Upload the moisture sketch. At 115200 baud expect three comma-separated values every five seconds: moisture percentage, °C, and %RH. Set **BAUD_RATE = 115200** in the supplied host logger before running `python logger.py`; close Serial Monitor first. It appends to **trees_log.txt**. The sketch maps ADC counts to a percentage; calibrate with dry and wet reference samples for your soil.
- **Light and UV.** Use the header SDA/SCL bus for the supplied `Wire` sketch, plus 3.3 V and ground. The UNO Q's onboard Qwiic connector uses `Wire1` [1]. Install **Adafruit LTR390**, upload **LTR290_0.100.ino** and check for `DATA|uvs|als`. Close Serial Monitor, install dependencies with `python -m pip install pyserial scipy`, then run `python LTR290_Monitor.py` from **UVandLight**. Stop with Ctrl+C to finish capture. Compare the generated CSV with the [example light log](UVandLight/ltr390_log_20261009-152141.csv). The monitor estimates irradiance from light readings; panel output requires an electrical measurement.

### 6. Speak a measured result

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

Test playback with a sentence you can check against the characterization tables below. (This example is a playback and data-reading exercise written for this guide, not a transcript of the team’s original checkoff demo; the demo’s recorded configuration is listed in the team questions accompanying this revision.)

```bash
echo "After five minutes, the yucca measured five point nine millivolts across one megohm." |
  piper --model ~/piper-voices/en_US-lessac-medium.onnx --output_file /tmp/tree.wav
aplay /tmp/tree.wav
```

If the WAV exists but playback is silent, use the default ALSA device, check the combined jack, and inspect playback switches and levels with `alsamixer`. The team's mixer settings reset after reboot. The [original playback script](docs/speak.sh) restores the team's card-0 mixer settings on each run. On the same carrier configuration, use `bash docs/speak.sh "Hello from Tree One"` from the repository root after installing Piper and the voice model.

For a data-grounded answer, give the model the [feasibility table](docs/data/ChatGPTrees_Feasibility_GoogleSheets.tsv) and ask, **"What was TREE_01's voltage after five minutes across 1 MΩ? Give the value, unit and test condition."** Compare the answer to the source row, then pass the checked text to Piper. This is a manual reproduction path. The final inference model, host, and automated handoff used in the team's demo still need a published configuration. The electrical master CSV has empty soil and light columns, and no file in the project records pairs voltage with environmental channels from the same run: the moisture and AHT20 demo logs to `trees_log.txt` and the LTR390 demo writes its own CSV, each from separate bench sessions. Those files can answer sensor-function questions (whether a probe reads plausibly, how light varies over an afternoon) but not moisture–voltage correlation questions; those require a run that logs voltage and at least two environmental channels against one clock and tree ID (see Future work).

### 7. Ollama setup

1. **Connect to the UNO Q over SSH.** Confirm the board is on the same network as your computer and that clock synchronization has completed (as in Step 6), then open an SSH session:

   ```bash
   ssh <username>@<uno-q-ip-or-hostname>
   ```

2. **Install Ollama.** From the UNO Q shell, run the Linux install script:

   ```bash
   curl -fsSL https://ollama.com/install.sh | sh
   ```

3. **Download and run Granite 4.2 (3B).** The first run pulls the model weights onto the board and opens an interactive prompt:

   ```bash
   ollama run granite4.2:3b
   ```

4. **Run a test prompt to verify.** Since the Arduino Uno Q has 4GB of ram, this may take a while:

   ```text
   Hello! Can you tell me you're working properly?
   ```
5. **Exit the chat.** Use the Ollama command to quit a chat:

   ```bash
   /bye
   ```

## Characterization data

![Signed trunk-to-soil voltage for the yucca and two spruces across 24 hours](docs/images/24h-voltage.png)

*Figure 4. October 28–29, 2026. All three channels were recorded on a common ground. Spruce signs restore the trunk-minus-soil convention after the leads were reversed. Unequal sample spacing makes the time-weighted mean appropriate for summarizing the whole day.* [Download the samples](docs/data/ChatGPTrees_24h_Samples_GoogleSheets.csv)

| Plant | Samples | Time-weighted mean (mV) | Signed range (mV) |
|---|---:|---:|---:|
| Yucca cane | 4,620 | +136.91 | +85.81 to +168.59 |
| Spruce 1 | 4,620 | −211.10 | −436.70 to −84.60 |
| Spruce 2 | 4,620 | −275.31 | −407.49 to −39.08 |

**Resistive load sweep, October 8.** Each row gives an equal-weight average of three trial means. Current and power were derived from the measured resistor voltage using *I = V/R* and *P = V²/R*, with volts and ohms. Power was calculated before averaging. [Load summary](docs/data/ChatGPTrees_Completed_Load_Test_Summary.csv) · [Master electrical CSV](<ChatGPTrees_Master_Experimental_Data(2).csv>)

| Load | Voltage (mV) | Current (µA) | Power (nW) |
|---|---:|---:|---:|
| 1 kΩ | 3.588 | 3.5883 | 13.851 |
| 100 kΩ | 5.823 | 0.05823 | 0.346 |
| 1 MΩ | 89.883 | 0.08988 | 8.586 |
| 2 MΩ | 123.119 | 0.06156 | 7.580 |
| 8 MΩ | 176.135 | 0.02202 | 3.878 |

The highest group-mean power occurred at 1 kΩ, where the signal was only a few millivolts. ADC offset matters at that level. At megohm loads, input impedance can influence the circuit. The load groups were tested at different times.

<a id="key-constraint-the-tree-is-a-terrible-battery"></a>

### Key constraint: power under load

**Direct meter follow-up, November 3.** The yucca initially read 64.2 mV open circuit. Across 1 MΩ the reading fell from **31.4 mV** initially to **17.6 mV** at one minute and **5.9 mV** at five minutes. Calculated power fell by **96.5%**. This result drove the decision to pursue solar plus rechargeable storage. The reference ANYSOLAR KXOB061K08F cell is rated at 105.8 mW under standard test conditions; local output and the node's energy budget remain to be measured [4].

**Storage and baseline controls.** In the October 18 test, the 1,000 µF capacitor rose from 5.5 to 10.1 mV over 30 minutes with the electrodes connected. The disconnected control rose from 5.5 to 6.9 mV. Using ½CV², the connected run gained about **27.2 nJ** more than the control. The wood-plank follow-up read zero on the team's meter; meter resolution and placement for that check were unrecorded. These observations leave the contributions of electrode chemistry, soil and living tissue unresolved. [October 18 readings](docs/data/Chat_GPTrees_All_Experiment_Readings_2026-10-18.csv)

**Next experiments.** Measure sensor and processor consumption during acquisition, idle time, inference and playback; measure solar output over a representative day before sizing storage. For environmental correlations, log voltage and at least two environmental channels against one clock and tree ID. An independent replication should retain the firmware revision, electrode dimensions, meter model and raw CSV alongside its plot.

<a id="known-issues--workarounds"></a>

## Known issues and workarounds

| Observed issue | What to check |
|---|---|
| `plughw:0,X` returns “Invalid argument” | Use the default playback device with `aplay file.wav`. |
| Package installation reports a signature or date error | Check the system time and network connection, synchronize the clock, and retry. Save the full error and OS version if it persists. |
| Mixer settings reset after reboot | On the documented card-0 configuration, run [the team's playback script](docs/speak.sh). |
| The board disappears after switching Wi-Fi networks | Reboot and test USB connectivity. Check the selected network's device-registration rules. |
| The Windows capture utility times out | Close Serial Monitor and other port users. Check the COM port and follow the bundled [capture recovery procedure](firmware/ChatGPTrees_24h_Logger_Complete/READ_ME_FIRST.txt). |

## Constraints considered (ABET)

- **Public health, safety, and welfare.** Secure leads beside each pot and keep electronics away from irrigation. Meter each ADC input relative to the board's ground before connection. The nominal analog range on this setup is 0–3.3 V [1].
- **Global factors.** Document species, soil, temperature and light for each deployment. The indoor yucca and spruce trials provide a starting point for testing in other climates.
- **Cultural factors.** Ask the plant's steward before placing a trunk contact. Record its position so subsequent builders can reuse the site and minimize additional punctures.
- **Social factors.** Speech makes a result available to someone who cannot see the plot. Keep the CSV, units and time window accessible for readers who prefer text or want to check the answer.
- **Environmental factors.** The trunk electrode penetrates tissue. The plank control established a meter baseline for that setup. The effect of insertion on tree health was not measured.
- **Economic factors.** Four reference-priced items total $107.70, which is the full new cash outlay; the remaining items were owned or in stock from a prior-semester project. Builders can likewise reuse a lab computer, meter and headphones. The complete cost depends on the unpriced items in the BOM.

### Standards used

The assembly uses the UNO Q analog input limits [1] and the environmental sensors' I²C interfaces [2], [3]. The [AHT20 datasheet](https://cdn-learn.adafruit.com/assets/assets/000/091/676/original/AHT20-datasheet-2020-4-16.pdf) cites IPC/JEDEC J-STD-020D for reflow (p. 4) and JESD22-A114 and JESD22-A115 for ESD withstand (p. 7). Those specifications apply to the component. The project records do not establish that the team performed reflow qualification, ESD testing or system-level certification.

## Future work

- **Verify the Line Out → PAM8302A → 3 W speaker path.** The differential wiring is designed but untested; until then the combined headphone jack is the verified output.
- **Microphone input:** let users talk to the tree, voice in → LLM → voice out, using the USB lavalier mic.
- **Dynamic tree voice:** vary Piper's pitch and rate with live sensor values; full "tree music" sonification.
- **Localized LLM:** evaluate inference on an independent local server (Ollama with small models such as Granite, Phi-3 or Gemma on a Pi 5 or mini-PC), and publish the exact model, host and handoff configuration used in the demo.
- **Power architecture:** quantify what the node actually consumes during acquisition, idle, inference and playback, measure solar output over a representative day, and size storage for a field deployment.
- **Multi-tree network:** tree-to-tree communication as originally envisioned.
- **Paired environmental logging:** log voltage and at least two environmental channels against one clock and tree ID so moisture–voltage correlations become answerable.

<a id="acknowledgements"></a>

## Sponsors and acknowledgements

Developed by Michigan Technological University's Open Source Hardware Enterprise in Fall 2026. Team: Sebastian Stauber, Robert Brownell, Andres Salinas, Noki Heroux and Aidan Tubb. Project sponsor: Dr. Robert Schneider. Project advisor: Dr. Shane Oberloier. Related work includes OSHE's [Plant-Saver project](https://github.com/OSHE-Github/Plant-Saver). See the [repository license](LICENSE) and the [Lessac voice model card](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/lessac/medium/MODEL_CARD) for reuse terms.

## References

[1] Arduino, "UNO Q User Manual" and "UNO Q 4GB," Arduino Documentation and U.S. Store. [Manual](https://docs.arduino.cc/tutorials/uno-q/user-manual/) · [Board](https://store-usa.arduino.cc/products/uno-q-4gb)

[2] Adafruit Industries, "Adafruit AHT20 Temperature & Humidity Sensor Breakout Board," product 4566. [Product and technical details](https://www.adafruit.com/product/4566)

[3] Adafruit Industries, "Adafruit LTR390 UV Light Sensor," product 4831. [Product and technical details](https://www.adafruit.com/product/4831)

[4] ANYSOLAR Ltd., "KXOB061K08F-TR," DigiKey product listing. [Solar cell specifications](https://www.digikey.com/en/products/detail/anysolar-ltd/KXOB061K08F-TR/13999192)

[5] Open Home Foundation, "Piper," and Rhasspy, "Piper voices." [Speech engine](https://github.com/OHF-Voice/piper1-gpl) · [Voice collection](https://huggingface.co/rhasspy/piper-voices)

[6] Chat GPTrees team, "Fall 2026 experimental records," Michigan Technological University, Oct.–Nov. 2026. [Project data](docs/data/) · [Project repository](https://github.com/OSHE-Github/ChatGPTrees)

[7] Newark, “Arduino UNO Media Carrier,” ASX00083, single-unit US reference price, Dec. 10, 2026. [Distributor listing](https://www.newark.com/arduino/asx00083/arduino-uno-media-carrier/dp/10AN9297)
