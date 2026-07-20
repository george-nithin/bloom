import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

content = content.replace('title: "Average cycle\nlength",', 'title: "Average cycle\\nlength",')
content = content.replace('title: "Average period\nlength",', 'title: "Average period\\nlength",')

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
