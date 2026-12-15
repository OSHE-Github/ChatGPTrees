# Bill of materials and tools

[Home](../README.md) · [Documentation index](../README.md#documentation)

Quantities below cover one three-plant bench setup; sensor modules can be reused between experiments. USD figures are reference prices recorded December 10, 2026. The four priced lines total **$107.70** before shipping and tax (the team’s reported new spend); remaining items were owned or in stock from a prior-semester project. This is not the total cost to replicate the prototype. Obtain current prices for all needed parts, including test plants, tools and supplies as applicable. Purchase receipts and full replacement prices were not supplied.

| Part or specification | Qty | Use | Reference cost for listed qty |
|---|---:|---|---:|
| Arduino UNO Q, 4 GB [1] | 1 | Shared logger and Linux audio host | $79.00 |
| AHT20 breakout, Adafruit 4566 or compatible [2] | 1 | Air temperature and relative humidity | $4.50 |
| LTR390 breakout, Adafruit 4831 [3] | 1 | UV and ambient light | $4.95 |
| Capacitive soil-moisture probe, v1.2 marking on team photo | 1 | Analog soil channel | Owned / in stock |
| Stainless-steel nails; 20 AWG copper extension leads | 2 contacts and 2 leads per plant | Trunk and soil electrodes; stainless contacts documented in later load testing | Owned / in stock |
| Breadboard, jumpers, USB-C data cable | 1 set | Signal connections, board power and serial capture | Owned / in stock |
| 1 kΩ, 100 kΩ and 1 MΩ resistors | 1, 1 and 8 respectively | Make 2 MΩ or 8 MΩ by reusing 1 MΩ parts in series | Owned / in stock |
| 1,000 µF capacitor | 1 | Thirty-minute storage test | Owned / in stock |
| Arduino UNO Media Carrier, ASX00083 [7] | 1 | Audio interface | $19.25 |
| Headphones or powered speaker with 3.5 mm connection | 1 | Playback through the combined jack | Owned / in stock |

The draft amplifier design uses an Adafruit 2130 PAM8302A, a 3 W / 4 Ω speaker and a 3.5 mm terminal block. It awaits bench verification. The USB lavalier microphone and portable battery belong to future voice-input and power experiments.

## Tools and software

| Tool | What to use it for |
|---|---|
| Digital multimeter with DC millivolt, resistance and continuity modes | Check leads with the circuit disconnected. Measure electrode polarity and loaded voltage. The original meter model and input impedance were unrecorded. |
| Windows PC, USB data connection and Windows PowerShell 5.1 | Run the supplied three-tree capture utility and save the CSV. |
| Arduino IDE with UNO Q board support | Select the board and port, verify the selected sketch, and upload it. |
| Python 3 with pyserial and SciPy ([requirements](../software/requirements.txt)) | Capture the separate environmental experiments. |
| SSH client, curl and Ollama | [Run Granite 4.1 3B on the UNO Q](ollama.md). |
| Arduino App Lab terminal, ALSA utilities and Piper | Configure the Media Carrier and play speech from the UNO Q's Linux side. |

The meter, lab computer and other tools were owned or in stock; no additional tool purchases were recorded for this build.

Manufacturer documentation and numbered references: [References](references.md).
