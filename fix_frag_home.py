import re

with open('lib/features/home/frag_home.dart', 'r') as f:
    content = f.read()

# 1. Extract the "Today's Session" block
todays_session_pattern = r'(\s*// Today\'s Session\s*Padding\(\s*padding: const EdgeInsets\.symmetric\(horizontal: 12\),\s*child: SizedBox\(\s*height: 120, // Reduced height since there\'s no extra heading/images.*?\}\),\s*\),\s*\),\s*\n)'
match = re.search(todays_session_pattern, content, re.DOTALL)
if match:
    todays_session_block = match.group(1)
    
    # Remove it from its current position
    content = content.replace(todays_session_block, '')
    
    # Insert it right before the _HeroHeader (after "children: [")
    insert_point_str = r'children: \['
    insert_idx = content.find('children: [', content.find('body: ListView('))
    if insert_idx != -1:
        insert_idx += len('children: [')
        content = content[:insert_idx] + '\n' + todays_session_block + '\n          const SizedBox(height: 24),\n' + content[insert_idx:]

# 2. Make _HeroHeader and PhaseCards conditional
hero_pattern = r'(          // ── Header \+ hero "Period in N days" card ──\s*_HeroHeader\(.*?\),\s*const SizedBox\(height: 44\),\s*// Cycle Phases section\s*Padding\(.*?\),\s*const SizedBox\(height: 12\),\s*// Horizontal Phase Cards\s*SingleChildScrollView\(.*?child: Row\(.*?\]\),\s*\),\s*\),\s*const SizedBox\(height: 30\),)'
hero_match = re.search(hero_pattern, content, re.DOTALL)
if hero_match:
    hero_block = hero_match.group(1)
    wrapped_hero_block = '\n          if (!state.isPregnant && !state.isPostpartum) ...[\n' + hero_block + '\n          ],\n'
    content = content.replace(hero_block, wrapped_hero_block)

# 3. Make "Log Period" action card conditional
log_period_pattern = r'(                _ActionCard\(\s*title: "Log Period",\s*icon: "🩸",\s*color: const Color\(0xFFFFF0F0\),\s*onTap: \(\) \{\s*onTabSelect\(1\); // Navigate to Cycle Tab\s*\},\s*\),)'
log_period_match = re.search(log_period_pattern, content, re.DOTALL)
if log_period_match:
    log_period_block = log_period_match.group(1)
    wrapped_log_period = '\n                if (!state.isPregnant && !state.isPostpartum)\n  ' + log_period_block
    content = content.replace(log_period_block, wrapped_log_period)

with open('lib/features/home/frag_home.dart', 'w') as f:
    f.write(content)
print("done")
