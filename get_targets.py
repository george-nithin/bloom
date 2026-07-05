import json

log_path = "/Users/nithin/.gemini/antigravity-ide/brain/1ffdb76e-e71d-4a5a-ae15-77d2ef55713f/.system_generated/logs/transcript_full.jsonl"
file_path = "/Users/nithin/bloom/lib/screens/home_tab.dart"

with open(log_path, "r") as f:
    for line in f:
        try:
            data = json.loads(line)
            if data.get("type") == "PLANNER_RESPONSE":
                for tc in data.get("tool_calls", []):
                    if tc.get("name") in ("replace_file_content", "multi_replace_file_content"):
                        args = tc.get("args", {})
                        if file_path in args.get("TargetFile", ""):
                            if tc.get("name") == "replace_file_content":
                                print(f"Lines {args.get('StartLine')}-{args.get('EndLine')}:\n{args.get('TargetContent')}\n---\n")
                            else:
                                for chunk in args.get("ReplacementChunks", []):
                                    print(f"Lines {chunk.get('StartLine')}-{chunk.get('EndLine')}:\n{chunk.get('TargetContent')}\n---\n")
        except:
            pass
