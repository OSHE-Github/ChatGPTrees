
import csv
import os
import time

from arduino.app_utils import App, Bridge

OUTPUT_FILE = "trees_log.csv"

HEADER = [
    "Timestamp",
    "Moisture",
    "Temp",
    "Humidity",
    "Ambient Light",
    "UV",
    "Voltage from Tree"
]

# Create the CSV file and header if necessary
file_empty = (
    not os.path.exists(OUTPUT_FILE)
    or os.path.getsize(OUTPUT_FILE) == 0
)

if file_empty:
    with open(OUTPUT_FILE, "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(HEADER)


# This function receives readings from the Arduino sketch
def sensor_data(moisture, temp, humidity, ambLit, UV, treeVolt):

    timestamp = time.strftime("%Y-%m-%d %H:%M:%S")

    log_entry = [
        timestamp,
        moisture,
        temp,
        humidity,
        ambLit,
        UV,
        treeVolt
    ]

    # Append the new reading to the CSV
    with open(OUTPUT_FILE, "a", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(log_entry)
        file.flush()

    print(log_entry)


# Register the function with the Arduino Bridge
Bridge.provide("sensor_data", sensor_data)

print("Sensor logger started!")
print(f"Logging data to: {os.path.abspath(OUTPUT_FILE)}")

# Keep the Python application running
App.run()
