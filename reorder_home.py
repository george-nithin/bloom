import re

with open('lib/features/home/frag_home.dart', 'r') as f:
    content = f.read()

# 1. We want to find the section for "Today's Session" which I added at the bottom
session_pattern = r'          // Today\'s Session\n          Padding\(\n            padding: const EdgeInsets\.symmetric\(horizontal: 12\),\n            child: SizedBox\(\n              height: 120, // Reduced height since there\'s no extra heading/images\n              child: Builder\(\n                builder: \(context\) \{\n                  if \(state\.isPregnant\) \{\n                    return _PregnancySessionCard\(\n[\s\S]*?                  \}\n                \},\n              \),\n            \),\n          \),\n\n          const SizedBox\(height: 24\),\n'

match = re.search(session_pattern, content)
if match:
    session_block = match.group(0)
    # Remove it from the bottom
    content = content.replace(session_block, '')
    
    # We want to insert it at the top of children: [
    # Right before _HeroHeader
    header_pattern = r'          // ── Header \+ hero "Period in N days" card ──'
    replacement = session_block + "\n" + header_pattern
    
    content = content.replace(header_pattern, replacement, 1)

# 2. We want to wrap the cycle specific stuff with if (!state.isPregnant && !state.isPostpartum) {
# Wait, it's a list, so we can use spread operator `if (!state.isPregnant && !state.isPostpartum) ...[`
# Actually, since Dart 2.3 we can just use `if (!state.isPregnant && !state.isPostpartum)` before widgets
# Or just wrap the whole cycle block in an `if (...) ...[`
# But let's just do it manually with a regex that replaces the cycle block.

cycle_block_start = r'          // ── Header \+ hero "Period in N days" card ──'
cycle_block_end = r'          // ── Daily Check-in \(Mood\) ──'

# Find the text between them
match_cycle = re.search(f'({cycle_block_start}[\s\S]*?)(?=          // ── Daily Check-in \(Mood\) ──)', content)
if match_cycle:
    cycle_content = match_cycle.group(1)
    # Replace it with if (!state.isPregnant && !state.isPostpartum) ...[ cycle_content ]
    wrapped_cycle_content = "          if (!state.isPregnant && !state.isPostpartum) ...[\n" + cycle_content + "\n          ],\n"
    content = content.replace(cycle_content, wrapped_cycle_content)

with open('lib/features/home/frag_home.dart', 'w') as f:
    f.write(content)

print("done")
