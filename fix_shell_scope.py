import re

with open('lib/features/home/act_shell.dart', 'r') as f:
    content = f.read()

# 1. Remove the switch block from before ListenableBuilder
pattern_switch = r'    // Page switcher\n    Widget bodyContent;\n    switch \(_currentIndex\) \{\n[\s\S]*?    \}\n\n'
match = re.search(pattern_switch, content)
if match:
    switch_block = match.group(0)
    content = content.replace(switch_block, '')
    
    # 2. Insert it inside the builder
    # We also rewrite case 0 in the process to handle the goal properly.
    new_switch_block = '''    // Page switcher
    Widget bodyContent;
    switch (_currentIndex) {
      case 0:
        if (state.isPregnant) {
          bodyContent = PregnancyHubScreen(state: state);
        } else if (state.isPostpartum) {
          bodyContent = PostpartumHubScreen(state: state, onTabSelect: _onTabSelect);
        } else {
          bodyContent = HomeTab(state: state, onTabSelect: _onTabSelect);
        }
        break;
      case 1:
        bodyContent = CycleTab(state: state);
        break;
      case 2:
        bodyContent = ShopTab(state: state);
        break;
      case 3:
        bodyContent = ProfileScreen(state: state, isTab: true);
        break;
      default:
        bodyContent = HomeTab(state: state, onTabSelect: _onTabSelect);
    }
'''

    builder_pattern = r'      builder: \(context, _\) \{\n'
    content = content.replace(builder_pattern, builder_pattern + new_switch_block)
    
    with open('lib/features/home/act_shell.dart', 'w') as f:
        f.write(content)
    print("done")
else:
    print("could not find switch block")

