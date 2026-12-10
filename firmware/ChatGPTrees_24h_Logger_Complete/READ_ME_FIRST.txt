SERIAL CONNECTION FIX (revised Oct 29, 2026)
===========================================
The original Windows capture successfully opened COM8 but timed out waiting
for the Arduino to answer STATUS. This version asserts DTR and RTS before
opening COM, waits 4.5 seconds for the board, and retries STATUS 3 times.

The Arduino .ino and the CMD launcher are otherwise unchanged. If the
original Arduino sketch is uploaded, you may simply replace the existing
Capture_ChatGPTrees.ps1 with this revised one; no re-upload is required.

If this revised capture still says 'No STATUS', close it, open Arduino IDE
Serial Monitor with 115200 baud and Newline, and send STATUS. If the board
responds, send a screenshot of the exact reply; if not, verify the latest
.ino has been uploaded, board package, selected port and serial transport.

Do not start a 24h unattended measurement unless the plant electrode analog
voltages are verified to remain in the safe 0--3.3 V range relative to GND.

Chat GPTrees -- Arduino UNO Q + automatic Windows CSV logger
============================================================

CONTENTS
  ChatGPTrees_24h_Logger_Complete.ino  Arduino C++ sketch
  START_ChatGPTrees_Logger.cmd        Windows launcher (double click)
  Capture_ChatGPTrees.ps1            Windows PowerShell serial capture
  READ_ME_FIRST.txt                  This guide

NO PYTHON OR PAID PROGRAMS REQUIRED.
Works with built-in Windows PowerShell 5.1 and a working Arduino USB COM port.

FINAL WIRING AS TESTED
  TREE_01 Yucca:   trunk electrode -> A0, soil electrode -> GND
  TREE_02 Spruce: soil electrode  -> A1, trunk electrode -> GND
  TREE_03 Spruce: soil electrode  -> A2, trunk electrode -> GND
  Both UNO Q GND pins share the same electrical node. This is NOT
  three electrically isolated plant measurements.

SAFETY
  The UNO Q analog pins cannot accept a negative voltage or >3.3 V.
  Verify polarity and range with the multimeter under final wiring.
  Electrode polarity can drift overnight; software will not protect
  the board if a signal moves below 0 V. Input conditioning/protection
  would be necessary for a guaranteed-safe unattended experiment.

HOW TO START
  1. Open the .ino in Arduino IDE (or copy it into your existing .ino).
  2. Select Arduino UNO Q, Verify, and Upload the sketch.
  3. Observe COM port in Arduino IDE > Tools > Port.
  4. CLOSE Arduino Serial Monitor/Plotter. Only ONE application can
     own the serial COM port at any one time.
  5. Double-click START_ChatGPTrees_Logger.cmd in its folder.
  6. Enter COM port (e.g., COM5) and choose 1 for a 60-second test.
  7. Test will automatically stop, export from buffer, and save CSV.
  8. Open its Logs\...\Three_Tree_Samples.csv in Excel/Sheets.
  9. To run the real 24-hour session, launch again and choose 2.
     The logger automatically sends TIME, CSV ON, START VOLTAGE
     for an EMPTY Arduino buffer, or attaches to a running test.

IMPORTANT BEFORE THE FULL RUN
  The TEST run leaves Arduino RAM populated until reset/clear.
  After verifying and saving your test CSV, upload the sketch again
  to start with a clean empty buffer, OR open Arduino Serial Monitor,
  type CLEAR YES, then CLOSE Serial Monitor before launching again.
  The 24h launcher will NOT silently delete an existing buffer.

DATA FILES
  Logs\YYYYMMDD_HHMMSS_fff_24H\Three_Tree_Samples.csv
  Logs\...\Session_Events.txt
  Logs\...\Experiment_Notes.txt
  Logs\...\Missing_Rows.txt (only if recovery failed)

Every sample line is flushed to the CSV file immediately, not just
stored in Arduino RAM. Session_Events records commands and warnings.
A PC-side capture loss may be repairable if the UNO Q has not reset:
when the Arduino stops, the PC retrieves ALL buffered sets using EXPORT
and skips duplicate rows. If MCU resets, its RAM is gone and recovery
cannot reconstruct the missing measurement data.

Keep Windows awake, the COM link open, and the Arduino powered. The
computer and USB cable must remain connected to stream data. The
computer may sleep/reboot for other reasons; preventing system sleep
is your responsibility (Settings > System > Power & battery).

SAMPLING
  1 sample set / second during first 30 minutes, each set = 3 trees.
  1 sample set / 30 seconds for the remaining 23.5 hours.
  About 4620 sets (13,860 tree rows) if none are missed.

CSV DETAILS
  adc_input_mV: nominal 14-bit ADC input reading relative to GND.
  signed_trunk_soil_est_mV: + for TREE_01; - for TREE_02 and TREE_03,
     reflecting the FINAL ELECTRODE ORIENTATION. These are NOMINAL
     UNCALIBRATED SIGNED ESTIMATES, not independently calibrated values.
  If raw ADC is near 0 or full-scale, signed estimate is BLANK.
  quality_flag records ADC floor, rail, or uncalibrated estimate.
  elapsed_ms: actual Arduino elapsed time, independent of PC clock.
  start_local: label set from Windows clock (not RTC-synchronized).
  sample_index: one index per time point, shared by three plants.

INTERPRETATION
  Stable ADC numbers do not alone demonstrate tree-generated power.
  Electrode metals, moisture, connections, load, and shared grounds
  influence the observed electrical potential. Log those as limitations.
  The Logger is a measurement recorder, not input protection or a
  differential measurement circuit.

OPTIONAL MANUAL SERIAL COMMANDS (115200, Newline)
  TIME 2026-10-29T00:30:00
  CHECK
  WATCH ON
  WATCH OFF
  CSV ON
  CSV OFF
  START VOLTAGE
  STATUS
  STOP
  EXPORT 0 100
  CLEAR YES

IMPORTANT: Serial Monitor does not automatically create a CSV file.
Use the Windows launcher for automatic saving.
