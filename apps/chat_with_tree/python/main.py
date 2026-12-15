import csv
import os
import threading
import time
from datetime import datetime
from flask import Flask, request, jsonify
import requests
from arduino.app_utils import App, Bridge

# --- Configuration ---
SENSOR_CSV = "trees_log.csv"
OBSERVATION_CSV = "tree_observations.csv"

# If Ollama runs on your PC, replace 127.0.0.1 with your PC's local IP (e.g., 192.168.1.50)
# 11434 was from vibe
OLLAMA_URL = "http://172.20.0.1:11434/api/chat"
MODEL_NAME = "granite4.1:3b"
ROWS_TO_READ = 5

HEADER = [
    "Timestamp",
    "Moisture",
    "Temp",
    "Humidity",
    "Ambient Light",
    "UV",
    "Voltage from Tree"
]

SYSTEM_PROMPT = (
    "You are a living tree being monitored by environmental sensors measuring "
    "soil moisture, temperature, humidity, ambient light, UV, and bio-voltage from your trunk. "
    "Analyze the provided CSV sensor readings and make a brief, grounded observation "
    "about your current state from the first-person perspective of the tree. "
    "Keep it concise (1-3 sentences)."
    "However, if the user asks you more candid questions, just talk as if you are a tree."
)

# Lock to prevent simultaneous read/write conflicts on trees_log.csv
csv_lock = threading.Lock()
flask_app = Flask(__name__)

# --- Initialize Sensor CSV ---
if not os.path.exists(SENSOR_CSV) or os.path.getsize(SENSOR_CSV) == 0:
    with open(SENSOR_CSV, "w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(HEADER)


# --- Arduino Bridge Callback (MCU -> Linux) ---
def sensor_data(moisture, temp, humidity, ambLit, UV, treeVolt):
    timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
    log_entry = [timestamp, moisture, temp, humidity, ambLit, UV, treeVolt]

    with csv_lock:
        with open(SENSOR_CSV, "a", newline="", encoding="utf-8") as file:
            writer = csv.writer(file)
            writer.writerow(log_entry)
            file.flush()

    print(log_entry)


# --- Ollama & Observation Helpers ---
def get_recent_csv_data(filepath, num_rows=30):
    with csv_lock:
        if not os.path.exists(filepath):
            return None
        with open(filepath, mode="r", newline="", encoding="utf-8") as f:
            rows = list(csv.reader(f))
            if len(rows) <= 1:
                return None  # Only header exists, no data yet
            header = rows[0]
            recent = rows[-num_rows:]
            lines = [",".join(header)] + [",".join(r) for r in recent]
            return "\n".join(lines)


def query_ollama(csv_snippet, user_prompt):
    payload = {
        "model": MODEL_NAME,
        "stream": False,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {
                "role": "user",
                "content": f"Recent sensor data:\n{csv_snippet}\n\nRequest: {user_prompt}"
            }
        ]
    }

    print("Sending request to Ollama...", flush=True)
    start = time.monotonic()

    try:
        response = requests.post(
            OLLAMA_URL,
            json=payload,
            timeout=(10, 300)
        )

        print(
            f"Ollama responded in {time.monotonic() - start:.2f} seconds",
            flush=True
        )

        response.raise_for_status()

        return response.json()["message"]["content"].strip()

    except requests.exceptions.RequestException as e:
        print(
            f"Ollama request failed after {time.monotonic() - start:.2f} seconds: {e}",
            flush=True
        )
        raise


def log_observation(prompt_text, observation):
    file_exists = os.path.exists(OBSERVATION_CSV)
    with open(OBSERVATION_CSV, mode="a", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        if not file_exists:
            writer.writerow(["timestamp", "request", "observation"])
        writer.writerow([datetime.now().isoformat(), prompt_text, observation])


# --- Flask HTTP Endpoint ---
@flask_app.route("/observe", methods=["POST"])
def observe():
    data = request.get_json(silent=True) or {}
    user_prompt = data.get("prompt", "How are you feeling right now based on your latest readings?")

    csv_snippet = get_recent_csv_data(SENSOR_CSV, ROWS_TO_READ)
    if not csv_snippet:
        return jsonify({"error": f"No sensor readings available yet in {SENSOR_CSV}"}), 400

    try:
        observation = query_ollama(csv_snippet, user_prompt)
        log_observation(user_prompt, observation)
        return jsonify({"status": "logged", "observation": observation}), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500


def run_flask():
    # use_reloader=False is required when running Flask inside a background thread
    flask_app.run(host="0.0.0.0", port=5000, use_reloader=False)


# --- Startup ---
Bridge.provide("sensor_data", sensor_data)

print("Sensor logger and Ollama server started!")
print(f"Logging sensor data to: {os.path.abspath(SENSOR_CSV)}")

# Launch Flask in a background thread before App.run() blocks the main thread
threading.Thread(target=run_flask, daemon=True).start()

# Keep the Arduino App & Bridge running
App.run()

