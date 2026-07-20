with open('lib/features/home/act_shell.dart', 'r') as f:
    content = f.read()

# 1. We replace the switch statement to just be a variable declaration
switch_orig = """    // Page switcher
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
    }"""
content = content.replace(switch_orig, "")

# 2. Add ListenableBuilder AND the switch statement before the Scaffold return
scaffold_orig = "    return Scaffold("
scaffold_replacement = """    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        
        // Page switcher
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

        return Scaffold("""
content = content.replace(scaffold_orig, scaffold_replacement)

# 3. Fix the closing bracket at line 232 which is where `build` originally ended.
end_scaffold = """      ),
    );
  }"""
replacement_end = """      ),
    );
      },
    );
  }"""
# Only replace the FIRST occurrence of the end pattern which corresponds to the end of the Scaffold
content = content.replace(end_scaffold, replacement_end, 1)

with open('lib/features/home/act_shell.dart', 'w') as f:
    f.write(content)
print("done")
