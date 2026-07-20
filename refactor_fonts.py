import os
import re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    original_content = content
    
    # Remove google_fonts import
    content = re.sub(r"import 'package:google_fonts/google_fonts\.dart';\n?", "", content)
    
    # Replace GoogleFonts.outfit with TextStyle
    # GoogleFonts.outfit(color: Colors.white, fontSize: 16) -> TextStyle(color: Colors.white, fontSize: 16)
    content = re.sub(r"GoogleFonts\.outfit\((.*?)\)", r"TextStyle(\1)", content, flags=re.DOTALL)
    content = re.sub(r"GoogleFonts\.outfit\(\)", r"TextStyle()", content)

    # Replace GoogleFonts.caveat with BloomText (or TextStyle with caveat fallback)
    # We will use TextStyle(fontFamily: 'Caveat', ...) for caveat as it's a specific display font
    def caveat_replacer(match):
        args = match.group(1)
        if args.strip():
            return f"TextStyle(fontFamily: 'Caveat', {args})"
        else:
            return "TextStyle(fontFamily: 'Caveat')"

    content = re.sub(r"GoogleFonts\.caveat\((.*?)\)", caveat_replacer, content, flags=re.DOTALL)
    content = re.sub(r"GoogleFonts\.caveat\(\)", r"TextStyle(fontFamily: 'Caveat')", content)
    
    # Fix instances where TextStyle() ends up with a leading comma due to empty first argument if there was one
    # This shouldn't happen with the above regex but just in case
    content = re.sub(r"TextStyle\(\s*,", "TextStyle(", content)

    if content != original_content:
        with open(filepath, 'w') as f:
            f.write(content)
        print(f"Updated: {filepath}")

def main():
    lib_dir = '/Users/nithin/bloom/lib'
    for root, _, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                process_file(os.path.join(root, file))

if __name__ == '__main__':
    main()
