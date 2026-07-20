import os
import re

file_path = "lib/features/home/frag_home.dart"

with open(file_path, "r") as f:
    content = f.read()

# Make the manual replacements the user wanted:
content = content.replace("_PartnerPromoCard", "_PartnerStatusWidget")
content = re.sub(r'class _PartnerStatusWidget extends StatelessWidget \{.*?\n\}', '', content, flags=re.DOTALL)
content = re.sub(r'class _PartnerBlobMascot .*?Widget _eye\(double s\) \{.*?\}\n\}', '', content, flags=re.DOTALL)

# Add Builder replacement for WorkoutPlanCard/PregnancyCard
builder_replacement = """          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Builder(
              builder: (context) {
                if (state.isPregnant) {
                  return SizedBox(
                    height: 120,
                    child: PregnancySessionCard(
                      startDate: state.pregnancyStartDate,
                      onTap: () {
                        AnalyticsService.logEvent(
                          eventType: 'open_pregnancy_hub',
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PregnancyHubScreen(state: state),
                          ),
                        );
                      },
                    ),
                  );
                } else if (state.isPostpartum) {
                  return SizedBox(
                    height: 120,
                    child: PostpartumSessionCard(
                      onTap: () {
                        AnalyticsService.logEvent(
                          eventType: 'open_postpartum_hub',
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PostpartumHubScreen(
                              state: state,
                              onTabSelect: onTabSelect,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                } else {
                  return WorkoutPlanCard(
                    onTap: () {
                      AnalyticsService.logEvent(eventType: 'open_yoga_home');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => YogaHomeScreen(state: state),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),"""
old_row = """          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 210,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _WorkoutPlanCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => YogaHomeScreen(state: state),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PregnancyCard(
                      isPregnant: state.isPregnant,
                      startDate: state.pregnancyStartDate,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PregnancyHubScreen(state: state),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),"""
content = content.replace(old_row, builder_replacement)

# Make sure imports are added for AnalyticsService
if "import '../../services/analytics_service.dart';" not in content:
    content = content.replace(
        "import '../partner/act_partner_landing.dart';",
        "import '../partner/act_partner_landing.dart';\nimport '../../services/analytics_service.dart';\nimport '../postpartum/act_postpartum_hub.dart';"
    )

replacements = [
    ("_HeroHeader", "HeroHeader"),
    ("_SuperpowerPill", "SuperpowerPill"),
    ("_PhaseCard", "PhaseCard"),
    ("_PhaseCardState", "PhaseCardState"),
    ("_PetalFlower", "PetalFlower"),
    ("_PregnancySessionCard", "PregnancySessionCard"),
    ("_PostpartumSessionCard", "PostpartumSessionCard"),
    ("_PregnancyCard", "PregnancySessionCard"),
    ("_PostpartumCard", "PostpartumSessionCard"),
    ("_ActionCard", "ActionCard"),
    ("_MoodBlobIcon", "MoodBlobIcon"),
    ("_MoodBlobPainter", "MoodBlobPainter"),
    ("_PartnerStatusWidget", "PartnerStatusWidget"),
]

for old, new in replacements:
    content = re.sub(r'\b' + old + r'\b', new, content)

# Now, we parse and extract classes robustly
import ast
# actually we can just use regex for top level classes!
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

class_bodies = {}
for cls in [c for c_list in files_to_create.values() for c in c_list]:
    # Match class Name ... { ... }
    # To match matching braces, we can use a small python loop
    idx = content.find(f"class {cls}")
    if idx != -1:
        start_brace = content.find("{", idx)
        brace_count = 1
        curr = start_brace + 1
        while brace_count > 0 and curr < len(content):
            if content[curr] == '{': brace_count += 1
            elif content[curr] == '}': brace_count -= 1
            curr += 1
        class_bodies[cls] = content[idx:curr]

for cls, body in class_bodies.items():
    content = content.replace(body, "")

common_imports = """import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/services/analytics_service.dart';
"""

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
            
        if "PregnancySessionCard" in classes:
            f.write("import 'package:bloom/features/pregnancy/act_pregnancy_hub.dart';\n")
        if "PostpartumSessionCard" in classes:
            f.write("import 'package:bloom/features/postpartum/act_postpartum_hub.dart';\n")
        if "PartnerStatusWidget" in classes:
            f.write("import 'package:bloom/features/partner/act_partner_landing.dart';\n")
            f.write("import 'package:bloom/models/partner_model.dart';\n")
            f.write("import 'package:bloom/features/partner/act_waiting_for_partner.dart';\n")

        for cls in classes:
            if cls in class_bodies:
                f.write("\n" + class_bodies[cls] + "\n")

# Add imports to frag_home.dart
# insert after act_postpartum_hub.dart
if "import 'components/hero_header.dart';" not in content:
    content = content.replace(
        "import '../postpartum/act_postpartum_hub.dart';",
        "import '../postpartum/act_postpartum_hub.dart';\n" + "\n".join([
            "import 'components/hero_header.dart';",
            "import 'components/phase_card.dart';",
            "import 'components/action_card.dart';",
            "import 'components/partner_status_widget.dart';",
            "import 'components/mood_blob_icon.dart';",
            "import 'sessions/pregnancy_session_card.dart';",
            "import 'sessions/postpartum_session_card.dart';",
            "import 'package:bloom/features/widgets/yoga_widget.dart';"
        ])
    )

with open("lib/features/home/frag_home.dart", "w") as f:
    f.write(content)

print("Refactoring complete.")
