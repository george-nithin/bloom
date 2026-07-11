import os
import re

base_dir = 'lib/features'
targets = ['theme', 'state', 'models', 'widgets', 'utils']

def process_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # The file has moved from lib/screens/ to lib/features/<feature>/
    # This means relative imports that went up one level `../` now need to go up two levels `../../`
    # Let's just find any import matching `../(theme|state|models|widgets|utils)`
    # Wait, if they were in lib/screens/yoga/, they were already at 2 levels depth.
    # lib/screens/yoga/workout_player_screen.dart -> lib/features/yoga/act_workout_player.dart (still 2 levels deep!)
    # But files in lib/screens/ -> lib/features/<feature>/ changed from 1 level deep to 2 levels deep!
    
    # We can just resolve them absolutely from 'package:bloom/...' or dynamically calculate.
    # Let's dynamically calculate.
    # A relative import `../models/x.dart` in `lib/screens/main.dart` resolved to `lib/models/x.dart`
    # If the file is now in `lib/features/cycle/act_x.dart`, we need `../../models/x.dart`
    
    # The safest way:
    # Just look for all `import '../<target>'` and `import '../../<target>'` and replace them
    # with the correct relative path from the current file to `lib/<target>`
    
    def replacer(match):
        stmt = match.group(0)
        import_path = match.group(1)
        
        # Check if it starts with one of the relative patterns targeting our base folders
        if not import_path.startswith('../'):
            return stmt
            
        # extract the target folder name
        parts = import_path.split('/')
        target_folder = None
        for p in parts:
            if p in targets:
                target_folder = p
                break
                
        if not target_folder:
            return stmt
            
        # calculate correct relative path to `lib/` + remainder
        # remainder is everything from target_folder onwards
        idx = parts.index(target_folder)
        remainder = '/'.join(parts[idx:])
        
        # absolute path of the target
        target_abs = os.path.join('lib', remainder)
        
        # calculate new relative path
        file_dir = os.path.dirname(file_path)
        new_rel = os.path.relpath(target_abs, file_dir).replace(os.sep, '/')
        
        if not new_rel.startswith('.'):
            new_rel = './' + new_rel
        if new_rel.startswith('./') and '/' not in new_rel[2:]:
            new_rel = new_rel[2:]
            
        return f"import '{new_rel}';"

    new_content = re.sub(r"import\s+['\"](\.\./[^'\"]+)['\"];", replacer, content)
    
    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Fixed external relative imports in {file_path}")

for root, _, files in os.walk(base_dir):
    for f in files:
        if f.endswith('.dart'):
            process_file(os.path.join(root, f))
