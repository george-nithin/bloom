import sys

file_path = 'lib/features/cycle/frag_cycle.dart'

with open(file_path, 'r') as f:
    lines = f.readlines()

# Find the start of the mistakenly appended code
bad_code_start = -1
for i, line in enumerate(lines):
    if "Widget _buildDailyStoriesSection()" in line:
        bad_code_start = i
        break

if bad_code_start != -1:
    widget_code = lines[bad_code_start:]
    lines = lines[:bad_code_start]
    
    # Remove any trailing newlines from lines
    while lines and lines[-1].strip() == "":
        lines.pop()
        
    # The last line should be the closing bracket of _CycleTabState
    if lines[-1].strip() == "}":
        lines.pop()
        
    # Insert widget code and closing bracket
    lines.extend(widget_code)
    lines.append("}\n")
    
    with open(file_path, 'w') as f:
        f.writelines(lines)
    print("Fixed placement of methods")
else:
    print("Could not find the bad code")

