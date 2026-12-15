# Build and first run

[Home](../README.md) · [Documentation index](../README.md#documentation)

## 1. Choose the sketch before wiring

| Experiment | Firmware or host files | Analog inputs |
|---|---|---|
| One-plant chat in App Lab | [Combined wiring and software](integrated.md) | A0 soil probe, A1 electrode, both digital sensors on I²C |
| Three-plant run and 60-second checkout | [Three-tree sketch and Windows capture utility](../firmware/ChatGPTrees_24h_Logger_Complete/) | A0 yucca, A1 spruce 1, A2 spruce 2 |
| Single-tree voltage, resistor or capacitor test | [Electrical test sketch](../firmware/ChatGPTrees_ArduinoIDE_Voltage_getting/ChatGPTrees_ArduinoIDE_Voltage_getting.ino) | A0 electrode, A1 optional soil sensor, A3 capacitor sense |
| Soil moisture, air temperature and humidity | [Sensor sketch](../firmware/Moist_Temp_Hum/Moist_Temp_Hum.ino) and [host logger](../software/logger.py) | A0 soil sensor, AHT20 on I²C |
| UV and ambient light | [Light sketch](../firmware/LTR390/LTR390.ino) · [Python monitor](../software/LTR390_Monitor.py) | LTR390 over I²C |

Upload one sketch at a time. All sketches are in matching Arduino IDE folders. Export buffered measurements before switching sketches. The wiring changes between experiments; disconnect power before rewiring. See [sensor setup](sensor-setup.md) and [electrical test procedures](electrical-tests.md) for the separate sketches.

## 2. Connect and verify the electrodes

![Yucca pot showing the routed electrode leads](images/electrodes.jpg)

*Yucca measurement setup. Follow the table for electrical polarity. The original insertion height, soil depth and contact spacing were unrecorded. Measure and photograph those dimensions for your run.*

1. Disconnect the board. Label both ends of the two leads for each plant. Check continuity from the exposed contact to the board end of each extension.
2. Place one contact in the trunk and one in the soil of the same pot. Record the tree ID, species, contact material, placement, moisture conditions and time.
3. Measure DC millivolts with the red meter probe at the trunk and black at the soil. Record the signed reading. Then meter the proposed ADC lead relative to board ground using the wiring below. Verify every input stays within 0–3.3 V. Do not connect a negative or out-of-range input. If polarity drifts, stop and disconnect. The sketch does not protect the analog input; use appropriate input conditioning/protection before unattended operation when polarity cannot be guaranteed.
4. Connect the board as shown. All ground connections in this table share one electrical node.

| Tree | Analog pin and lead | Ground lead | Convert measured magnitude to trunk minus soil |
|---|---|---|---|
| TREE_01, yucca cane | A0 ← trunk | Soil | Positive |
| TREE_02, spruce 1 | A1 ← soil | Trunk | Negative |
| TREE_03, spruce 2 | A2 ← soil | Trunk | Negative |

![Three-tree logger wiring diagram showing the three signal leads and their shared return](images/three-tree-wiring.svg)

*The yucca and spruces use opposite lead orientations. The three return leads meet at the same ground.*

## 3. Capture a minute, then a day

1. Connect USB, select **Arduino UNO Q** and the correct port, then upload the three-tree sketch. Note the COM port and close Serial Monitor and Serial Plotter so the Windows logger can open it.
2. From the sketch folder, run **START_ChatGPTrees_Logger.cmd**. Enter the port and choose **1** for a 60-second test. The utility starts the run, stops it, exports the buffer and saves a session under **Logs**.
3. Open **Three_Tree_Samples.csv** in that session. Look for all three tree IDs at each sample index in the exported per-tree CSV, increasing elapsed time, and the expected orientation on each signed estimate. If a channel looks like the disconnected control, check continuity and repeat the direct meter reading.
4. Save the short run. Follow the bundled instructions to clear the test buffer only after verifying its export. Only proceed if the input range is assured throughout the planned run; launch again and choose **2** for the 24-hour run. Keep the PC awake and USB connected. The firmware samples about once per second for the first 30 minutes and about once every 30 seconds thereafter.
5. At completion, check for **24H_COMPLETE**, the missed-slot count, and one record per tree per index. The Fall 2026 reference has **4,620 sets**. Use Arduino elapsed time for duration; the wall-clock timestamps are estimates. The reported voltages are nominal, uncalibrated ADC estimates; they are not individually calibrated trunk-to-soil voltages. [Capture and recovery instructions](../firmware/ChatGPTrees_24h_Logger_Complete/READ_ME_FIRST.txt)

Manufacturer documentation and numbered references: [References](references.md).
