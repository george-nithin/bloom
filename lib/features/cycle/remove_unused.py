import sys
import os

day_details_path = "/Users/nithin/bloom/lib/features/cycle/act_day_details.dart"
with open(day_details_path, "r") as f:
    content = f.read()

# I will simply delete everything from `bool _hasAnyLogs` to `Widget _buildTimelineSection` (inclusive)
# Let's find the indices.
start = content.find("  bool _hasAnyLogs(DailyLog log) {")
end = content.find("  Widget _buildPregnancyCard() {")
if start != -1 and end != -1:
    content = content[:start] + content[end:]

with open(day_details_path, "w") as f:
    f.write(content)
