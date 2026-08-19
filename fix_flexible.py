import re

with open("lib/features/yoga/act_yoga_home.dart", "r") as f:
    content = f.read()

# Replace the Flexible with SizedBox
old_part = """                        Flexible(
                          child: Text("""
new_part = """                        SizedBox(
                          width: 100, // Constrain width to avoid overflow
                          child: Text("""

content = content.replace(old_part, new_part)

# Fix the hasImage warning
content = content.replace("final bool hasImage = true; // Always show an image\n    String displayImage", "String displayImage")
content = content.replace("final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;\n    final displayImage", "String displayImage")
# Update the usage of hasImage in _buildTodaysPickCard
content = content.replace("image: hasImage ? DecorationImage(", "image: true ? DecorationImage(")
content = content.replace("illustration: hasImage ? displayImage :", "illustration: true ? displayImage :")


with open("lib/features/yoga/act_yoga_home.dart", "w") as f:
    f.write(content)

