import os
import re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    original_content = content
    
    # Remove fontFamily: 'Outfit', (with optional trailing spaces)
    content = re.sub(r"fontFamily:\s*'Outfit',\s*", "", content)
    # Remove fontFamily: 'Outfit' (without comma, e.g. at the end of TextStyle)
    content = re.sub(r"fontFamily:\s*'Outfit'\s*", "", content)
    
    # After removing, we might have empty TextStyles or hanging commas
    # Example: TextStyle(, fontSize: 14) -> TextStyle(fontSize: 14)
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
