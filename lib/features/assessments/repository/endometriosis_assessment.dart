// lib/features/assessments/repository/endometriosis_assessment.dart

import '../models/answer_option.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';

AssessmentConfig get endometriosisAssessmentConfig {
  return AssessmentConfig(
    id: 'endometriosis',
    title: 'Endometriosis Assessment',
    description:
        'Understand whether your symptoms may be associated with Endometriosis.',
    iconEmoji: '🎗️',
    estimatedTime: '5–8 minutes',
    questions: _questions,
    highRiskInsights: [
      'Discuss these results with a gynecologist or an endometriosis specialist.',
      'Ask specifically about a transvaginal ultrasound — guidelines recommend one even if a pelvic exam looks normal.',
      'A normal scan does not rule out endometriosis — referral may still be appropriate.',
      'Consider tracking your pain levels, bleeding, and bowel/bladder symptoms across 2–3 cycles before your appointment.',
      'Pain management strategies (NSAIDs, hormonal therapy) and, if needed, laparoscopic evaluation may be discussed.',
    ],
    calculateRisk: (answers) {
      int totalScore = 0;
      int maxScore = 0;

      for (final question in _questions) {
        final chosen = answers[question.id] ?? [];
        if (chosen.isEmpty) continue;

        final optionScores = question.options.map((o) => o.riskScore);
        if (optionScores.isNotEmpty) {
          if (question.answerType.name == 'multipleChoice' ||
              question.answerType.name == 'bodyPart') {
            maxScore += optionScores.fold(0, (a, b) => a + b);
          } else {
            maxScore += optionScores.reduce((a, b) => a > b ? a : b);
          }
        }

        for (final chosenId in chosen) {
          final option = question.options
              .where((o) => o.id == chosenId)
              .firstOrNull;
          if (option != null) {
            totalScore += option.riskScore;
          }
        }
      }

      final double ratio = maxScore > 0 ? totalScore / maxScore : 0;
      if (ratio < 0.25) {
        return 'Low';
      } else if (ratio < 0.55) {
        return 'Moderate';
      } else {
        return 'High';
      }
    },
  );
}

const List<Question> _questions = [
  // ── SECTION 1: Medical History ───────────────────────────────────────────
  Question(
    id: 'e1',
    question: 'Have you ever been diagnosed with Endometriosis?',
    description: 'This helps us understand your current situation.',
    botEmoji: '🩺',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e1_yes', label: 'Yes', emoji: '✓', riskScore: 0),
      AnswerOption(id: 'e1_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e1_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 0,
      ),
    ],
    conditionalNext: {
      'e1_yes':
          'e26', // Already diagnosed — skip core screening, jump to family history/lifestyle
    },
    nextQuestionId: 'e2',
  ),

  Question(
    id: 'e2',
    question: 'Are you currently pregnant?',
    botEmoji: '🤰',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e2_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'e2_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e3',
  ),

  Question(
    id: 'e3',
    question: 'Are you currently taking any hormonal medications?',
    description:
        'This includes birth control pills, hormone therapy, or fertility treatments — these can mask or reduce some symptoms.',
    botEmoji: '💊',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e3_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'e3_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e4',
  ),

  // ── SECTION 2: Menstrual Pain (Tier 1 — most specific cluster) ───────────
  Question(
    id: 'e4',
    question:
        'Do you experience severe pelvic pain during your periods (dysmenorrhea)?',
    description: 'Pain that interferes with school, work, or daily activities.',
    botEmoji: '🩸',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(
        id: 'e4_none',
        label: 'None or Mild',
        emoji: '🟢',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'e4_moderate',
        label: 'Moderate',
        emoji: '🟡',
        riskScore: 2,
      ),
      AnswerOption(id: 'e4_severe', label: 'Severe', emoji: '🔴', riskScore: 4),
    ],
    nextQuestionId: 'e5',
  ),

  Question(
    id: 'e5',
    question:
        'Is your period pain relieved by over-the-counter NSAIDs (ibuprofen, naproxen)?',
    description:
        'Pain that does not respond to standard NSAIDs is one of the patterns most strongly linked to endometriosis.',
    botEmoji: '💊',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'e5_relieved',
        label: 'Yes, fully relieved',
        emoji: '✓',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'e5_partial',
        label: 'Partially relieved',
        emoji: '🟡',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'e5_none',
        label: 'Not relieved at all',
        emoji: '🔴',
        riskScore: 4,
      ),
      AnswerOption(
        id: 'e5_na',
        label: "Haven't tried",
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'e6',
  ),

  Question(
    id: 'e6',
    question: 'Has your period pain gotten worse over months or years?',
    botEmoji: '📈',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(
        id: 'e6_yes',
        label: 'Yes, it keeps worsening',
        riskScore: 3,
      ),
      AnswerOption(
        id: 'e6_no',
        label: 'No, it has stayed the same',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'e7',
  ),

  Question(
    id: 'e7',
    question: 'Do you have pelvic pain at times other than your period?',
    description:
        'E.g., chronic lower back or abdominal pain present throughout the month.',
    botEmoji: '🤕',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e7_never', label: 'Never', emoji: '🟢', riskScore: 0),
      AnswerOption(
        id: 'e7_sometimes',
        label: 'Sometimes',
        emoji: '🟡',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'e7_often',
        label: 'Often or constantly',
        emoji: '🔴',
        riskScore: 3,
      ),
    ],
    nextQuestionId: 'e8',
  ),

  Question(
    id: 'e8',
    question: 'Do you experience pain during ovulation (mid-cycle)?',
    botEmoji: '🥚',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e8_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e8_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e9',
  ),

  Question(
    id: 'e9',
    question:
        'Do you experience lower back or leg pain that follows a cyclical pattern?',
    botEmoji: '🦵',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e9_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e9_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e10',
  ),

  // ── SECTION 3: Pain with Intimacy ────────────────────────────────────────
  Question(
    id: 'e10',
    question: 'Do you experience pain during or after sexual intercourse?',
    description:
        'Especially deep pain (dyspareunia), rather than pain only at entry.',
    botEmoji: '❤️‍🩹',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'e10_yes_deep',
        label: 'Yes, deep pain',
        emoji: '🔴',
        riskScore: 4,
      ),
      AnswerOption(
        id: 'e10_yes_other',
        label: 'Yes, other type of pain',
        emoji: '🟡',
        riskScore: 2,
      ),
      AnswerOption(id: 'e10_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e10_na',
        label: 'Not Applicable',
        emoji: '—',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'e11',
  ),

  Question(
    id: 'e11',
    question: 'Does the pain linger for hours after sex?',
    botEmoji: '⏳',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e11_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e11_no', label: 'No', riskScore: 0),
      AnswerOption(id: 'e11_na', label: 'Not Applicable', riskScore: 0),
    ],
    nextQuestionId: 'e12',
  ),

  Question(
    id: 'e12',
    question:
        'Do you experience pain during vaginal exams (e.g., at the gynecologist)?',
    botEmoji: '🩺',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e12_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e12_no', label: 'No', riskScore: 0),
      AnswerOption(id: 'e12_na', label: "Haven't had one", riskScore: 0),
    ],
    nextQuestionId: 'e13',
  ),

  // ── SECTION 4: Bleeding Pattern ───────────────────────────────────────────
  Question(
    id: 'e13',
    question: 'Are your periods abnormally heavy?',
    description:
        'Soaking a pad or tampon in under 2 hours, or passing large blood clots.',
    botEmoji: '🩸',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e13_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e13_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e14',
  ),

  Question(
    id: 'e14',
    question: 'Do your periods last longer than 7 days?',
    botEmoji: '📅',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e14_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e14_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e15',
  ),

  Question(
    id: 'e15',
    question: 'Do you experience spotting or bleeding between periods?',
    botEmoji: '💧',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e15_yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'e15_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e16',
  ),

  // ── SECTION 5: Bowel & Urinary Symptoms ──────────────────────────────────
  Question(
    id: 'e16',
    question:
        'Do you experience pain with bowel movements or urination, especially during your period?',
    description:
        'These symptoms are often mistaken for IBS or a urinary tract infection.',
    botEmoji: '🚽',
    infoCard: InfoCard(
      title: 'Why this gets missed',
      body:
          'Cyclical bowel and bladder pain tied to your period is a recognized endometriosis pattern, but it is frequently misdiagnosed as IBS or interstitial cystitis because it overlaps with those conditions.',
      emoji: 'ℹ️',
    ),
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e16_yes', label: 'Yes', riskScore: 3),
      AnswerOption(id: 'e16_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e17',
  ),

  Question(
    id: 'e17',
    question: 'Do you often feel bloated ("endo belly") during your period?',
    botEmoji: '🎈',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e17_often', label: 'Often', emoji: '🔴', riskScore: 2),
      AnswerOption(
        id: 'e17_sometimes',
        label: 'Sometimes',
        emoji: '🟡',
        riskScore: 1,
      ),
      AnswerOption(id: 'e17_never', label: 'Never', emoji: '🟢', riskScore: 0),
    ],
    nextQuestionId: 'e18',
  ),

  Question(
    id: 'e18',
    question:
        'Do you have diarrhea, constipation, or alternating bowel habits tied to your cycle?',
    botEmoji: '🌀',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e18_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e18_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e19',
  ),

  Question(
    id: 'e19',
    question:
        'Do you experience painful urination or urinary urgency around your period?',
    botEmoji: '🚻',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e19_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'e19_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e20',
  ),

  Question(
    id: 'e20',
    question:
        'Have you noticed blood in your urine or stool during your period?',
    description:
        'This is a red-flag symptom worth raising with a doctor promptly, rather than waiting.',
    botEmoji: '🚨',
    infoCard: InfoCard(
      title: 'Red flag',
      body:
          'Blood in urine or stool during your period can indicate deep infiltrating disease involving the bladder or bowel. This is worth discussing with a doctor sooner rather than later.',
      emoji: '⚠️',
    ),
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e20_yes', label: 'Yes', riskScore: 4),
      AnswerOption(id: 'e20_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e21',
  ),

  // ── SECTION 6: Fertility & Reproductive History ──────────────────────────
  Question(
    id: 'e21',
    question:
        'Have you experienced difficulty conceiving after 6–12 months of trying?',
    botEmoji: '🤱',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e21_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'e21_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e21_na',
        label: "Haven't tried / Not applicable",
        emoji: '—',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'e22',
  ),

  Question(
    id: 'e22',
    question:
        'Have you ever been diagnosed with an ovarian cyst (especially an endometrioma, or "chocolate cyst")?',
    botEmoji: '🥚',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e22_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'e22_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e22_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'e23',
  ),

  // ── SECTION 7: Systemic / Whole-Body Signs ───────────────────────────────
  Question(
    id: 'e23',
    question:
        'Do you often feel exhausted or fatigued, especially around your period?',
    botEmoji: '😴',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'e23_always',
        label: 'Yes, almost always',
        emoji: '🔴',
        riskScore: 2,
      ),
      AnswerOption(id: 'e23_often', label: 'Often', emoji: '🟠', riskScore: 1),
      AnswerOption(
        id: 'e23_sometimes',
        label: 'Sometimes',
        emoji: '🟡',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'e23_rarely',
        label: 'Rarely',
        emoji: '🟢',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'e24',
  ),

  Question(
    id: 'e24',
    question: 'Do you get migraines that cluster around your cycle?',
    botEmoji: '🤯',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e24_yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'e24_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'e25',
  ),

  Question(
    id: 'e25',
    question:
        'In the last 3 months, have you experienced any of the following?',
    description: 'Select all that apply.',
    botEmoji: '💙',
    answerType: AnswerType.multipleChoice,
    options: [
      AnswerOption(
        id: 'e25_nausea',
        label: 'Nausea or vomiting with cramps',
        emoji: '🤢',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'e25_anxiety',
        label: 'Anxiety',
        emoji: '😰',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'e25_depression',
        label: 'Depression or low mood',
        emoji: '😔',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'e25_swings',
        label: 'Mood swings tied to chronic pain',
        emoji: '🎭',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'e25_none',
        label: 'None of these',
        emoji: '✓',
        riskScore: 0,
      ),
    ],
    supportiveMessages: {
      'e25_depression':
          "We're sorry you're feeling this way. Living with chronic pain can weigh heavily on your mood. If these feelings become overwhelming, please reach out to a healthcare professional or a mental health helpline. You are not alone. 💜",
    },
    nextQuestionId: 'e26',
  ),

  // ── SECTION 8: Family History & Personal Risk Factors ────────────────────
  Question(
    id: 'e26',
    question:
        'Do you have a mother, sister, or grandmother diagnosed with endometriosis?',
    description:
        'Endometriosis has a genetic component — a family history increases your risk.',
    botEmoji: '👩‍👧',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e26_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'e26_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e26_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'e27',
  ),

  Question(
    id: 'e27',
    question:
        'Do you have a personal or family history of autoimmune conditions?',
    description:
        'E.g., thyroid disease, lupus, rheumatoid arthritis, celiac disease.',
    botEmoji: '🧬',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'e27_yes', label: 'Yes', emoji: '✓', riskScore: 2),
      AnswerOption(id: 'e27_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'e27_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'e28',
  ),

  // ── SECTION 9: Urgent Symptom Check ───────────────────────────────────────
  Question(
    id: 'e28',
    question:
        'Have you had any sudden, severe pelvic pain, especially with fever or fainting?',
    description:
        'This combination can occasionally indicate an emergency, such as a ruptured cyst.',
    botEmoji: '🚨',
    infoCard: InfoCard(
      title: 'Seek care promptly',
      body:
          'Sudden severe abdominal pain with fever, fainting, or heavy uncontrolled bleeding should be treated as urgent. Please seek same-day medical care if this applies to you.',
      emoji: '⚠️',
    ),
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'e28_yes', label: 'Yes', riskScore: 4),
      AnswerOption(id: 'e28_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: null, // End of assessment
  ),
];
