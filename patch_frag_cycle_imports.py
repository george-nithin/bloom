with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

content = content.replace("Navigator.push(context, MaterialPageRoute(builder: (context) => const LogHistoryScreen()));", "// Log history")
content = content.replace("Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));", "// Settings")

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
