import os
import re

file_path = "lib/features/home/frag_home.dart"

with open(file_path, "r") as f:
    content = f.read()

# We will regex replace the class usages
# Classes to rename:
# _HeroHeader -> HeroHeader
# _SuperpowerPill -> SuperpowerPill
# _PhaseCard -> PhaseCard
# _PhaseCardState -> PhaseCardState
# _PetalFlower -> PetalFlower
# _PregnancySessionCard -> PregnancySessionCard
# _PostpartumSessionCard -> PostpartumSessionCard
# _ActionCard -> ActionCard
# _MoodBlobIcon -> MoodBlobIcon
# _MoodBlobPainter -> MoodBlobPainter
# _PartnerStatusWidget -> PartnerStatusWidget

replacements = [
    ("_HeroHeader", "HeroHeader"),
    ("_SuperpowerPill", "SuperpowerPill"),
    ("_PhaseCard", "PhaseCard"),
    ("_PhaseCardState", "PhaseCardState"),
    ("_PetalFlower", "PetalFlower"),
    ("_PregnancySessionCard", "PregnancySessionCard"),
    ("_PostpartumSessionCard", "PostpartumSessionCard"),
    ("_ActionCard", "ActionCard"),
    ("_MoodBlobIcon", "MoodBlobIcon"),
    ("_MoodBlobPainter", "MoodBlobPainter"),
    ("_PartnerStatusWidget", "PartnerStatusWidget"),
]

for old, new in replacements:
    # Use word boundary to avoid matching partials like __PartnerStatusWidget? Well dart doesn't have that
    content = re.sub(r'\b' + old + r'\b', new, content)

# Now we find the line boundaries for classes
lines = content.split("\n")

class_ranges = {}
current_class = None
start_idx = -1

brace_count = 0
in_class = False

for i, line in enumerate(lines):
    if line.startswith("class "):
        # found a class
        current_class = line.split(" ")[1]
        start_idx = i
        in_class = True
        brace_count = line.count("{") - line.count("}")
    elif in_class:
        brace_count += line.count("{") - line.count("}")
        if brace_count <= 0:
            # End of class
            class_ranges[current_class] = (start_idx, i)
            in_class = False
            current_class = None

print("Found classes:", class_ranges.keys())

# We will build the new files.
# But we need imports. For simplicity, we can include the standard imports
common_imports = """import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/services/analytics_service.dart';
"""

files_to_create = {
    "lib/features/home/components/hero_header.dart": ["HeroHeader", "SuperpowerPill"],
    "lib/features/home/components/phase_card.dart": ["PhaseCard", "PhaseCardState", "PetalFlower"],
    "lib/features/home/components/action_card.dart": ["ActionCard"],
    "lib/features/home/components/partner_status_widget.dart": ["PartnerStatusWidget"],
    "lib/features/home/components/mood_blob_icon.dart": ["MoodBlobIcon"],
    "lib/features/home/painters/mood_blob_painter.dart": ["MoodBlobPainter"],
    "lib/features/home/sessions/pregnancy_session_card.dart": ["PregnancySessionCard"],
    "lib/features/home/sessions/postpartum_session_card.dart": ["PostpartumSessionCard"],
}

# We need to make the directories
os.makedirs("lib/features/home/components", exist_ok=True)
os.makedirs("lib/features/home/painters", exist_ok=True)
os.makedirs("lib/features/home/sessions", exist_ok=True)

# Generate the files
for file_path, classes in files_to_create.items():
    with open(file_path, "w") as f:
        f.write(common_imports)
        
        # Need to import painter for mood blob icon
        if "MoodBlobIcon" in classes:
            f.write("import '../painters/mood_blob_painter.dart';\n")
            f.write("import 'package:bloom/features/widgets/mood_picker.dart';\n")
            f.write("import 'package:bloom/utils/color_utils.dart';\n")
            
        # Any specific imports
        if "PregnancySessionCard" in classes:
            f.write("import 'package:bloom/features/pregnancy/act_pregnancy_hub.dart';\n")
        if "PostpartumSessionCard" in classes:
            f.write("import 'package:bloom/features/postpartum/act_postpartum_hub.dart';\n")
        if "PartnerStatusWidget" in classes:
            f.write("import 'package:bloom/features/partner/act_partner_mode.dart';\n")
            f.write("import 'package:bloom/models/partner_model.dart';\n")

        for cls in classes:
            if cls in class_ranges:
                start, end = class_ranges[cls]
                f.write("\n" + "\n".join(lines[start:end+1]) + "\n")

# Now prepare the new frag_home.dart
# Keep the top part (imports + constants)
# Remove all extracted classes
# Add new imports

top_imports_idx = 0
for i, line in enumerate(lines):
    if line.startswith("class HomeTab "):
        top_imports_idx = i
        break

top_content = "\n".join(lines[:top_imports_idx])

new_imports = """
import 'components/hero_header.dart';
import 'components/phase_card.dart';
import 'components/action_card.dart';
import 'components/partner_status_widget.dart';
import 'components/mood_blob_icon.dart';
import 'sessions/pregnancy_session_card.dart';
import 'sessions/postpartum_session_card.dart';
"""

# Include HomeTab class content
start, end = class_ranges["HomeTab"]
home_tab_content = "\n".join(lines[start:end+1])

# Save new frag_home.dart
with open("lib/features/home/frag_home.dart", "w") as f:
    f.write(top_content)
    f.write(new_imports)
    f.write(home_tab_content)
    f.write("\n")

print("Refactoring complete.")
