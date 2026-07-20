import re

with open('lib/features/home/act_shell.dart', 'r') as f:
    content = f.read()

# 1. Always use HomeTab for case 0
case_0_pattern = r'case 0:[\s\S]*?break;'
case_0_replacement = '''case 0:
        bodyContent = HomeTab(state: state, onTabSelect: _onTabSelect);
        break;'''
content = re.sub(case_0_pattern, case_0_replacement, content, count=1)

# 2. Wrap Scaffold in ListenableBuilder
scaffold_pattern = r'    return Scaffold\('
scaffold_replacement = '''    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Scaffold('''
content = content.replace(scaffold_pattern, scaffold_replacement)

# 3. Close ListenableBuilder at the end of the build method
end_pattern = r'    \);\n  \}\n\}'
end_replacement = '''    );
      },
    );
  }
}'''
content = re.sub(end_pattern, end_replacement, content)

# 4. Also remove the font replacements since we should not hardcode Outfit anyway
content = content.replace("fontFamily: 'Outfit',", "")

with open('lib/features/home/act_shell.dart', 'w') as f:
    f.write(content)
print("done")
