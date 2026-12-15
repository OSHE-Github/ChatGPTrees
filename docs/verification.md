# Fall 2026 requirements and evidence

[Build the prototype](build-guide.md) · [Results](testing-and-results.md) · [Original requirement wording and assignments](data/requirements.csv)

We used the **Functional Requirements** tab of the project specification, not the earlier PRE REVIEW goals. The team reports completing the functional checkoffs. The evidence below describes what another team can inspect or repeat, not an assigned grade. Checkoff numbers match the numbered workbook tabs.

| ID | What the prototype had to do | Evidence and limits |
|---|---|---|
| 1 | Retain timestamped raw potential measurements for 24 h, at least once a minute, with 1 mV resolution or finer | [4,620 sets](data/ChatGPTrees_24h_Samples_GoogleSheets.csv), three plants, longest gap 30.005 s. Nominal 14-bit step at 3.3 V: 0.201 mV. Not a calibration or accuracy test. Export retains ADC mV, not original integer counts. |
| 2 | Test ≥5 loads, ≥3 trials each; compare V, I and P | [15 original trials and one verification](data/load-trials.csv). [Five-load means](testing-and-results.md) use the original trials only. |
| 3 | Obtain plant signals with an electrode pair | [Wiring and polarity](build-guide.md). The early comparison used stainless contacts; the November integrated sessions used stainless-steel nails with copper leads. Steel leads were tested first; continuity problems led to 20 AWG copper extensions. |
| 4 | Demonstrate ≥30 min net charging with the tree as sole input | [Connected versus disconnected](#storage-test): excess gain of 27.2 nJ. Charging observed; exclusive biological origin not established. |
| 5 | Record at least two environmental measurements alongside voltage | [October 31 example](#combined-log) shows moisture, temperature, humidity, ambient light and UV alongside voltage. |
| 6 | Combine sensor and electrical fields in one timestamped file | [Two November CSVs and acquisition code](integrated.md) document all six fields. The October 31 screenshot is a separate session. |
| 7 | Identify trees and record placement and test setup | Checkoff 7 describes manual ID entry. The [three-tree sketch](../firmware/ChatGPTrees_24h_Logger_Complete/) fixes IDs by pin. The wiring table supplies orientation; exact insertion dimensions and per-file IDs are incomplete. |
| 8 | Save and retrieve ≥2 continuous hours | Checkoff 8 reports successful recovery. The archived 24-hour export can be reopened and checked using the command below. |
| 9 | Build a removable prototype without permanent structural installation | [Bench assembly](images/checkoff/assembly.png). Leads and breadboard detach; trunk contacts still puncture tissue. |
| 10 | Generate an answer from measurements | [Chat app](integrated.md) supplies five recent rows per request. A [selected response](data/tree_observations.csv) is included. |
| 11 | Answer three predefined questions with measured values | The team reports that Shane accepted the [sensor question](integrated.md#checkoff-question) at checkoff. This excerpt documents one qualitative answer, not three numeric answers. The [optional repeat test](ai-check.md) is separate. |
| 12 | Speak at least one model-generated response | [Piper playback](voice-setup.md) is documented. The team copied a model response into Piper. No recording identifies which reply was spoken. |
| 13 | Plot potential against time or an environmental variable | [Signed voltage versus elapsed time](images/24h-voltage.png) meets the time option. No environmental correlation is required. |
| 14 | Document voltage, current, estimated power, limitations and next power design | [November meter readings and derived values](data/ChatGPTrees_Feasibility_GoogleSheets.tsv) support the [solar recommendation](design-methodology.md). |

**Separate goals.** Item 15, independent-server inference, is an optional goal. The quality row calls for reviewer approval, not another sensor test. Neither is recorded here as a scored outcome.

## Check the 24-hour export

From the repository root, run `python tests/check_archive.py` with Python 3. It requires no hardware or third-party packages. The checked-in export is wide (one row per time point); the Windows logger writes three rows per time point. Do not compare row counts without accounting for that difference.

The first 30 minutes contain 1,800 sets, the next 23.5 hours contain 2,820. A simple average gives the first half-hour nearly 39% of the weight instead of about 2%. Use elapsed time for daily means. The workbook summary displays spruce magnitudes; its Data tab and this archive preserve the negative trunk-minus-soil estimates. All six voltage columns, sample indices and elapsed milliseconds agree across the workbook and export to the displayed precision.

## Combined log

![October 31 trees_log showing five environmental fields beside voltage](images/checkoff/combined.png)

At 04:45:25 the first visible row reports moisture 32, temperature 21.42, humidity 37.66, ambient light 18, UV 0 and voltage 51.16. The image omits units and tree ID. Do not assign it to a particular plant, join it to the October 28–29 run, or use it to claim synchronized sampling accuracy. For a repeat, save the original CSV, instrument units, tree ID, timezone, pin map and acquisition script together.

## Storage test

![Connected and disconnected capacitor voltages over 30 minutes](images/checkoff/capacitor.png)

October 18, steel leads, nominal 1,000 µF. Both runs started at 5.5 mV. At minute 30 the connected capacitor reached 10.1 mV versus 6.9 mV disconnected. Subtract the two changes in stored energy, not just the voltages: 0.5 × 0.001 × (0.0101² − 0.0069²) J = 27.2 nJ. The control also rose. The runs were sequential, not simultaneous.

## Load comparison

![October 8 mean power by resistance in microwatts](images/checkoff/load-power.png)

The 1 kΩ group had the highest provisional mean (0.0138511 µW = 13.8511 nW), not the highest voltage. The 8 MΩ group had the highest mean voltage. The separate 1 kΩ verification run at 18:22 is not a fourth observation in the published three-trial mean. October 8 used steel leads; November 3 used copper extensions on stainless contacts. Do not treat those tests as a single controlled sweep.

Source: Fall 2026 Checkoff Spreadsheet, tabs 1–14, and Chat GPTrees Project Specification, Functional Requirements and Feedback. The extracted CSV preserves original requirement wording, including spelling. The photographs and plots are original workbook images.
