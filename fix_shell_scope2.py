import re

with open('lib/features/home/act_shell.dart', 'r') as f:
    content = f.read()

# The user's original switch statement had `PregnancyHubScreen(state: state)` for `case 0:` when `state.isPregnant`.
# We want to keep that EXACT logic, but just wrap the whole `build` content in `ListenableBuilder`.

# Find the start of the `build` method content
build_start_pattern = r'  Widget build\(BuildContext context\) \{\n    final state = widget\.state;\n    \n'
replacement_start = '''  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        
'''

content = content.replace(build_start_pattern, replacement_start)

# Find the end of the `build` method (which was returning Scaffold...)
# The end of the Scaffold was:
#       ),
#     );
#   }

end_pattern = r'      \),\n    \);\n  \}\n'
replacement_end = '''      ),
    );
      },
    );
  }
'''
content = re.sub(end_pattern, replacement_end, content, count=1)

with open('lib/features/home/act_shell.dart', 'w') as f:
    f.write(content)

print("done")
