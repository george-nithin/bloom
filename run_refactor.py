import os
import re

file_path = "lib/features/home/frag_home.dart"

with open(file_path, "r") as f:
    original_content = f.read()

# Make the manual replacements the user wanted:
original_content = original_content.replace("_PartnerPromoCard", "_PartnerStatusWidget")
original_content = re.sub(r'class _PartnerStatusWidget extends StatelessWidget \{.*?\n\}', '', original_content, flags=re.DOTALL)
original_content = re.sub(r'class _PartnerBlobMascot .*?Widget _eye\(double s\) \{.*?\}\n\}', '', original_content, flags=re.DOTALL)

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

content = original_content
for old, new in replacements:
    content = re.sub(r'\b' + old + r'\b', new, content)

# Now, we parse and extract classes.
lines = content.split("\n")
class_ranges = {}
current_class = None
start_idx = -1
brace_count = 0
in_class = False

for i, line in enumerate(lines):
    if line.startswith("class "):
        current_class = line.split(" ")[1]
        start_idx = i
        in_class = True
        brace_count = line.count("{") - line.count("}")
    elif in_class:
        brace_count += line.count("{") - line.count("}")
        if brace_count <= 0:
            class_ranges[current_class] = (start_idx, i)
            in_class = False
            current_class = None

common_imports = """import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

os.makedirs("lib/features/home/components", exist_ok=True)
os.makedirs("lib/features/home/painters", exist_ok=True)
os.makedirs("lib/features/home/sessions", exist_ok=True)

# Generate the files
for file_path, classes in files_to_create.items():
    with open(file_path, "w") as f:
        f.write(common_imports)
        
        if "MoodBlobIcon" in classes:
            f.write("import '../painters/mood_blob_painter.dart';\n")
            f.write("import 'package:bloom/features/widgets/mood_picker.dart';\n")
            f.write("import 'package:bloom/utils/color_utils.dart';\n")
            
        if "PregnancySessionCard" in classes:
            f.write("import 'package:bloom/features/pregnancy/act_pregnancy_hub.dart';\n")
        if "PostpartumSessionCard" in classes:
            f.write("import 'package:bloom/features/postpartum/act_postpartum_hub.dart';\n")
        if "PartnerStatusWidget" in classes:
            f.write("import 'package:bloom/features/partner/act_partner_mode.dart';\n")
            f.write("import 'package:bloom/models/partner_model.dart';\n")
            f.write("import 'package:bloom/features/partner/act_waiting_for_partner.dart';\n")

        for cls in classes:
            if cls in class_ranges:
                start, end = class_ranges[cls]
                f.write("\n" + "\n".join(lines[start:end+1]) + "\n")

extracted_classes = [c for c_list in files_to_create.values() for c in c_list]

new_frag_home_lines = []
skip_until = -1
last_import_index = -1

# First, find where the last import is
for i, line in enumerate(lines):
    if line.startswith("import "):
        last_import_index = i

for i, line in enumerate(lines):
    if i <= skip_until:
        continue

    is_extracted_class_start = False
    for cls in extracted_classes:
        if cls in class_ranges and i == class_ranges[cls][0]:
            is_extracted_class_start = True
            skip_until = class_ranges[cls][1]
            break
            
    if not is_extracted_class_start:
        new_frag_home_lines.append(line)
        if i == last_import_index:
            new_frag_home_lines.append("import 'components/hero_header.dart';")
            new_frag_home_lines.append("import 'components/phase_card.dart';")
            new_frag_home_lines.append("import 'components/action_card.dart';")
            new_frag_home_lines.append("import 'components/partner_status_widget.dart';")
            new_frag_home_lines.append("import 'components/mood_blob_icon.dart';")
            new_frag_home_lines.append("import 'sessions/pregnancy_session_card.dart';")
            new_frag_home_lines.append("import 'sessions/postpartum_session_card.dart';")

with open("lib/features/home/frag_home.dart", "w") as f:
    f.write("\n".join(new_frag_home_lines) + "\n")

print("Refactoring complete.")
