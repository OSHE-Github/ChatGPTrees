# ENT4950/60 Project Report Checklist — Chat GPTrees

Capstone companion document for the Fall 2026 project report. Each item cites where the evidence lives: this repository's README section or this document. Answers are stated honestly; gaps are named rather than papered over.

Repository: https://github.com/OSHE-Github/ChatGPTrees
Team: Sebastian Stauber, Robert Brownell, Andres Salinas, Noki Heroux, Aidan Tubb
Sponsor: Dr. Robert Schneider · Advisor: Dr. Shane Oberloier

## ABET requirements

**1. Reviewed relevant industry standards and applied the necessary ones?**
Yes. Datasheet-level standards reviewed and applied (datasheets supplied by the team, Dec 2026):
- IPC/JEDEC J-STD-020D — reflow soldering profile and MSL 1 moisture sensitivity (AHT20 datasheet p. 4)
- JEDEC JESD22-A114 / JESD22-A115 — ESD withstand, human-body ±4 kV and machine-mode ±200 V (AHT20 datasheet p. 7)
- I²C-bus standard — 100 kHz Standard / 400 kHz Fast mode timing used for both environmental sensors (AHT20 datasheet p. 7; LTR390 datasheet pp. 2, 5–6)
- Manufacturer documentation — Arduino UNO Q datasheet (ABX00162/73), LTR390 ALS/UVS measurement conventions, AHT20 calibrated digital output

No formal IEEE/ISO system standard was applied; the above are the component-level standards actually governing the build.

**2. Included a list of the standards used in project documentation?**
Yes. README → *Constraints considered (ABET)* → "Standards used," plus license terms in README → *Sponsors and acknowledgements*.

**3. Design considered public health, safety, and welfare?**
Yes. All measurements are sub-volt, microamp-level DC; no mains power near plants or the public; leads secured against trip hazards; no chemicals applied to living trees; removable electrodes and the wood-plank control show the team tests without damaging living material. (README → *Constraints considered (ABET)*.)

**4a. Global factors?**
Yes. Built entirely from hobby-available, internationally stocked parts (Arduino UNO Q, common I²C sensors); the design is reproducible in any climate, and the tested species (yucca, spruce) span indoor/tropical and temperate contexts.

**4b. Cultural factors?**
Yes. Living trees carry community and stewardship value; the project treats them non-invasively (removable electrodes, no wounding) and makes tree health legible to non-experts rather than reserved to specialists.

**4c. Social factors?**
Yes. The spoken-output design is an accessibility feature: tree condition delivered as natural language, not charts. The open-source release (public GitHub, GPL-3.0) enables educational reuse by other student teams.

**4d. Environmental factors?**
Yes. Non-invasive, removable attachment; no tree damage; investigates a renewable ambient energy source; the team's own feasibility data showed tree harvesting cannot power the node, and the recommended architecture (solar plus storage) avoids extracting energy from living trees. (README → *Methodology in brief* and *Future work*.)

**4e. Economic factors?**
Yes. Hobby-grade bill of materials: four reference-priced items total $107.70 (dated Dec 10, 2026), which is the full new cash outlay; remaining items were owned or in stock from a prior-semester project. Commercial comparable tree sensors (TreeTag-class devices) cost substantially more per node. (README → *Bill of materials*.)

## Project work

**5. One-page Executive Summary readable on its own?**
Yes — see the end of this document.

**6. Clear problem statement?**
Yes. Executive summary, paragraph 1; also README → *Project description*.

**7. Previous work described appropriately (continuation project)?**
Yes. Builds on OSHE's Plant-Saver project (github.com/OSHE-Github/Plant-Saver), credited in README → *Sponsors and acknowledgements*; the tree-voice and LLM-interpretation pipeline is the new Fall 2026 contribution.

**8. Relevant constraints described?**
Yes. README → *Methodology in brief* ("Design constraints" paragraph: safety around water, plant stewardship, species/soil/electrode/climate variability, energy budget), README → *Characterization data* (measured power constraints: peak 13.85 nW loaded power, 96.5% decay in five minutes, vs 105.8 mW rated solar reference), and README → *Known issues and workarounds* (platform constraints: no RTC, Wi-Fi quarantine, ALSA quirks).

**9. Different design options documented before the final design?**
Yes. README → *Methodology in brief* documents the alternatives weighed and tested: electrode-connection verification via floating/grounded controls; single-board three-plant monitoring vs separate nodes; open-circuit voltage vs loaded power and capacitor storage as the basis for power-source selection; spoken answers kept auditable against the saved CSV. The power decision (solar plus storage over tree harvesting) was made on measured evidence.

**10. Recommendations for future work?**
Yes. README → *Future work*: verify the Line Out → PAM8302A → speaker path; microphone input; dynamic tree voice; localized LLM with a published demo configuration; quantified power architecture; multi-tree network; paired environmental logging.

## Project sponsor

**11. Explicit permission from sponsor to share project details?**
The project was sponsored with a public open-source release as the standard OSHE deliverable; explicit confirmation is being obtained from Dr. Schneider (meeting the week of Dec 14, 2026).

## One-page Executive Summary (standalone)

Chat GPTrees is an Open Source Hardware Enterprise project at Michigan Technological University (sponsor: Dr. Robert Schneider; advisor: Dr. Shane Oberloier) investigating two questions: can the tiny electrical potential between a living tree's trunk and the surrounding soil power a sensor node, and can a tree's condition be communicated in plain, spoken language?

The problem. Commercial tree monitors are expensive and report through dashboards aimed at experts. The team asked whether hobby-grade hardware could measure a tree's electrical and environmental state and deliver the result as natural speech, while honestly assessing whether the tree itself could ever power such a node.

What was built. An Arduino UNO Q-based sensor node measures trunk-to-soil voltage at 1 mV resolution alongside soil moisture, temperature/humidity, and UV/light. Readings flow into a single timestamped, tree-identified CSV dataset. A large language model interprets the recorded data, and its answer is spoken through on-device Piper text-to-speech on the UNO Q's Linux side. The full design, firmware, and 24 MB dataset are public at github.com/OSHE-Github/ChatGPTrees (GPL-3.0).

What was measured. A 24-hour, three-plant run captured 13,860 readings with zero missed slots (time-weighted trunk-to-soil means: +136.91, −211.10, −275.31 mV; signs encode wiring convention). Five-load characterization (1 kΩ to 8 MΩ, three trials each) found a best group-mean power of 13.85 nW. A 1 MΩ load decayed 96.5% in five minutes. A capacitor storage test (1000 µF) gained ≈27.2 nJ over its disconnected control in 30 minutes. Floating-input and grounded-input controls (808.59 mV and 2.69 mV) were run to separate real electrode signals from instrumentation artifacts, and a wood-plank control read zero.

The engineering conclusion. In its tested configurations, tree-electrode harvesting produces nanowatts — millions of times less than a small solar cell's 105.8 mW rating — and cannot power the node. The recommended architecture is solar collection with energy storage, with tree harvesting retained as a research question. The voice pipeline demonstrates the communication goal: a tree's own data, spoken aloud, from open hardware a student team can reproduce.

Future work includes verifying the amplified speaker path, microphone input for two-way conversation, a localized LLM on an independent server, and a quantified solar-plus-storage power budget for field deployment.
