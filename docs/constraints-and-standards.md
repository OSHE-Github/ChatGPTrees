# Engineering constraints and standards

[Home](../README.md) · [Documentation index](../README.md#documentation)

- **Public health, safety, and welfare.** Secure leads beside each pot and keep electronics away from irrigation. Meter each ADC input relative to the board's ground before connection. The nominal analog range on this setup is 0–3.3 V [1].
- **Global factors.** Document species, soil, temperature and light for each deployment. The indoor yucca and spruce trials provide a starting point for testing in other climates.
- **Cultural factors.** Ask the plant's steward before placing a trunk contact. Record its position so subsequent builders can reuse the site and minimize additional punctures.
- **Social factors.** Speech makes a result available to someone who cannot see the plot. Keep the CSV, units and time window accessible for readers who prefer text or want to check the answer.
- **Environmental factors.** The trunk electrode penetrates tissue. The plank control established a meter baseline for that setup. The effect of insertion on tree health was not measured.
- **Economic factors.** Four reference-priced items total $107.70 (reported new spend); the remaining items were owned or in stock from a prior-semester project. Builders can likewise reuse a lab computer, meter and headphones. The complete cost depends on the unpriced items in the BOM.

### Standards used

The assembly uses the UNO Q analog input limits [1] and the environmental sensors' I²C interfaces [2], [3]. The [AHT20 datasheet](https://cdn-learn.adafruit.com/assets/assets/000/091/676/original/AHT20-datasheet-2020-4-16.pdf) cites IPC/JEDEC J-STD-020D for reflow (p. 4) and JESD22-A114 and JESD22-A115 for ESD withstand (p. 7). Those specifications apply to the component. The project records do not establish that the team performed reflow qualification, ESD testing or system-level certification.

[Requirements and evidence](verification.md) · Manufacturer documentation and numbered references: [References](references.md).
