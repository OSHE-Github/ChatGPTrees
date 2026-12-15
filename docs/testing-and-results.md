# Testing and characterization results

[Home](../README.md) · [Documentation index](../README.md#documentation)

## 24-hour voltage monitoring

![Signed trunk-to-soil voltage for the yucca and two spruces across 24 hours](images/24h-voltage.png)

*October 28–29, 2026. All three channels were recorded on a common ground. Values are nominal 14-bit ADC estimates, explicitly flagged `ADC_ONLY_UNCALIBRATED` in the samples; they are not independent calibrated electrode voltages. Spruce signs restore the trunk-minus-soil convention after the leads were reversed. Unequal sample spacing makes the time-weighted mean appropriate for summarizing the whole day.* [Download the samples](data/ChatGPTrees_24h_Samples_GoogleSheets.csv)

| Plant | Samples | Time-weighted mean (mV) | Signed range (mV) |
|---|---:|---:|---:|
| Yucca cane | 4,620 | +136.91 | +85.81 to +168.59 |
| Spruce 1 | 4,620 | −211.10 | −436.70 to −84.60 |
| Spruce 2 | 4,620 | −275.31 | −407.49 to −39.08 |

The reported means can be reproduced from the sample export by holding each signed reading until the next elapsed-time sample, extending the first reading back to time zero and the last reading to 24 hours, then dividing the weighted sum by 86,400,000 ms. This assumes a piecewise-constant signal between samples; it does not add new observations. The range endpoints are rounded from the stored ADC estimates.

## Resistive load sweep — October 8

![Power by load and the two capacitor trials](images/energy.png)

*Left: the lowest resistance produced the highest provisional power. Right: voltage also rose without a tree, so use the difference in energy gains. These were separate experiments; neither establishes sustained output. Electrode polarization could contribute to the decay under load.*

Each row gives an equal-weight average of three trial means. Current and power were derived from the measured resistor voltage using *I = V/R* and *P = V²/R*, with volts and ohms. Power was calculated before averaging. [Load summary](data/ChatGPTrees_Completed_Load_Test_Summary.csv) · [Master electrical CSV](<data/ChatGPTrees_Master_Experimental_Data(2).csv>)

| Load | Voltage (mV) | Current (µA) | Power (nW) |
|---|---:|---:|---:|
| 1 kΩ | 3.588 | 3.5883 | 13.851 |
| 100 kΩ | 5.823 | 0.05823 | 0.346 |
| 1 MΩ | 89.883 | 0.08988 | 8.586 |
| 2 MΩ | 123.119 | 0.06156 | 7.580 |
| 8 MΩ | 176.135 | 0.02202 | 3.878 |

The highest group-mean power occurred at 1 kΩ, where the signal was only a few millivolts. ADC offset matters at that level. At megohm loads, input impedance can influence the circuit. The load groups were tested at different times.

<a id="key-constraint-the-tree-is-a-terrible-battery"></a>

## Key constraint: power under load

**Direct meter follow-up, November 3.** The yucca initially read 64.2 mV open circuit. Across 1 MΩ the reading fell from **31.4 mV** initially to **17.6 mV** at one minute and **5.9 mV** at five minutes. Calculated power fell by **96.5%**. This result drove the decision to pursue solar plus rechargeable storage; the electrode output was not demonstrated to support the node. The reference ANYSOLAR KXOB061K08F cell is rated at 105.8 mW under standard test conditions; local output and the node's energy budget remain to be measured [4].

**Storage and baseline controls.** In the October 18 test, the 1,000 µF capacitor rose from 5.5 to 10.1 mV over 30 minutes with the electrodes connected. The disconnected control rose from 5.5 to 6.9 mV. Using ½CV², the connected run gained about **27.2 nJ** more than the control. The firewood display varied from 0.0 to 0.2 (checkoff 1, row 78; units unspecified); meter resolution and placement for that check were unrecorded, and no separate raw plank log is supplied. These observations leave the contributions of electrode chemistry, soil and living tissue unresolved. [October 18 readings](data/Chat_GPTrees_All_Experiment_Readings_2026-10-18.csv)

## Next experiments

Measure sensor and processor consumption during acquisition, idle time, inference and playback; measure solar output over a representative day before sizing storage. For environmental correlations, log voltage and at least two environmental channels against one clock and tree ID. An independent replication should retain the firmware revision, electrode dimensions, meter model and raw CSV alongside its plot.

Manufacturer documentation and numbered references: [References](references.md).
