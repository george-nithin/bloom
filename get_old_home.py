import json
import re

log_path = "/Users/nithin/.gemini/antigravity-ide/brain/1ffdb76e-e71d-4a5a-ae15-77d2ef55713f/.system_generated/logs/transcript_full.jsonl"
file_path = "/Users/nithin/bloom/lib/screens/home_tab.dart"

with open(log_path, "r") as f:
    for line in f:
        try:
            data = json.loads(line)
            if data.get("type") == "VIEW_FILE" and file_path in data.get("content", ""):
                print(f"--- Step {data.get('step_index')} ---")
                print(data.get("content"))
        except:
            pass
