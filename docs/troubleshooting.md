# Troubleshooting

[Home](../README.md) · [Documentation index](../README.md#documentation)

| Observed issue | What to check |
|---|---|
| `plughw:0,X` returns “Invalid argument” | Use the default playback device with `aplay file.wav`. |
| Package installation reports a signature or date error | Check the system time and network connection, synchronize the clock, and retry. Save the full error and OS version if it persists. |
| Mixer settings reset after reboot | On the documented card-0 configuration, run [the team's playback script](../software/speak.sh). |
| The board disappears after switching Wi-Fi networks | Reboot and test USB connectivity. Check the selected network's device-registration rules. |
| The Windows capture utility times out | Close Serial Monitor and other port users. Check the COM port and follow the bundled [capture recovery procedure](../firmware/ChatGPTrees_24h_Logger_Complete/READ_ME_FIRST.txt). |
| Moisture logger gives no or garbled output | Both sketch and host must use 115200 baud; close other serial clients. |
| LTR390 reports `ERR\|SENSOR_MISSING` | Disconnect power; inspect SDA, SCL, power and ground. Verify sketch uses the same I²C bus as the connected header. |
| ADC reading looks stable even with disconnected leads | Compare against a disconnected-input control and a direct DMM reading; recheck continuity. |
| Export is incomplete after reset | RAM results cannot be reconstructed; keep the USB link and PC awake, save the output and follow the capture recovery guide. |
| No combined rows | Check for an AHT or LTR startup error. Either missing device stops acquisition. Verify the header bus and the app profile. |
| Request refused or HTTP 400 | Run curl inside the Flask network namespace. The manifest publishes no ports. For 400, verify that fresh data exists in the app working directory. |
| HTTP 500 during chat | Check the board with `ollama list`. The [Python app](../apps/chat_with_tree/python/main.py) assumes `172.20.0.1:11434`. Verify that address from the app runtime before changing OLLAMA_URL. The request allows 10 s to connect and 300 s for reads. |
