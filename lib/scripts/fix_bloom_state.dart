import 'dart:io';

void main() {
  final dir = Directory('/Users/nithin/bloom/lib/features/yoga');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  final yogaProperties = [
    'exercises',
    'yogaCategories',
    'yogaDailyPlans',
    'yogaWeeklyChallenges',
    'pregnancyYogaWeeks',
    'yogaHistory',
    'yogaSavedSessions',
  ];

  for (final file in files) {
    String content = file.readAsStringSync();
    bool changed = false;

    for (final prop in yogaProperties) {
      final watchPattern = 'context.watch<BloomState>().$prop';
      if (content.contains(watchPattern)) {
        content = content.replaceAll(watchPattern, 'context.watch<YogaState>().$prop');
        changed = true;
      }

      final readPattern = 'context.read<BloomState>().$prop';
      if (content.contains(readPattern)) {
        content = content.replaceAll(readPattern, 'context.read<YogaState>().$prop');
        changed = true;
      }
    }

    if (changed) {
      file.writeAsStringSync(content);
      print('Fixed \${file.path}');
    }
  }
}
