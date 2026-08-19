import re

with open("lib/features/insights/act_self_assessment.dart", "r") as f:
    content = f.read()

# Add imports for thyroid and pelvic floor
if "import '../assessments/repository/thyroid_assessment.dart';" not in content:
    content = content.replace(
        "import '../assessments/repository/pmdd_assessment.dart';",
        "import '../assessments/repository/pmdd_assessment.dart';\nimport '../assessments/repository/thyroid_assessment.dart';\nimport '../assessments/repository/pelvic_floor_assessment.dart';"
    )

# Rename tests to mainTests
content = content.replace("final tests = [", "final mainTests = [")

# Add otherTests definition right after mainTests
other_tests_def = """    ];

    final otherTests = [
      AssessmentData(
        title: "Thyroid Risk",
        subtitle: "Assess potential thyroid imbalances",
        icon: Icons.monitor_weight_outlined,
        accent: const Color(0xFF4DBDB5),
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(
              config: thyroidAssessmentConfig,
              state: widget.state,
            ),
          ),
        ),
      ),
      AssessmentData(
        title: "Pelvic Floor Health",
        subtitle: "Evaluate your pelvic floor strength",
        icon: Icons.accessibility_new_rounded,
        accent: const Color(0xFFE57373),
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(
              config: pelvicFloorAssessmentConfig,
              state: widget.state,
            ),
          ),
        ),
      ),
    ];"""

content = content.replace("      ),", "      ),").replace("    ];", other_tests_def, 1)

# Now update the usages.
# In the Radar chart: final bool hasTakenAny = mainTests.any((t) => t.lastTaken != null) || otherTests.any((t) => t.lastTaken != null);
content = content.replace(
    "final bool hasTakenAny = tests.any((t) => t.lastTaken != null);",
    "final bool hasTakenAny = mainTests.any((t) => t.lastTaken != null) || otherTests.any((t) => t.lastTaken != null);"
)

content = content.replace(
    "itemCount: tests.length,",
    "itemCount: mainTests.length,"
)

content = content.replace(
    "itemBuilder: (ctx, i) => SelfCareCheckCard(data: tests[i]),",
    "itemBuilder: (ctx, i) => SelfCareCheckCard(data: mainTests[i]),"
)

content = content.replace(
    "...tests.map(",
    "...otherTests.map("
)

with open("lib/features/insights/act_self_assessment.dart", "w") as f:
    f.write(content)
