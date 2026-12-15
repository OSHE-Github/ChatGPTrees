# Chat GPTrees

![Project State: Functional Prototype](https://img.shields.io/badge/State-Functional_Prototype-yellow)
![Software License: GNU GPL v3](https://img.shields.io/badge/Software-GNU%20GPL%20v3-blue)
![Platform: Arduino UNO Q](https://img.shields.io/badge/Platform-Arduino_UNO_Q-teal)

![Three test plants connected to the Arduino UNO Q and capture laptop](docs/images/prototype.jpg)

*Fall 2026 bench prototype at Michigan Tech. The breadboard connects three plants to the Arduino UNO Q. The laptop records the readings over USB.*

Chat GPTrees lets you ask a tree about its surroundings. An Arduino UNO Q measures soil moisture, air temperature, humidity, ambient light, UV and trunk-to-soil voltage. A language model running on the board turns recent readings into a first-person reply.

We built two USB-powered setups around the same board. **The three-plant logger** recorded 13,860 voltage readings in 24 hours. **The single-plant chat system** used a yucca’s measurements to answer a terminal question. We played the reply through headphones using Piper.

[Build the logger](#quick-start) · [Run tree chat](#3-run-tree-chat-instead) · [Parts](#bill-of-materials) · [Explore the data](docs/data/README.md)

## Fall 2026 results

| Capability or experiment | Result |
|---|---|
| Three-plant voltage monitoring | 4,620 sample sets (13,860 individual tree readings) over 24 hours, with zero missed slots reported |
| Resistive characterization | Five load values, three trials per value; highest calculated group-mean power **13.851 nW (provisional)** at 1 kΩ |
| Direct meter follow-up (1 MΩ) | 31.4 mV initially, 17.6 mV at one minute, 5.9 mV at five minutes; calculated power decreased **96.5%** |
| Capacitor comparison | Nominal 1,000 µF: 5.5 → 10.1 mV connected, 5.5 → 6.9 mV disconnected over 30 minutes |
| Combined logging | TREE_01: 4,576 records, November 16–19. Five-second delay; typically 5–6 seconds between rows. |
| Tree chat | [Sensor question](docs/integrated.md#checkoff-question) via terminal; Granite 4.1 3B on UNO Q Linux responded in about three minutes |
| Voice playback | Reply pasted into Piper and heard through headphones on the Media Carrier |

![Signed voltage estimates over the 24-hour three-plant recording](docs/images/24h-voltage.png)

*October 28–29. Time-weighted trunk-minus-soil voltages averaged **+136.91 mV** for the yucca and **−211.10 mV** and **−275.31 mV** for the spruces. These are uncalibrated ADC estimates. Time weighting accounts for the faster sampling during the first half hour.*

[Experimental results and controls](docs/testing-and-results.md) · [Original measurements](docs/data/README.md)

## How tree chat works

```mermaid
flowchart TD
  A[Soil A0 and electrode A1] --> C[UNO Q microcontroller]
  B[AHT20 and LTR390 over I²C] --> C
  C -->|RouterBridge| D[Python on UNO Q Linux]
  D --> E[trees_log.csv]
  E -->|Latest five rows| F[Flask /observe]
  T[Terminal question] --> F
  F --> G[Local Ollama · Granite 4.1 3B]
  G --> H[JSON reply and observation CSV]
  H -. Manual copy and paste .-> I[Piper on Linux]
  I --> J[Media Carrier headphones]
```

*The microcontroller collects measurements while Linux handles questions. Each request pairs the question with the five latest records. The operator copies the reply into Piper for playback.*

## Design decisions

| Choice | Why we made it |
|---|---|
| 4 GB UNO Q | Its memory and onboard Linux processor let us run Granite locally without a separate AI computer. |
| Stainless-steel nails with 20 AWG copper leads | We switched to copper extensions after thin leads failed continuity checks. A floating input can mimic a steady signal, so we check every lead with a meter. |
| Three channels on one board | A shared clock makes the voltage traces easy to compare. Since all channels share ground, check each electrode pair independently. |
| Five environmental readings alongside voltage | The model can describe changes in the plant’s surroundings. Saving the measurements as CSV lets you check the reply against the data. |

### Why solar instead of tree power?

**We kept the electrodes for sensing and chose solar with rechargeable storage for the next prototype.** The deciding factor was how much power the electrodes could sustain.

On November 3, the yucca measured 64.2 mV open circuit. With a 1 MΩ resistor connected, power fell from 0.986 nW to 0.0348 nW in five minutes. In a separate 30-minute test, the connected capacitor gained just 27.2 nJ more than the disconnected control.

**Proposed power path:** Solar panel → charger → rechargeable battery → regulator → sensor node

The ANYSOLAR KXOB061K08F-TR is rated at 105.8 mW under standard test conditions. We’ll size the panel and battery using local solar measurements and the node’s daily energy use.

[Detailed methodology and tradeoffs](docs/design-methodology.md) · [Electrical test procedures](docs/electrical-tests.md)

## Bill of materials

| Bench component | Quantity | Recorded cost |
|---|---:|---:|
| Arduino UNO Q (4 GB) | 1 | $79.00 |
| AHT20 | 1 | $4.50 |
| LTR390 | 1 | $4.95 |
| UNO Media Carrier | 1 | $19.25 |
| Soil probe, headphones, breadboard, USB-C cable and jumpers | 1 set | In stock |
| Stainless-steel nails and copper leads | 2 nails and 2 leads per plant | In stock |
| Load resistors and 1,000 µF capacitor | 1 set | In stock |

**New spending: $107.70** before tax and shipping. To budget a complete build, add any in-stock items, plants and tools you need to purchase. The three-plant setup uses a multimeter, a Windows PC and Arduino IDE with UNO Q support.

[Full BOM, resistor values, software and sourcing](docs/bill-of-materials.md)

## Quick start

### 1. Prepare the hardware

Keep the bench dry, secure leads and disconnect USB before wiring. Obtain permission before penetrating plant tissue. Record species, contact material, placement, soil conditions and time.

Place one nail in the trunk and the other in the soil of the same pot. Attach separate 20 AWG copper leads. Label and continuity-check each lead. Meter trunk-to-soil polarity, then the intended ADC input relative to ground; it must remain within the nominal 0–3.3 V range. The logger is **not** input protection. Do not run variable-polarity electrodes unattended without assured safe input limits and appropriate conditioning/protection.

| Plant | Signal lead | Common GND lead |
|---|---|---|
| TREE_01 (yucca) | Trunk → A0 | Soil |
| TREE_02 (spruce 1) | Soil → A1 | Trunk |
| TREE_03 (spruce 2) | Soil → A2 | Trunk |

![Wiring diagram for the three-tree electrode logger](docs/images/three-tree-wiring.svg)

*The spruce leads are reversed to keep the measured inputs positive. The export restores the negative signs so all three traces represent trunk voltage minus soil voltage.*

### 2. Run the one-minute test

1. Open the [three-tree Arduino sketch](firmware/ChatGPTrees_24h_Logger_Complete/ChatGPTrees_24h_Logger_Complete.ino), select **Arduino UNO Q**, verify and upload.
2. Note the COM port, then close Arduino Serial Monitor and Serial Plotter.
3. Launch [START_ChatGPTrees_Logger.cmd](firmware/ChatGPTrees_24h_Logger_Complete/START_ChatGPTrees_Logger.cmd) from its folder on Windows. Enter the port and select **1** for a one-minute capture.
4. Open `Three_Tree_Samples.csv` under `Logs`. Check for three IDs per index, increasing elapsed time and agreement with meter polarity. Recheck continuity if a channel looks disconnected.
5. Save the export before clearing RAM. With safe inputs, select **2** for 24 hours. Keep USB connected and the PC awake. Expect `24H_COMPLETE` and 4,620 sets: one per second for 30 minutes, then every 30 seconds.

[Detailed assembly](docs/build-guide.md) · [Capture and recovery instructions](firmware/ChatGPTrees_24h_Logger_Complete/READ_ME_FIRST.txt)

### 3. Run tree chat instead

1. Export your logs and unplug USB. **Remove the three-plant wiring.** For TREE_01, move the positive electrode signal to A1 and connect the return to GND. Connect the soil probe output to A0 and both digital sensors to the header SDA/SCL bus. Check [power and pin connections](docs/integrated.md) before reconnecting.
2. Follow the [Ollama installation](docs/ollama.md) on UNO Q Linux. Verify `ollama run granite4.1:3b`, then exit with `/bye`. In Arduino App Lab, open [chat_with_tree](apps/chat_with_tree/) and run **Chat_With_Tree**.
3. Wait for five fresh rows in `trees_log.csv`. The AHT20 reports °C and %RH. The LTR390 reports raw light and UV counts. Calibrate the relative moisture scale for your soil.
4. In the app’s terminal environment, use the [request example](docs/integrated.md#run-the-supplied-apps) to ask **“How are you feeling based on your sensor readings?”** Check the JSON reply against the latest readings. The app saves the exchange in `tree_observations.csv`.
5. Set up [Piper and the Media Carrier](docs/voice-setup.md). Paste the reply into the playback command and listen at low volume. [Read the team’s recorded exchange](docs/integrated.md#checkoff-question).

**Voltage check:** Our integrated readings differed from multimeter spot checks by about 1 mV. [Verify the ADC scale](docs/integrated.md#what-each-field-means) on your board before using absolute voltages.

## Documentation

| Task | Guides |
|---|---|
| Understand the project | [Summary](docs/summary.md) · [Design choices](docs/design-methodology.md) · [Constraints and standards](docs/constraints-and-standards.md) |
| Build the hardware | [Parts and tools](docs/bill-of-materials.md) · [Assembly](docs/build-guide.md) · [Sensor setup](docs/sensor-setup.md) |
| Run the software | [Combined logging and chat](docs/integrated.md) · [Voice](docs/voice-setup.md) · [Troubleshooting](docs/troubleshooting.md) |
| Repeat the experiments | [Electrical tests](docs/electrical-tests.md) · [Results](docs/testing-and-results.md) · [Requirements and evidence](docs/verification.md) · [References](docs/references.md) |

[apps/](apps/) contains App Lab projects; [firmware/](firmware/) holds standalone sketches and the Windows utility. Find host scripts in [software/](software/), offline checks in [tests/](tests/) and measurements in [docs/data/](docs/data/).

## Next semester: autonomous outdoor operation

1. Measure daily consumption and solar yield. Size storage for overnight operation before building the PCB and weatherproof housing. Test restart and long-term reliability outdoors.
2. Protect ADC inputs, log raw counts and tree IDs, calibrate each soil mixture and repeat the UV test in sunlight. Use matched soil and electrode controls to investigate signal origin.
3. Automate verified speech playback, then add microphone input.

## Team and acknowledgements

Fall 2026 · Michigan Technological University · [Open Source Hardware Enterprise](https://oshe.io)

Sebastian Stauber, Robert Brownell, Andres Salinas, Noki Heroux and Aidan Tubb. Project advisor: Dr. Shane Oberloier. Related work: OSHE’s [Plant-Saver project](https://github.com/OSHE-Github/Plant-Saver).

## License

See the supplied [GNU GPL v3 license](LICENSE) and applicable third-party terms, including the [Lessac voice model card](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/lessac/medium/MODEL_CARD).
