# Combined measurements and tree chat

[Home](../README.md) · [Chat app](../apps/chat_with_tree/) · [Logger only](../apps/sensor_data_collection_and_logging/) · [Playback](voice-setup.md)

Use this path for one plant. The separate three-plant logger uses different pins and measures voltage only. Never wire the two configurations together.

## Single-plant wiring

```mermaid
flowchart LR
  M[Soil probe OUT] --> A[A0]
  T[Positive electrode] --> B[A1]
  G[Electrode return] --> H[Common GND]
  X[AHT20] --- S[Header SDA and SCL]
  Y[LTR390] --- S
  V[3.3 V and GND] --- X
  V --- Y
  V --- Z[Soil probe supply and return]
```

*UNO Q header connections. Use 3.3 V compatible modules. Connect SDA to SDA and SCL to SCL on both breakouts. The default Wire bus is not the onboard Wire1 connector.*

## Run the supplied apps

1. Disconnect power before rewiring. Connect the moisture output to A0 and the verified positive electrode lead to A1 with its return on GND. Follow the [input limits and polarity checks](build-guide.md). Record the actual tree ID, electrode orientation and soil type separately. Connect both AHT20 and LTR390 to the default I²C bus as in [sensor setup](sensor-setup.md).
2. Use one app folder at a time in the UNO Q App Lab environment. Keep app.yaml, sketch and python together. Select the UNO Q target if required (the supplied sketch profile has no explicit FQBN). Both apps use the same sketch. If either I²C device fails initialization, the sketch stops before logging.
3. Start the logger or chat app. The sketch reads six fields sequentially, sends them via RouterBridge to Linux and waits five seconds. The team chose the five-second delay as a practical bench setting, not an optimized interval. Conversion and averaging make most recorded intervals five or six seconds. Python records a local timestamp on receipt, not a simultaneous hardware timestamp. Look for trees_log.csv in the working directory. Archive each session before reuse; the code appends rows.
4. With [Ollama and Granite 4.1 3B](ollama.md) installed on the UNO Q, select **Chat_With_Tree** in Arduino App Lab and click **Run**. The app starts logging and launches its question endpoint. No separate Python launch or interactive Ollama chat is needed. If inference fails, check that the [configured endpoint](../apps/chat_with_tree/python/main.py) reaches Ollama on the board from the app runtime.
5. To test a question manually after five fresh readings, use the example below from the Flask network namespace. This sends a question to the running app; typing in the serial monitor does not. The manifest lists no published ports.

```bash
curl -X POST http://127.0.0.1:5000/observe \
  -H 'Content-Type: application/json' \
  -d '{"prompt":"How are you feeling based on your sensor readings?"}'
```

The endpoint sends the header and last five rows to Ollama, returns JSON and appends the question and answer to tree_observations.csv. Check the answer against those rows. The app does not invoke Piper. Keep this unauthenticated prototype on an isolated test network.

## What the team tested

Both November files came from TREE_01, the yucca cane, using stainless-steel nails and 20 AWG copper leads. This identification comes from the team, not CSV metadata. Do not apply it to the older steel-contact trials. The team recalls about 1 mV difference from a multimeter during integrated testing. This spot check is not a ±1 mV accuracy specification. No paired readings or error bounds are archived.

The team entered the question in a terminal, waited roughly three minutes for a reply, then copied the text into Piper and listened through headphones. Logging and inference requests are handled by the app; speech requires that manual transfer.

## What each field means

| Column | Interpretation |
|---|---|
| Moisture | Relative index. The sketch maps 1023 → 0 and 0 → 100. It does not measure volumetric water content or apply soil-specific endpoints. |
| Temp / Humidity | AHT20 temperature in °C and relative humidity in %RH. |
| Ambient Light / UV | LTR390 raw ALS and UVS counts at gain 3 and 18-bit resolution. Neither lux nor UV index. Do not apply the standalone monitor's labels. |
| Voltage from Tree | Intended mV relative to GND: mean of 100 A1 readings × 3300 / 16383. The sketch does not explicitly set ADC resolution. Confirm the scale before interpreting absolute voltage. |

**Bench checks.** The moisture probe reached its maximum in water and read about 5–15 on the relative scale after an hour of low-heat drying. These observations check response direction, not calibrated soil water content. Soil composition affects the reading. The team found the other sensors broadly consistent with expectations, but limited sunlight prevented a convincing UV check. Of 4,576 archived UV samples, 3,906 were zero, 669 were one and one was three. These are raw counts, not UV index. No controlled UV reference test is documented.

**Calibration for a new soil.** Use the same probe, depth, packing and soil mixture. Record repeated raw A0 counts under defined dry and wet reference conditions. The current CSV lacks raw counts, so temporarily log rawValue before mapping. Average each reference, then use 100 × (raw − dry) / (wet − dry). Reject equal endpoints, flag readings outside the reference interval and repeat after changing soil or probe. This is a proposed relative calibration, not a correction applied to the archived logs.

**ADC check.** The A0 mapping assumes 10 bits while A1 assumes 14 bits. Compare raw counts and the reported mV against a known in-range reference before changing either conversion. The meter check does not establish the ADC configuration or accuracy across its full range.

## What the archive establishes

[Logger CSV](data/sensor_data_collection_and_logging.csv): 3,030 records, November 16–19. [Chat CSV](data/chat_with_tree.csv): 1,546 records, November 19. Both retain the original bytes, including 512 and 175 NUL bytes respectively. Remove NUL bytes only in a working copy before parsing. These are not uninterrupted duration claims. Neither file stores tree ID. Do not merge these sessions with the October voltage run.

## Checkoff question

> How are you feeling based on your sensor readings?

One example from the [November 19 observation log](data/tree_observations.csv), recorded at 15:12:26:

> I’m feeling quite stable with consistent moisture and temperature levels. The slight variations in light and voltage suggest a healthy environment, though I’m slightly more energized as indicated by the rising bio-voltage.

This is a selected exchange, not the complete log. The team reports that Shane accepted the sensor question at checkoff. The response illustrates the tree persona; it does not establish plant health or demonstrate numerical accuracy. The exact five-row input and spoken take were not archived separately.
