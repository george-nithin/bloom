import re

with open('lib/data/mock_yoga_data.dart', 'r') as f:
    content = f.read()

mock_stats_code = '''  // Mock Analytics Data
  static const int totalYogaMinutes = 190;
  
  static Set<DateTime> get mockCompletedDates {
    final now = DateTime.now();
    final dates = <DateTime>{};
    // Add some random dates in the last 3 months
    for (int i = 0; i < 90; i++) {
      if (i % 3 == 0 || i % 7 == 0) { // arbitrary logic to generate dots
        dates.add(now.subtract(Duration(days: i)));
      }
    }
    // ensure today is not always done just for variation, or add it specifically
    return dates;
  }
'''

# insert before the last brace or just after categories
content = content.replace("class MockYogaData {", "class MockYogaData {\n" + mock_stats_code)

with open('lib/data/mock_yoga_data.dart', 'w') as f:
    f.write(content)
print("done")
