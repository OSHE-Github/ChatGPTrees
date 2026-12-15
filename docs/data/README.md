# Experimental data index

[Home](../../README.md) · [Test results](../testing-and-results.md) · [Reproduce electrical experiments](../electrical-tests.md)

For the additional November logs and their data-quality notes, see [combined measurements](../integrated.md).

The following data files are retained byte-for-byte from the Fall 2026 repository snapshot. File paths were reorganized; values, filenames and source notes were not altered.

| File | Contents and limitations |
|---|---|
| [24-hour sample export](ChatGPTrees_24h_Samples_GoogleSheets.csv) | 4,620 wide-format rows, each containing three ADC channels, elapsed time, sign convention and quality flag; nominal, uncalibrated voltages under shared-ground wiring. |
| [Master electrical CSV](<ChatGPTrees_Master_Experimental_Data(2).csv>) | Original electrical experimental records. Empty environmental-data columns do not establish simultaneous readings. |
| [Completed load-test summary](ChatGPTrees_Completed_Load_Test_Summary.csv) | Equal-weight means from three trials per load, with explicit quality notes and units. Power appears in µW; multiply by 1,000 for nW. |
| [Feasibility table](ChatGPTrees_Feasibility_GoogleSheets.tsv) | Direct meter follow-up, 24-hour summary, stated solar reference rating and design recommendation. |
| [October 18 storage and controls](Chat_GPTrees_All_Experiment_Readings_2026-10-18.csv) | Separate capacitor test runs and other recorded readings, with meter-source notes. |
| [LTR390 example CSV](ltr390_log_20261009-152141.csv) · [MATLAB export](ltr390_log_20261009-152141.mat) | Independent light-monitor session, including inferred irradiance (approximate; not electrical solar-panel output). |

The Windows event log and raw plank readings are unavailable. See [November logs and units](../integrated.md) for the separate combined sessions. The [selected response](tree_observations.csv) does not include the five input rows.
