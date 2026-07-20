


class EmojiUtils {
  static const _symptomEmojiMap = {
    'nausea': '🤢',
    'vomit': '🤮',
    'tired': '😴',
    'fatigue': '😴',
    'sleep': '😴',
    'cramp': '⚡',
    'back': '🦴',
    'headache': '🤕',
    'heartburn': '🔥',
    'bloat': '🎈',
    'swell': '🫧',
    'craving': '🍫',
    'mood': '🎭',
    'breast': '💗',
    'dizzy': '💫',
    'constipat': '🚽',
    'spotting': '🩸',
    'appetite': '🍽️',
    'smell': '👃',
    'skin': '✨',
  };

  static const _nutritionEmojiMap = {
    'protein': '🥩',
    'iron': '🥬',
    'calcium': '🥛',
    'water': '💧',
    'hydrat': '💧',
    'folate': '🥦',
    'folic': '🥦',
    'fiber': '🌾',
    'vitamin': '🍊',
    'fruit': '🍎',
    'vegetable': '🥕',
    'omega': '🐟',
    'dairy': '🧀',
    'whole grain': '🍞',
    'sugar': '🍬',
    'caffeine': '☕',
    'fat': '🥑',
  };

  static const _bodyPartEmojiMap = {
    'belly': '🫄',
    'uterus': '🫄',
    'bump': '🫄',
    'breast': '💗',
    'chest': '💗',
    'back': '🦴',
    'hip': '🦴',
    'joint': '🦴',
    'leg': '🦵',
    'ankle': '🦶',
    'foot': '🦶',
    'feet': '🦶',
    'skin': '✨',
    'hair': '💇',
    'nail': '💅',
    'blood': '🩸',
    'heart': '❤️',
    'lung': '🫁',
    'breath': '🫁',
    'stomach': '🍽️',
    'digest': '🍽️',
  };

  static const _hormoneEmojis = ['🧬', '⚗️', '🔬', '💊', '🧪'];

  static String forKeyword(
    String text,
    Map<String, String> map,
    String fallback,
  ) {
    final lower = text.toLowerCase();
    for (final entry in map.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return fallback;
  }

  static String symptom(String text) => forKeyword(text, _symptomEmojiMap, '✨');
  static String nutrition(String text) =>
      forKeyword(text, _nutritionEmojiMap, '🍽️');
  static String bodyPart(String text) =>
      forKeyword(text, _bodyPartEmojiMap, '🌺');
  static String hormone(int index) =>
      _hormoneEmojis[index % _hormoneEmojis.length];
}
