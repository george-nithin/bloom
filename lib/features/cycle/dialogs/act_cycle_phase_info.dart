// lib/screens/cycle/cycle_phase_info.dart
//
// Replaces the hardcoded 28-day assumptions in act_cycle_insight.dart.
// Everything here is derived from the user's OWN cycle length / period length,
// instead of a fixed 28-day cycle.

import 'dart:math' as math;
import 'package:flutter/material.dart';

/// All timing + curve maths for one day of one cycle.
class CycleTiming {
  CycleTiming({
    required this.dayNumber,
    int cycleLength = 28,
    int periodLength = 5,
    int lutealLength = 14,
  }) : cycleLength = math.max(15, cycleLength),
       periodLength = math.min(10, math.max(1, periodLength)),
       _lutealLength = lutealLength;

  /// 1-based. Can exceed [cycleLength] when the period is late.
  final int dayNumber;
  final int cycleLength;
  final int periodLength;
  final int _lutealLength;

  // ---- Ovulation / fertile window ---------------------------------------
  // The luteal phase is fairly constant (~12-14 days); the follicular phase
  // is what varies between people. So ovulation ~= cycleLength - luteal.
  int get ovulationDay => math.min(
    cycleLength - 1,
    math.max(periodLength + 2, cycleLength - _lutealLength),
  );

  /// Fertile window: 5 days before ovulation through ovulation day.
  int get fertileStart => math.max(1, ovulationDay - 5);
  int get fertileEnd => ovulationDay;
  bool get isFertileWindow =>
      dayNumber >= fertileStart && dayNumber <= fertileEnd;

  // ---- Phase --------------------------------------------------------------
  /// Keys match the existing `_phaseData` map in the screen.
  String get phaseKey {
    if (dayNumber <= periodLength) return 'menstruation';
    if (dayNumber < ovulationDay - 1) return 'follicular phase';
    if (dayNumber <= ovulationDay + 1) return 'ovulation';
    if (dayNumber <= cycleLength - 5) return 'early luteal phase';
    return 'late luteal phase';
  }

  // ---- Fertility ----------------------------------------------------------
  String get fertilityLabel {
    final d = dayNumber - ovulationDay;
    if (d >= -2 && d <= 0) return 'Peak';
    if (d >= -5 && d < -2) return 'High';
    if (d == 1) return 'Low';
    if (d < -5) return 'Low'; // before the fertile window
    return 'Very Low'; // after ovulation
  }

  // ---- Next period --------------------------------------------------------
  /// Day 1 of the next cycle is day (cycleLength + 1).
  int get daysUntilNextPeriod => cycleLength + 1 - dayNumber;
  bool get isLate => daysUntilNextPeriod < 0;
  int get daysLate => isLate ? -daysUntilNextPeriod : 0;

  String get nextPeriodLabel {
    final n = daysUntilNextPeriod;
    if (n > 1) return '$n days';
    if (n == 1) return 'Tomorrow';
    if (n == 0) return 'Due today';
    return '$daysLate day${daysLate == 1 ? '' : 's'} late';
  }

  String get nextPeriodSentence {
    final n = daysUntilNextPeriod;
    if (n > 1) return '$n days until next period';
    if (n == 1) return 'Next period expected tomorrow';
    if (n == 0) return 'Next period expected today';
    return 'Period is $daysLate day${daysLate == 1 ? '' : 's'} later than predicted';
  }

  // ---- Progress -----------------------------------------------------------
  /// Real progress through THIS user's cycle (day / cycleLength).
  double get progress => math.min(1.0, math.max(0.0, dayNumber / cycleLength));

  // ---- Hormone curves (typical pattern, scaled to the user's cycle) -------
  // Normalised 28-day reference templates (ovulation = reference day 14).
  static const List<double> _estrogenTemplate = [
    0.15,
    0.15,
    0.15,
    0.16,
    0.17,
    0.20,
    0.25,
    0.35,
    0.50,
    0.70,
    0.90,
    1.00,
    0.60,
    0.30,
    0.25,
    0.30,
    0.35,
    0.40,
    0.50,
    0.60,
    0.65,
    0.60,
    0.50,
    0.40,
    0.30,
    0.20,
    0.15,
    0.15,
  ];
  static const List<double> _progesteroneTemplate = [
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.05,
    0.06,
    0.08,
    0.10,
    0.15,
    0.25,
    0.40,
    0.60,
    0.80,
    0.95,
    1.00,
    0.95,
    0.85,
    0.70,
    0.50,
    0.30,
    0.15,
    0.08,
    0.05,
  ];

  /// Maps a cycle day to a (fractional) index on the 28-day template by
  /// aligning ovulation, so the peak lands on the right day for any length.
  double _templatePos(int day) {
    final d = day.clamp(1, cycleLength).toInt();
    if (d <= ovulationDay) {
      return (d - 1) / (ovulationDay - 1) * 13.0;
    }
    return 13.0 + (d - ovulationDay) / (cycleLength - ovulationDay) * 14.0;
  }

  static double _sample(List<double> t, double pos) {
    final lo = pos.floor().clamp(0, t.length - 1).toInt();
    final hi = math.min(t.length - 1, lo + 1);
    final f = pos - lo;
    return t[lo] + (t[hi] - t[lo]) * f;
  }

  double estrogenOn(int day) => _sample(_estrogenTemplate, _templatePos(day));
  double progesteroneOn(int day) =>
      _sample(_progesteroneTemplate, _templatePos(day));

  List<double> get estrogenCurve =>
      List.generate(cycleLength, (i) => estrogenOn(i + 1));
  List<double> get progesteroneCurve =>
      List.generate(cycleLength, (i) => progesteroneOn(i + 1));

  /// 0-based index of today on the curves (clamped if the period is late).
  int get todayIndex => (dayNumber - 1).clamp(0, cycleLength - 1).toInt();

  /// Population-typical energy for this day. NOT measured from the user.
  double get typicalEnergy =>
      ((estrogenOn(dayNumber) * 0.7) + ((1 - progesteroneOn(dayNumber)) * 0.3))
          .clamp(0.0, 1.0)
          .toDouble();

  // ---- Gentle flags -------------------------------------------------------
  /// Short note shown only when something is worth a clinician's attention.
  String? get attentionNote {
    if (daysLate >= 5) {
      return 'Your period is $daysLate days later than predicted. Cycles vary, '
          "but if this isn't usual for you, a pregnancy test or a chat with a "
          'healthcare professional can help.';
    }
    if (cycleLength < 21 || cycleLength > 35) {
      return 'Cycles shorter than 21 or longer than 35 days are worth '
          'mentioning to a healthcare professional.';
    }
    return null;
  }
}

// ===========================================================================
// Hormone chart — draws the REAL scaled curves and puts the marker on the
// actual day (the old painter used hardcoded points and placed the marker by
// path length, which is not the same as cycle day).
// ===========================================================================
class HormoneChartPainter extends CustomPainter {
  HormoneChartPainter({
    required this.estrogen,
    required this.progesterone,
    required this.todayIndex,
    required this.fertileStartIndex,
    required this.fertileEndIndex,
    required this.pulseValue,
  });

  final List<double> estrogen;
  final List<double> progesterone;
  final int todayIndex;
  final int fertileStartIndex;
  final int fertileEndIndex;
  final double pulseValue;

  static const _estrogenColor = Color(0xFFE85D75);
  static const _progesteroneColor = Color(0xFF7B5EA7);

  @override
  void paint(Canvas canvas, Size size) {
    final n = estrogen.length;
    if (n < 2) return;
    const padY = 8.0;
    final stepX = size.width / (n - 1);
    Offset pt(List<double> v, int i) =>
        Offset(i * stepX, padY + (1 - v[i]) * (size.height - padY * 2));

    // Fertile-window band
    canvas.drawRect(
      Rect.fromLTRB(
        fertileStartIndex * stepX,
        0,
        math.min(n - 1, fertileEndIndex) * stepX,
        size.height,
      ),
      Paint()..color = _estrogenColor.withOpacity(0.07),
    );

    Path smooth(List<double> v) {
      final p = Path()..moveTo(pt(v, 0).dx, pt(v, 0).dy);
      for (int i = 0; i < n - 1; i++) {
        final a = pt(v, i), b = pt(v, i + 1);
        final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
        p.quadraticBezierTo(a.dx, a.dy, mid.dx, mid.dy);
      }
      p.lineTo(pt(v, n - 1).dx, pt(v, n - 1).dy);
      return p;
    }

    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(smooth(estrogen), line(_estrogenColor));
    canvas.drawPath(smooth(progesterone), line(_progesteroneColor));

    // "Today" guide + markers on both curves
    final t = todayIndex.clamp(0, n - 1).toInt();
    final x = t * stepX;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = Colors.grey.withOpacity(0.35)
        ..strokeWidth = 1,
    );
    for (final entry in [
      MapEntry(estrogen, _estrogenColor),
      MapEntry(progesterone, _progesteroneColor),
    ]) {
      final p = pt(entry.key, t);
      canvas.drawCircle(
        p,
        4.5 + pulseValue * 1.5,
        Paint()..color = entry.value,
      );
      canvas.drawCircle(
        p,
        8 + pulseValue * 3,
        Paint()
          ..color = entry.value.withOpacity(0.25 - pulseValue * 0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HormoneChartPainter old) =>
      old.pulseValue != pulseValue ||
      old.todayIndex != todayIndex ||
      old.estrogen != estrogen ||
      old.progesterone != progesterone;
}

// ===========================================================================
// Revised copy. Merge OVER the visual fields in `_phaseData`:
//   return {..._phaseData[key]!, ...?kPhaseCopy[key]};
//
// Length notes: card text is clipped by maxLines, so toolkit/mood/energy
// strings are kept short. `nutrition` (full) is for the bottom sheet,
// `nutritionShort` is for the toolkit card.
// ===========================================================================
const Map<String, Map<String, String>> kPhaseCopy = {
  'menstruation': {
    'title': 'The Menstrual Phase',
    'subtitle': 'The "Winter" of your cycle',
    'description':
        'Your period has started. Estrogen and progesterone are low, and your uterus is shedding its lining.',
    'energy':
        'Often lower. You may want more rest, though some people feel fine.',
    'mood':
        'Quieter and more reflective for many. Some feel relief as PMS eases.',
    'physical':
        "Cramps, back ache and tiredness are common. Pain that disrupts daily life is worth a doctor's visit.",
    'support':
        'Rest when you can. Heat, a warm bath and early nights can ease discomfort.',
    'movement':
        'Gentle walks, stretching or restorative yoga can ease cramps. Go lighter if you feel drained.',
    'nutritionShort':
        'Warm, easy meals with iron-rich foods like lentils, greens or meat, plus vitamin C.',
    'nutrition':
        'Choose warm, easy-to-digest meals such as soups, stews and cooked vegetables. Include iron-rich foods like lentils, beans, leafy greens or meat, and pair plant sources with vitamin C (lemon, tomato, citrus) to help absorption. Drink plenty of water. If cramps are bad, a magnesium-rich snack like nuts or seeds may help.',
    'energyChip': 'Lower Energy',
    'moodChip': 'Quiet Mind',
    'physicalChip': 'Rest & Restore',
    'hormoneNote':
        'Estrogen and progesterone are both low right now. That earlier drop is what started your period.',
  },
  'follicular phase': {
    'title': 'The Follicular Phase',
    'subtitle': 'The "Spring" of your cycle',
    'description':
        'Your ovaries are maturing follicles, one of which will release an egg. Rising estrogen rebuilds the uterine lining.',
    'energy': 'Usually rising. Many people feel lighter and more motivated.',
    'mood': 'Often more upbeat, focused and social, though this varies.',
    'physical':
        'Skin and energy often feel better as estrogen rises. Discharge may turn creamy.',
    'support':
        'A good time to start new projects, plan ahead and catch up with people.',
    'movement':
        'Energy is often higher, so try running, strength training or dance if you feel up to it.',
    'nutritionShort':
        'Fresh, light meals: vegetables, lean protein, whole grains and fermented foods.',
    'nutrition':
        'Lighter, fresh meals tend to feel good now: vegetables, fruit, lean protein or legumes, whole grains and fermented foods like yogurt. Eat enough to fuel more active days.',
    'energyChip': 'Rising Energy',
    'moodChip': 'Upbeat Mind',
    'physicalChip': 'Listen to Your Body',
    'hormoneNote':
        'Estrogen is rising, which often lifts energy and mood as your body prepares for ovulation.',
  },
  'ovulation': {
    'title': 'The Ovulation Phase',
    'subtitle': 'The "Summer" of your cycle',
    'description':
        'Estrogen peaks, an LH surge follows and an egg is released. Your fertile window is the 5 days before ovulation plus ovulation day.',
    'energy': 'Often at its peak, though it varies from person to person.',
    'mood': 'Many people feel more confident and sociable.',
    'physical':
        'Some notice higher libido, clear stretchy discharge or mild one-sided pelvic twinges.',
    'support':
        'A good window for social plans or conversations that matter, if you feel up for it.',
    'movement':
        'Higher-intensity workouts often feel great now. Warm up well and listen to your joints.',
    'nutritionShort':
        'Light meals with fibre-rich vegetables, fruit, seeds and plenty of water.',
    'nutrition':
        'Lighter meals with plenty of vegetables, fruit, whole grains and seeds, plus enough protein and water to support higher activity.',
    'energyChip': 'Peak Energy',
    'moodChip': 'Confident Mind',
    'physicalChip': 'Body Awareness',
    'hormoneNote':
        'Estrogen has peaked and an LH surge is triggering ovulation. This is your most fertile time.',
  },
  'early luteal phase': {
    'title': 'The Early Luteal Phase',
    'subtitle': 'The "Early Autumn" of your cycle',
    'description':
        'After ovulation, the empty follicle becomes the corpus luteum and releases progesterone to maintain the uterine lining.',
    'energy': 'Steady, and may start to level off or turn inward.',
    'mood': 'Often calmer and more focused on finishing tasks.',
    'physical':
        'You might notice mild breast tenderness, appetite changes or slower digestion.',
    'support':
        'Good for focused, solo work: finishing tasks, organizing and planning.',
    'movement':
        'Strength training, pilates or steady cardio all work. Ease off if you feel tired.',
    'nutritionShort':
        'Complex carbs, protein and healthy fats to keep energy and appetite steady.',
    'nutrition':
        'Pair complex carbohydrates (oats, brown rice, sweet potato) with protein and healthy fats to keep energy and appetite steady. Magnesium-rich foods such as nuts, seeds and leafy greens are a good addition.',
    'energyChip': 'Steady Energy',
    'moodChip': 'Focused Mind',
    'physicalChip': 'Stay Grounded',
    'hormoneNote':
        'Progesterone is climbing, which can leave you calmer, a little sleepier and hungrier.',
  },
  'late luteal phase': {
    'title': 'The Late Luteal Phase',
    'subtitle': 'The "Late Autumn" of your cycle (PMS)',
    'description':
        'If there is no pregnancy, the corpus luteum breaks down and hormone levels fall. This drop can bring on PMS symptoms.',
    'energy':
        'Often lower. Tiredness and poorer sleep are common before a period.',
    'mood':
        'Some feel more sensitive, irritable or anxious. Be gentle with yourself.',
    'physical':
        'Bloating, breast tenderness, headaches, acne, cravings and cramping are common.',
    'support':
        'Slow down where you can: prioritise sleep and keep your plans light.',
    'movement':
        'Walking, yoga, pilates or lighter strength work often feel best. Exercise can ease PMS.',
    'nutritionShort':
        'Complex carbs, magnesium-rich foods and water. Go easy on salt and caffeine.',
    'nutrition':
        'Complex carbohydrates (oats, whole grains, sweet potato) can steady energy and cravings. Magnesium-rich foods like nuts, seeds and leafy greens may ease cramps. Less salt may reduce bloating, and less caffeine may help with breast tenderness and sleep. If PMS mood symptoms feel severe, talk to a doctor.',
    'energyChip': 'Low Energy',
    'moodChip': 'Tender Mind',
    'physicalChip': 'Extra Care',
    'hormoneNote':
        'Progesterone and estrogen are dropping, which is what brings on PMS symptoms.',
  },
};

const String kCycleDisclaimer =
    'Every body is unique. These insights show typical patterns, not measured hormone levels, '
    'and predictions are estimates, not contraception. If pain is severe, bleeding is very heavy '
    '(soaking a pad or tampon every hour for several hours), or something feels off, talk to a '
    'healthcare professional.';
