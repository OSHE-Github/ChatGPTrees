# Design methodology and tradeoffs

[Home](../README.md) · [Documentation index](../README.md#documentation)

| Design question | Experiment or decision | Consequence for a builder |
|---|---|---|
| How can we tell if the electrodes are connected? | The early overnight ADC run averaged 819.38 mV. A disconnected input averaged 808.59 mV and a grounded input averaged 2.69 mV. Thin extension wires later failed continuity checks. | Use 20 AWG copper extensions. Check each contact with a meter before connecting it. A stable-looking serial reading can come from a floating pin. |
| Can one board monitor three plants? | The yucca signal went to A0. The spruce electrode pairs were reversed at A1 and A2 so the ADC could read positive voltages. | Preserve the wiring label and signed estimate in each record. All pots share the board's ground, so coupling between channels is possible. |
| Does open-circuit voltage translate into usable power? | We measured a resistor sweep, then compared a capacitor connected to the electrodes with a disconnected control. | Select a power source from loaded measurements and energy over time. Size the proposed solar supply after measuring node demand and local sunlight. |
| How should a reader interpret a spoken answer? | A spoken number can be checked against the same saved CSV. The team's playback test used the combined headphone/mic jack. | Keep the source record, tree ID, units, and time window with the answer. A moisture percentage or voltage alone cannot establish plant health. |

## Safety and design constraints

Run the bench setup on a dry surface and keep the board, cable connections, and computer away from watering. Secure leads around the pots. Trunk electrodes penetrate tissue; obtain the plant steward's permission and record placement so repeat measurements can reuse a site. Species, soil chemistry, electrode material and climate can all change the reading. A future deployment needs a local baseline, a weather-resistant assembly and an energy budget. Retaining CSV output alongside speech lets other teams inspect or translate the measurements and reuse existing lab equipment.

## Proposed power architecture (not built)

```mermaid
flowchart TD
  P[Solar panel] --> C[Charge controller]
  C --> B[Protected rechargeable storage]
  B --> R[Regulator]
  R --> N[UNO Q and sensor PCB]
  E[Electrodes] -->|Signal only| N
  N --> A[Local chat and audio]
```

*Proposed outdoor node. The panel supplies energy; the electrodes supply data.*

The local measurement and communication node currently uses USB power. For the next iteration, the intended architecture is solar panel → charger → rechargeable storage → regulator → node. Do not select a charger, battery, converter or protection circuit solely from the panel's nameplate rating. First measure node current during acquisition, idle, inference and playback, record daily panel yield, and establish system efficiency and autonomy requirements. The electrode channel remains an experiment rather than a power supply. See [test results](testing-and-results.md#key-constraint-power-under-load).

## Board and deployment decisions

The team chose the 4 GB UNO Q for its RAM and on-board AI capability. Its Linux processor ran Granite while the microcontroller sampled sensors, avoiding a separate inference computer. The roughly three-minute response time is a team estimate, not a benchmark.

The next semester targets autonomous solar operation on a custom PCB in a protective housing. Measure idle, sensing, inference and audio energy first. Verify daily solar yield and overnight storage before committing to a board layout. Test unattended recovery and weather protection before outdoor deployment.

## Modifying the design

- If monitoring multiple trees independently, evaluate isolated or properly conditioned differential inputs before assuming the present common-ground results represent independent potentials.
- For continuous environmental correlation, combine voltage and calibrated environmental channels into records sharing a clock and tree ID. Preserve raw readings and units.
- For speech, keep a verifiable source record next to every interpreted answer; publish model and handoff configuration before claiming automated interpretation.

Additional extension concepts from the original report: vary Piper pitch and rate with live measurements (including exploratory tree sonification); evaluate independent local inference using Ollama and small models such as Granite, Phi-3 or Gemma on a Pi 5 or mini-PC. These are candidate designs, not confirmed demo configurations. The longer-term concept includes two-way human interaction and tree-to-tree communication.

Manufacturer documentation and numbered references: [References](references.md).

## First-semester design review

For the newer live sensor-to-chat path, see [integrated apps](integrated.md). The optional [archive replay](ai-check.md) uses saved data instead.

The initial proposal emphasized monitoring and local inference. Reviewers asked how to define a meaningful answer, whether the model could serve as the interface, and how to power remote processing. The final specification made these choices testable:

| Choice | Evidence and consequence |
|---|---|
| Tree supply or external supply? | A positive open-circuit voltage did not persist under load. Keep USB for bench tests and evaluate solar plus storage next. |
| Steel or copper leads? | Steel wiring was used in early tests. Failed continuity checks justified copper extensions; this was not a controlled comparison of metal performance. |
| Dedicated dashboard or terminal? | The team used a terminal to ask about recent readings. Piper provided a second way to hear the response without a custom dashboard. |
| Inference at the tree or on a shared host? | The Feedback sheet suggests a relay to a central computer. That could move computing demand off the node but adds a network dependency. Independent hosting is optional; the [documented setup](ollama.md) runs inference on the UNO Q. |

### November prototype

```mermaid
flowchart TD
  A[Soil A0 and tree A1] --> C[UNO Q microcontroller]
  B[AHT20 and LTR390] --> C
  C -->|RouterBridge| D[Chat_With_Tree on UNO Q Linux]
  D --> E[Timestamped sensor CSV]
  E -->|Last five rows plus question| F[Ollama: Granite 4.1 3B on UNO Q]
  F --> G[Reply and observation log]
  G -. Manual copy and paste .-> H[Piper]
  H --> I[Media Carrier audio]
```

Run the [integrated app](integrated.md) after installing Ollama. The October three-tree experiment and optional archived-data replay are separate from this path.
