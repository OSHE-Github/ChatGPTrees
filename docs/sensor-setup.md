# Environmental sensor setup

[Home](../README.md) · [Documentation index](../README.md#documentation)

![Bench assembly with breadboard and capacitive soil probe](images/sensor-rig.jpg)

*Separate environmental-sensor assembly. The long probe at right measures soil moisture. In this sketch its analog output occupies A0, which the voltage sketch uses for the tree.*

## Moisture and AHT20

Wire the moisture module's analog output to A0, use a compatible 3.3 V supply and common ground, and wire AHT20 SDA/SCL to the header bus used by Arduino `Wire`. Install the **Adafruit AHTX0** library and dependencies. Upload [Moist_Temp_Hum.ino](../firmware/Moist_Temp_Hum/Moist_Temp_Hum.ino). At 115200 baud expect three comma-separated values every five seconds: moisture percentage, °C, and %RH. The supplied [host logger](../software/logger.py) now uses 115200 baud to match the sketch. From the repository root install dependencies with `python -m pip install -r software/requirements.txt`, then enter the software folder (`cd software`) and run `python logger.py`; close Serial Monitor first and enter the correct COM port. It appends to **trees_log.txt**. The sketch maps ADC counts to a percentage; calibrate with dry and wet reference samples for your soil.

## Light and UV

Use the header SDA/SCL bus for the supplied `Wire` sketch, plus 3.3 V and ground. The UNO Q's onboard Qwiic connector uses `Wire1` [1]. Install **Adafruit LTR390**, upload [LTR390.ino](../firmware/LTR390/LTR390.ino) and check for `DATA|uvs|als`. Close Serial Monitor, install dependencies with `python -m pip install pyserial scipy`, then run `python LTR390_Monitor.py` from the `software/` directory. Stop with Ctrl+C to finish capture. Compare the generated CSV with the [example light log](data/ltr390_log_20261009-152141.csv). The monitor estimates irradiance from light readings; panel output requires an electrical measurement.

The LTR390 monitor scans for Arduino/USB serial devices; disconnect unrelated serial devices if it opens the wrong one. It estimates UV and irradiance using conversion assumptions in the script; these are not calibrated radiometric or electrical power measurements. The moisture sketch maps ADC counts directly to nominal 0–100% without soil calibration. Separate sketches do not collect synchronized voltage and environmental records.

## Original light subsystem evidence

[Console output](images/light/Example_Monitor_Output.png) · [Bench photograph 1](images/light/PXL_20261009_192401073.jpg) · [Bench photograph 2](images/light/PXL_20261009_192412324.jpg) · [CSV](data/ltr390_log_20261009-152141.csv) · [MATLAB data](data/ltr390_log_20261009-152141.mat). The original sketch, Python aggregation script and presentation examples have been retained under clearer paths; only the misleading LTR290 filenames were changed.

Manufacturer documentation and numbered references: [References](references.md).

## Identify the modules before wiring

| Soil probe | Temperature and humidity | Light and UV |
|---|---|---|
| ![Capacitive probe v1.2](images/checkoff/probe.jpeg) | ![AHT20 breakout](images/checkoff/air.jpeg) | ![LTR390 breakout](images/checkoff/light.jpeg) |
| Analog output to A0 | AHT20 on SDA/SCL | LTR390 on SDA/SCL |

Use the [combined app](integrated.md) to collect all six fields. The checkoff workbook shows a [combined log](verification.md#combined-log), but these standalone programs do not recreate it. Do not wire the soil probe and the yucca electrode to A0 together.
