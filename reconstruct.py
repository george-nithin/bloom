import re
lines = {}
with open("old_home_chunks.txt", "r") as f:
    for line in f:
        m = re.match(r'^(\d+):\s(.*)', line)
        if m:
            lines[int(m.group(1))] = m.group(2)

with open("home_tab_recovered.dart", "w") as f:
    for i in range(1, 880):
        if i in lines:
            f.write(lines[i] + "\n")
        else:
            f.write(f"// MISSING LINE {i}\n")
