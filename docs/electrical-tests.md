# Electrical experiments

[Home](../README.md) · [Documentation index](../README.md#documentation)

[Single-tree sketch](../firmware/ChatGPTrees_ArduinoIDE_Voltage_getting/ChatGPTrees_ArduinoIDE_Voltage_getting.ino) · [Bill of materials](bill-of-materials.md) · [Results](testing-and-results.md)

With USB disconnected, configure the single-tree sketch with a verified positive electrode on A0 and its reference on GND; verify both polarity and range before connection. Measure using an independent millivolt-capable DMM where possible. Do not drive the electrode pair with an external supply. Open Serial Monitor at **115200 baud** with **Newline**. Send each command separately. Replace the example local start time with your actual time.

```text
TREE TREE_01
ELECTRODES TRUNK_TO_SOIL
TIME 2026-11-03T10:00:00
CSV ON
START VOLTAGE
```

Record the nominal open-circuit reading with the DMM and send **STOP**. Note whether the ADC was also attached; both the meter and ADC input can load the electrode source. For a load test, measure the resistor first, then connect it **across the two electrode contacts**. Read the DMM across that same resistor. Refresh **TIME**, send **START LOAD 1000000 1** for a 1 MΩ first trial, and record the initial, one-minute and five-minute values. Send **STOP** before changing loads. Repeat with trial IDs 2 and 3; record recovery time and any changes in contact or illumination.

Use **STATUS** to inspect counts, then **EXPORT MIN 0 100** for the first 100 minute summaries and **EXPORT SNAP 0 100** for voltage snapshots. Increase the starting index by 100 for each subsequent page. Save one CSV header and the data rows. Verify your export before resetting the board; the firmware buffer is volatile.

## Capacitor and control tests

For the capacitor comparison, use an independent meter for the documented procedure; the sketch also offers optional A3 capacitor sensing (`CAP ON` and `START CHARGE`), which must stay in the safe analog range. Use the same nominal 1,000 µF capacitor and meter in both runs. Match the initial voltage, observe capacitor polarity, measure every five minutes for 30 minutes with the electrodes connected, then repeat from the matched start with the electrodes disconnected. Keep external supplies off the storage element. Record both curves and calculate the difference in stored-energy change.

For more reliable replication, record load resistance, meter model/input impedance, electrode materials and geometry, soil conditions, test time, prior loading and recovery period. The firewood follow-up ranged from 0.0 to 0.2 on the display (units unspecified in checkoff 1, row 78), but placement and meter resolution were not recorded: replicate with documented contact geometry, meter and conditions rather than treating it as a fully controlled biological baseline.

Manufacturer documentation and numbered references: [References](references.md).
