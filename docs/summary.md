# Chat GPTrees | Fall 2026 executive summary

Michigan Technological University’s Open Source Hardware Enterprise built a USB-powered prototype to answer two questions: could the potential between a tree and soil supply a monitoring node, and could someone ask that node about its surroundings?

We monitored a yucca and two spruces over 24 hours. The Arduino UNO Q recorded 13,860 nominal voltage readings. Shared grounds and uncalibrated analog inputs limit comparisons between plants. A disconnected input could produce a convincing signal, so we checked continuity and replaced unreliable extensions with copper wire.

The five-load comparison produced a highest provisional group mean of 13.851 nW. In a separate meter test, power across 1 MΩ fell 96.5% in five minutes. A connected capacitor gained 27.2 nJ more than a disconnected control in 30 minutes. The control also rose, and the tests did not isolate biological activity from electrode chemistry. We recommend keeping the electrodes for measurement and evaluating solar power with rechargeable storage instead.

For the second experiment, the microcontroller sent six sensor fields to Linux on the same board. The team collected 4,576 records across separate sessions. Granite 4.1 3B used recent readings to answer a terminal question in roughly three minutes. An operator copied the reply into Piper for headphone playback. The answer demonstrates an interface, not a plant-health assessment.

The team reported $107.70 in new spending, excluding available equipment. Before outdoor deployment, verify the analog scaling, calibrate the soil probe locally, and measure daily energy demand and solar yield. Use those results to size storage and design a protected PCB and enclosure.

[Build instructions](../README.md) · [Results](testing-and-results.md) · [Engineering constraints](constraints-and-standards.md)
