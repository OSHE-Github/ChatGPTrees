
#include <Adafruit_AHTX0.h>
#include <Adafruit_LTR390.h>
#include <Arduino_RouterBridge.h>

Adafruit_AHTX0 aht;
Adafruit_LTR390 ltr;

const int MOISTURE_PIN = A0;
const int TREE_VOLT_PIN = A1;
const int ADC_SAMPLES = 100;
const int ADC_REFERENCE_mV = 3300;
const int ADC_MAX = 16383;

void setup() {
  Serial.begin(115200);

  // Start communication with Linux
  Bridge.begin();

  pinMode(MOISTURE_PIN, INPUT);
  pinMode(TREE_VOLT_PIN, INPUT);

  if (!aht.begin()) {
    Serial.println("Could not find AHT sensor");
    while (1) delay(10);
  }

  if (!ltr.begin()) {
    Serial.println("Could not find LTR sensor");
    while (1) delay(10);
  }

  ltr.setResolution(LTR390_RESOLUTION_18BIT);
  ltr.setGain(LTR390_GAIN_3);
}

void loop() {
  int rawValue = analogRead(MOISTURE_PIN);
  int moisturePercent = map(rawValue, 1023, 0, 0, 100);

  sensors_event_t humidity, temp;
  aht.getEvent(&humidity, &temp);

  ltr.setMode(LTR390_MODE_ALS);
  delay(100);
  uint32_t ambLit = ltr.readALS();

  ltr.setMode(LTR390_MODE_UVS);
  delay(100);
  uint32_t UV = ltr.readUVS();

  uint32_t sum = 0;

  for (int i = 0; i < ADC_SAMPLES; ++i) {
    sum += analogRead(TREE_VOLT_PIN);
    delay(2);
  }

  float avgAdc = (float)sum / ADC_SAMPLES;
  float mV = (avgAdc / ADC_MAX) * ADC_REFERENCE_mV;

  // Send all six readings to the Linux processor
  Bridge.notify(
    "sensor_data",
    moisturePercent,
    (double)temp.temperature,
    (double)humidity.relative_humidity,
    ambLit,
    UV,
    (double)mV
  );

  // Optional: retain serial output for debugging
  Serial.print(moisturePercent);
  Serial.print(",");
  Serial.print(temp.temperature);
  Serial.print(",");
  Serial.print(humidity.relative_humidity);
  Serial.print(",");
  Serial.print(ambLit);
  Serial.print(",");
  Serial.print(UV);
  Serial.print(",");
  Serial.println(mV);

  delay(5000);
}
