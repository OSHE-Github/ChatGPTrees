/*
  Chat GPTrees - 3 plant 24-hour recorder - Arduino UNO Q

  FINAL WIRING (all grounds electrically common inside UNO Q):
    TREE_01 (Yucca):  trunk -> A0, soil -> GND
    TREE_02 (Spruce): soil  -> A1, trunk -> GND
    TREE_03 (Spruce): soil  -> A2, trunk -> GND

  IMPORTANT: the ADC only accepts 0 .. 3.3 V relative to Arduino GND.
  Before connecting, verify ALL input leads remain within this range.
  A change in electrode polarity can still drive a pin below GND.
  No C++ routine can safely measure a negative pin voltage directly.

  TREE_02/03 are measured in the reverse direction. The signed estimate
  is -adc_input_mV for these two plants. The estimate is NOT calibrated
  or independently validated: do not claim proof of tree-generated power.
  ADC floor readings have an UNKNOWN signed voltage and are left blank.

  First 30m: 1 sample set / second. Remaining 23.5h: 1 / 30 seconds.
  Samples are kept in volatile RAM (up to 4628 sets), AND can be streamed
  to a PC using the companion Windows CSV capture program. Loss of power
  or MCU reset clears the RAM data. A PC connection is not an RTC.
*/
#include <Arduino.h>
#include <stdlib.h>
#include <string.h>

const int TREE_PINS[3] = { A0, A1, A2 };
const char* TREE_IDS[3] = { "TREE_01", "TREE_02", "TREE_03" };
const char* PLANT_NAMES[3] = { "YUCCA_CANE", "SPRUCE_1", "SPRUCE_2" };
const char* WIRING[3] = { "TRUNK_TO_SOIL", "SOIL_TO_TRUNK", "SOIL_TO_TRUNK" };
const int8_t POLARITY[3] = { 1, -1, -1 };

const float ADC_REF_MV = 3300.0f;  // Nominal conversion, not a calibration.
const uint16_t ADC_FULL_SCALE = 16383;
const uint8_t ADC_AVERAGES = 16;

const uint32_t FULL_MS = 24UL * 60UL * 60UL * 1000UL;
const uint32_t FAST_MS = 30UL * 60UL * 1000UL;
const uint32_t FAST_STEP_MS = 1000UL;
const uint32_t SLOW_STEP_MS = 30000UL;
const uint32_t MAX_SETS = FAST_MS / FAST_STEP_MS +
                             (FULL_MS - FAST_MS) / SLOW_STEP_MS + 8;

struct SampleSet {
  uint32_t elapsedMs;
  uint16_t raw[3];
};
SampleSet buffer[MAX_SETS];
uint32_t used = 0;
uint32_t startTick = 0;
uint32_t nextTick = 0;
uint32_t missed = 0;
bool running = false;
bool liveCsv = false;
bool watch = false;
uint32_t lastWatch = 0;
char startLocal[26] = "UNSET";
char command[96];
uint8_t commandLen = 0;

const char* HEADER =
  "record_type,run_id,sample_index,tree_id,plant_name,adc_pin,"
  "orientation,start_local,elapsed_ms,raw_adc,adc_input_mV,"
  "signed_trunk_soil_est_mV,quality_flag";

float toMv(uint16_t raw) {
  return (float)raw * ADC_REF_MV / (float)ADC_FULL_SCALE;
}

const char* quality(uint16_t raw) {
  if (raw <= 2) return "ADC_FLOOR_SIGN_UNDETERMINED";
  if (raw >= 16300) return "ADC_NEAR_3V3_RAIL_CHECK_WIRING";
  return "ADC_ONLY_UNCALIBRATED";
}

uint16_t sampleADC(int pin) {
  (void)analogRead(pin); // Discard reading after multiplexer changes.
  delay(2);
  uint32_t sum = 0;
  for (uint8_t i = 0; i < ADC_AVERAGES; i++) {
    sum += (uint16_t)analogRead(pin);
    delayMicroseconds(250);
  }
  return (uint16_t)((sum + ADC_AVERAGES / 2) / ADC_AVERAGES);
}

void printOne(const SampleSet& s, uint32_t index, uint8_t tree) {
  uint16_t raw = s.raw[tree];
  Serial.print("SAMPLE,");
  Serial.print(startLocal); Serial.print(',');
  Serial.print(index); Serial.print(',');
  Serial.print(TREE_IDS[tree]); Serial.print(',');
  Serial.print(PLANT_NAMES[tree]); Serial.print(",A"); Serial.print(tree);
  Serial.print(','); Serial.print(WIRING[tree]); Serial.print(',');
  Serial.print(startLocal); Serial.print(',');
  Serial.print(s.elapsedMs); Serial.print(',');
  Serial.print(raw); Serial.print(',');
  Serial.print(toMv(raw), 3); Serial.print(',');
  // A zero ADC code gives no signed-voltage information.
  if (raw > 2 && raw < 16300) {
    Serial.print((float)POLARITY[tree] * toMv(raw), 3);
  }
  Serial.print(','); Serial.println(quality(raw));
}

void printSet(uint32_t index) {
  for (uint8_t t = 0; t < 3; ++t) printOne(buffer[index], index, t);
}

void showStatus() {
  Serial.print("# STATUS running="); Serial.print(running ? "YES" : "NO");
  Serial.print(" rows="); Serial.print(used);
  Serial.print(" capacity="); Serial.print(MAX_SETS);
  Serial.print(" missed_slots="); Serial.print(missed);
  Serial.print(" csv="); Serial.print(liveCsv ? "ON" : "OFF");
  Serial.print(" watch="); Serial.print(watch ? "ON" : "OFF");
  Serial.print(" start_local="); Serial.print(startLocal);
  if (running) {
    Serial.print(" elapsed_ms="); Serial.print(millis() - startTick);
  }
  Serial.println();
}

void stopRun(const char* reason) {
  running = false;
  Serial.print("# STOP reason="); Serial.print(reason);
  Serial.print(" rows="); Serial.print(used);
  Serial.print(" missed_slots="); Serial.println(missed);
  Serial.println("# RAM DATA: export/reconcile before reset or power loss.");
}

void startRun() {
  if (running) { Serial.println("# ERROR already running"); return; }
  if (used != 0) {
    Serial.println("# ERROR buffer not empty: EXPORT or back up before CLEAR YES");
    return;
  }
  if (strcmp(startLocal, "UNSET") == 0) {
    Serial.println("# ERROR set TIME YYYY-MM-DDTHH:MM:SS first");
    return;
  }
  watch = false;
  startTick = millis();
  nextTick = 0;
  missed = 0;
  running = true;
  Serial.println("# START 24H session; computer clock used as local timestamp label");
  Serial.println(HEADER);
}

void acquire() {
  if (!running) return;
  uint32_t elapsed = millis() - startTick;
  if (elapsed >= FULL_MS) { stopRun("24H_COMPLETE"); return; }
  if (elapsed < nextTick) return;
  if (used >= MAX_SETS) { stopRun("BUFFER_FULL"); return; }

  while (elapsed >= nextTick + (nextTick < FAST_MS ? FAST_STEP_MS : SLOW_STEP_MS)) {
    nextTick += nextTick < FAST_MS ? FAST_STEP_MS : SLOW_STEP_MS;
    ++missed;
  }

  SampleSet& s = buffer[used];
  s.elapsedMs = millis() - startTick;
  for (uint8_t t = 0; t < 3; ++t) s.raw[t] = sampleADC(TREE_PINS[t]);
  uint32_t index = used;
  ++used;
  if (liveCsv) printSet(index);
  nextTick += nextTick < FAST_MS ? FAST_STEP_MS : SLOW_STEP_MS;
}

void check() {
  if (running) { Serial.println("# CHECK unavailable during acquisition"); return; }
  for (uint8_t t = 0; t < 3; ++t) {
    uint16_t raw = sampleADC(TREE_PINS[t]);
    Serial.print("# CHECK "); Serial.print(TREE_IDS[t]);
    Serial.print(" pin=A"); Serial.print(t);
    Serial.print(" adc="); Serial.print(raw);
    Serial.print(" input_mV="); Serial.print(toMv(raw), 3);
    if (raw > 2 && raw < 16300) {
      Serial.print(" signed_est_mV=");
      Serial.print((float)POLARITY[t] * toMv(raw), 3);
    } else Serial.print(" signed_est_mV=UNKNOWN");
    Serial.print(" quality="); Serial.println(quality(raw));
  }
}

void doExport(uint32_t first, uint32_t count) {
  if (running) { Serial.println("# ERROR STOP first before EXPORT"); return; }
  if (first >= used || count == 0) {
    Serial.println("# ERROR invalid export range"); return;
  }
  if (count > 100) count = 100;
  uint32_t last = first + count;
  if (last < first || last > used) last = used;
  Serial.println(HEADER);
  for (uint32_t i = first; i < last; ++i) printSet(i);
  Serial.print("# EXPORT next_index="); Serial.println(last);
}

void help() {
  Serial.println("# Commands (115200 baud, Newline):");
  Serial.println("# TIME YYYY-MM-DDTHH:MM:SS | CSV ON | CSV OFF");
  Serial.println("# START VOLTAGE | STATUS | STOP | CHECK");
  Serial.println("# WATCH ON | WATCH OFF | EXPORT 0 100 | CLEAR YES");
  Serial.println("# Stream is NOT stored as a Windows file without the PC capture script.");
}

void parseCommand(char* line) {
  char* a = strtok(line, " \t");
  char* b = strtok(nullptr, " \t");
  char* c = strtok(nullptr, " \t");
  if (!a) return;
  if (strcmp(a, "HELP") == 0) { help(); return; }
  if (strcmp(a, "STATUS") == 0) { showStatus(); return; }
  if (strcmp(a, "CHECK") == 0) { check(); return; }
  if (strcmp(a, "TIME") == 0 && b) {
    if (running) { Serial.println("# ERROR cannot set time while running"); return; }
    if (strlen(b) != 19 || b[4]!='-' || b[7]!='-' || b[10]!='T' ||
        b[13]!=':' || b[16]!=':') {
      Serial.println("# ERROR use TIME YYYY-MM-DDTHH:MM:SS"); return;
    }
    strncpy(startLocal, b, sizeof(startLocal)-1);
    startLocal[sizeof(startLocal)-1] = 0;
    Serial.print("# TIME set "); Serial.println(startLocal);
    return;
  }
  if (strcmp(a, "CSV") == 0 && b) {
    if (strcmp(b, "ON") == 0) liveCsv = true;
    else if (strcmp(b, "OFF") == 0) liveCsv = false;
    else { Serial.println("# ERROR CSV ON or CSV OFF"); return; }
    Serial.print("# CSV "); Serial.println(liveCsv ? "ON" : "OFF");
    if (liveCsv) Serial.println(HEADER);
    return;
  }
  if (strcmp(a, "WATCH") == 0 && b) {
    if (strcmp(b, "ON") == 0 && !running) {
      watch = true; lastWatch = millis() - 1000UL;
      Serial.println("# WATCH ON (not saved to RAM)");
    } else if (strcmp(b, "OFF") == 0) {
      watch = false; Serial.println("# WATCH OFF");
    } else Serial.println("# ERROR WATCH ON/OFF only while stopped");
    return;
  }
  if (strcmp(a, "START") == 0 && b && strcmp(b, "VOLTAGE") == 0) {
    startRun(); return;
  }
  if (strcmp(a, "STOP") == 0) {
    if (running) stopRun("MANUAL_STOP");
    else Serial.println("# Not running");
    return;
  }
  if (strcmp(a, "EXPORT") == 0 && b && c) {
    char *e1, *e2;
    unsigned long first = strtoul(b, &e1, 10);
    unsigned long count = strtoul(c, &e2, 10);
    if (*e1 || *e2) Serial.println("# ERROR EXPORT index count");
    else doExport((uint32_t)first, (uint32_t)count);
    return;
  }
  if (strcmp(a, "CLEAR") == 0 && b && strcmp(b, "YES") == 0) {
    if (running) { Serial.println("# ERROR stop first"); return; }
    used = 0; missed = 0;
    Serial.println("# BUFFER CLEARED (RAM data deleted)");
    return;
  }
  Serial.println("# ERROR unknown command; HELP");
}

void receiveCommands() {
  while (Serial.available()) {
    char c = (char)Serial.read();
    if (c == '\r' || c == '\n') {
      if (commandLen) {
        command[commandLen] = 0;
        parseCommand(command);
        commandLen = 0;
      }
    } else if (commandLen < sizeof(command)-1) {
      command[commandLen++] = c;
    } else {
      commandLen = 0;
      Serial.println("# ERROR command too long");
    }
  }
}

void setup() {
  Serial.begin(115200);
  delay(1500);
  analogReadResolution(14);
  Serial.println("# BOOT Chat GPTrees Logger v2 - new MCU session");
  Serial.println("# CAUTION: ground is shared; negative ADC voltage is unsafe");
  Serial.println("# WARNING: RAM and buffered rows erased after MCU reset");
  Serial.println("# SIGNED: TREE_01 normal, TREE_02 and TREE_03 reversed");
  help();
  showStatus();
}

void loop() {
  receiveCommands();
  acquire();
  if (watch && !running && (uint32_t)(millis() - lastWatch) >= 1000UL) {
    lastWatch = millis(); check();
  }
}
