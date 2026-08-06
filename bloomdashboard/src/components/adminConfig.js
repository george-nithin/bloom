// Auto-generated configuration for dynamic admin panels
export const adminConfig = {
  lab_biomarker: {
    title: 'LabBiomarker',
    tableName: 'lab_biomarker',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'value', label: 'Value', type: 'number' },
      { key: 'valueDisplay', label: 'Valuedisplay', type: 'text' },
      { key: 'unit', label: 'Unit', type: 'text' },
      { key: 'referenceRange', label: 'Referencerange', type: 'text' },
      { key: 'status', label: 'Status', type: 'json' },
      { key: 'category', label: 'Category', type: 'text' },
      { key: 'clinicalInsight', label: 'Clinicalinsight', type: 'text' },
    ]
  },
  lab_report: {
    title: 'LabReport',
    tableName: 'lab_report',
    columns: [
      { key: 'fileName', label: 'Filename', type: 'text' },
      { key: 'reportDate', label: 'Reportdate', type: 'datetime' },
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'overallScore', label: 'Overallscore', type: 'number' },
      { key: 'overallStatus', label: 'Overallstatus', type: 'text' },
      { key: 'biomarkers', label: 'Biomarkers', type: 'array' },
      { key: 'keyFindings', label: 'Keyfindings', type: 'array' },
      { key: 'dietRecommendations', label: 'Dietrecommendations', type: 'array' },
      { key: 'supplementRecommendations', label: 'Supplementrecommendations', type: 'array' },
      { key: 'lifestyleRecommendations', label: 'Lifestylerecommendations', type: 'array' },
      { key: 'questionsForDoctor', label: 'Questionsfordoctor', type: 'array' },
      { key: 'rawExtractedText', label: 'Rawextractedtext', type: 'text' },
      { key: 'createdAt', label: 'Createdat', type: 'datetime' },
    ]
  },
  partner_craving: {
    title: 'PartnerCraving',
    tableName: 'partner_craving',
    columns: [
      { key: 'foodName', label: 'Foodname', type: 'text' },
      { key: 'foodEmoji', label: 'Foodemoji', type: 'text' },
      { key: 'addedAt', label: 'Addedat', type: 'datetime' },
    ]
  },
  partner_appointment: {
    title: 'PartnerAppointment',
    tableName: 'partner_appointment',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'dateTime', label: 'Datetime', type: 'datetime' },
      { key: 'location', label: 'Location', type: 'text' },
      { key: 'notes', label: 'Notes', type: 'text' },
    ]
  },
  partner_data: {
    title: 'PartnerData',
    tableName: 'partner_data',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'email', label: 'Email', type: 'text' },
      { key: 'cyclePhase', label: 'Cyclephase', type: 'text' },
      { key: 'cycleDay', label: 'Cycleday', type: 'number' },
      { key: 'nextPeriodDate', label: 'Nextperioddate', type: 'text' },
      { key: 'pregnancyChance', label: 'Pregnancychance', type: 'number' },
      { key: 'ovulationDaysLeft', label: 'Ovulationdaysleft', type: 'number' },
      { key: 'moment', label: 'Moment', type: 'text' },
      { key: 'sexDrive', label: 'Sexdrive', type: 'text' },
      { key: 'symptoms', label: 'Symptoms', type: 'array' },
      { key: 'waterIntakeMl', label: 'Waterintakeml', type: 'number' },
      { key: 'waterGoalMl', label: 'Watergoalml', type: 'number' },
      { key: 'medications', label: 'Medications', type: 'array' },
      { key: 'journalSnippet', label: 'Journalsnippet', type: 'text' },
      { key: 'cravings', label: 'Cravings', type: 'array' },
      { key: 'isPregnant', label: 'Ispregnant', type: 'boolean' },
      { key: 'pregnancyWeek', label: 'Pregnancyweek', type: 'number' },
      { key: 'pregnancyDueDate', label: 'Pregnancyduedate', type: 'text' },
      { key: 'babySizeComparison', label: 'Babysizecomparison', type: 'text' },
      { key: 'appointments', label: 'Appointments', type: 'number' },
      { key: 'missYouCount', label: 'Missyoucount', type: 'number' },
    ]
  },
  partner_connection: {
    title: 'PartnerConnection',
    tableName: 'partner_connection',
    columns: [
      { key: 'status', label: 'Status', type: 'json' },
      { key: 'myCode', label: 'Mycode', type: 'text' },
      { key: 'codeExpiresAt', label: 'Codeexpiresat', type: 'datetime' },
      { key: 'partnerCode', label: 'Partnercode', type: 'text' },
      { key: 'partnerName', label: 'Partnername', type: 'text' },
      { key: 'privacy', label: 'Privacy', type: 'json' },
      { key: 'partnerData', label: 'Partnerdata', type: 'json' },
    ]
  },
  bestie: {
    title: 'Bestie',
    tableName: 'bestie',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'color', label: 'Color', type: 'text' },
      { key: 'status', label: 'Status', type: 'text' },
      { key: 'st', label: 'St', type: 'text' },
      { key: 'on', label: 'On', type: 'boolean' },
    ]
  },
  yoga_workout: {
    title: 'YogaWorkout',
    tableName: 'yoga_workout',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'durationMinutes', label: 'Durationminutes', type: 'number' },
      { key: 'difficulty', label: 'Difficulty', type: 'text' },
      { key: 'calories', label: 'Calories', type: 'number' },
      { key: 'equipment', label: 'Equipment', type: 'text' },
      { key: 'illustration', label: 'Illustration', type: 'text' },
      { key: 'categoryId', label: 'Categoryid', type: 'text' },
      { key: 'phase', label: 'Phase', type: 'text' },
      { key: 'pregnancyWeek', label: 'Pregnancyweek', type: 'number' },
      { key: 'isDailyChallenge', label: 'Isdailychallenge', type: 'boolean' },
      { key: 'exercises', label: 'Exercises', type: 'array' },
    ]
  },
  pregnancy_week_data: {
    title: 'PregnancyWeekData',
    tableName: 'pregnancy_week_data',
    columns: [
      { key: 'week', label: 'Week', type: 'number' },
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'babyDevelopment', label: 'Babydevelopment', type: 'text' },
      { key: 'motherTips', label: 'Mothertips', type: 'text' },
      { key: 'safetyNotice', label: 'Safetynotice', type: 'text' },
      { key: 'illustration', label: 'Illustration', type: 'text' },
    ]
  },
  yoga_exercise: {
    title: 'YogaExercise',
    tableName: 'yoga_exercise',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'durationSeconds', label: 'Durationseconds', type: 'number' },
      { key: 'instructions', label: 'Instructions', type: 'text' },
      { key: 'illustration', label: 'Illustration', type: 'text' },
      { key: 'reps', label: 'Reps', type: 'number' },
    ]
  },
  bloom_plan: {
    title: 'BloomPlan',
    tableName: 'bloom_plan',
    columns: [
      { key: 'tier', label: 'Tier', type: 'json' },
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'tagline', label: 'Tagline', type: 'text' },
      { key: 'emoji', label: 'Emoji', type: 'text' },
      { key: 'monthlyPriceINR', label: 'Monthlypriceinr', type: 'number' },
      { key: 'yearlyPriceINR', label: 'Yearlypriceinr', type: 'number' },
      { key: 'primaryColor', label: 'Primarycolor', type: 'json' },
      { key: 'secondaryColor', label: 'Secondarycolor', type: 'json' },
      { key: 'features', label: 'Features', type: 'array' },
      { key: 'restrictions', label: 'Restrictions', type: 'array' },
    ]
  },
  user_subscription: {
    title: 'UserSubscription',
    tableName: 'user_subscription',
    columns: [
      { key: 'tier', label: 'Tier', type: 'json' },
      { key: 'isYearly', label: 'Isyearly', type: 'boolean' },
      { key: 'startDate', label: 'Startdate', type: 'datetime' },
      { key: 'renewalDate', label: 'Renewaldate', type: 'datetime' },
    ]
  },
  pregnancy_outcome: {
    title: 'PregnancyOutcome',
    tableName: 'pregnancy_outcome',
    columns: [
      { key: 'startDate', label: 'Startdate', type: 'datetime' },
      { key: 'endDate', label: 'Enddate', type: 'datetime' },
      { key: 'gestationalAgeAtEnd', label: 'Gestationalageatend', type: 'number' },
      { key: 'expectedDueDate', label: 'Expectedduedate', type: 'datetime' },
      { key: 'actualOutcome', label: 'Actualoutcome', type: 'text' },
      { key: 'userSelectedReason', label: 'Userselectedreason', type: 'text' },
      { key: 'additionalNotes', label: 'Additionalnotes', type: 'text' },
      { key: 'recoveryJourneyStarted', label: 'Recoveryjourneystarted', type: 'boolean' },
      { key: 'postpartumJourneyStarted', label: 'Postpartumjourneystarted', type: 'boolean' },
      { key: 'timestamp', label: 'Timestamp', type: 'datetime' },
    ]
  },
  note_entry: {
    title: 'NoteEntry',
    tableName: 'note_entry',
    columns: [
      { key: 'text', label: 'Text', type: 'text' },
      { key: 'timestamp', label: 'Timestamp', type: 'text' },
    ]
  },
  quiz_question: {
    title: 'QuizQuestion',
    tableName: 'quiz_question',
    columns: [
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'options', label: 'Options', type: 'array' },
      { key: 'category', label: 'Category', type: 'text' },
    ]
  },
  quiz_answer: {
    title: 'QuizAnswer',
    tableName: 'quiz_answer',
    columns: [
      { key: 'quizId', label: 'Quizid', type: 'text' },
      { key: 'userAnswer', label: 'Useranswer', type: 'text' },
      { key: 'partnerAnswer', label: 'Partneranswer', type: 'text' },
      { key: 'userAnsweredAt', label: 'Useransweredat', type: 'datetime' },
      { key: 'partnerAnsweredAt', label: 'Partneransweredat', type: 'datetime' },
    ]
  },
  partner_gift_item: {
    title: 'PartnerGiftItem',
    tableName: 'partner_gift_item',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'brand', label: 'Brand', type: 'text' },
      { key: 'price', label: 'Price', type: 'text' },
      { key: 'icon', label: 'Icon', type: 'json' },
      { key: 'accentColor', label: 'Accentcolor', type: 'json' },
      { key: 'bgColor', label: 'Bgcolor', type: 'json' },
      { key: 'category', label: 'Category', type: 'text' },
      { key: 'phaseTag', label: 'Phasetag', type: 'text' },
      { key: 'description', label: 'Description', type: 'text' },
    ]
  },
  sent_partner_gift: {
    title: 'SentPartnerGift',
    tableName: 'sent_partner_gift',
    columns: [
      { key: 'giftId', label: 'Giftid', type: 'text' },
      { key: 'giftName', label: 'Giftname', type: 'text' },
      { key: 'price', label: 'Price', type: 'text' },
      { key: 'note', label: 'Note', type: 'text' },
      { key: 'senderName', label: 'Sendername', type: 'text' },
      { key: 'sentAt', label: 'Sentat', type: 'datetime' },
    ]
  },
  answer_option: {
    title: 'AnswerOption',
    tableName: 'answer_option',
    columns: [
      { key: 'label', label: 'Label', type: 'text' },
      { key: 'emoji', label: 'Emoji', type: 'text' },
      { key: 'imageAsset', label: 'Imageasset', type: 'text' },
      { key: 'riskScore', label: 'Riskscore', type: 'number' },
    ]
  },
  info_card: {
    title: 'InfoCard',
    tableName: 'info_card',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'body', label: 'Body', type: 'text' },
      { key: 'emoji', label: 'Emoji', type: 'text' },
    ]
  },
  question: {
    title: 'Question',
    tableName: 'question',
    columns: [
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'description', label: 'Description', type: 'text' },
      { key: 'botEmoji', label: 'Botemoji', type: 'text' },
      { key: 'infoCard', label: 'Infocard', type: 'json' },
      { key: 'answerType', label: 'Answertype', type: 'json' },
      { key: 'options', label: 'Options', type: 'array' },
      { key: 'nextQuestionId', label: 'Nextquestionid', type: 'text' },
      { key: 'sliderMin', label: 'Slidermin', type: 'number' },
      { key: 'sliderMax', label: 'Slidermax', type: 'number' },
      { key: 'sliderDivisions', label: 'Sliderdivisions', type: 'number' },
      { key: 'sliderUnit', label: 'Sliderunit', type: 'text' },
    ]
  },
  insight_category: {
    title: 'Insight Category',
    tableName: 'insight_category',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'subtitle', label: 'Subtitle', type: 'text' },
      { key: 'section_type', label: 'Section Type', type: 'text' },
      { key: 'order_index', label: 'Order Index', type: 'number' },
    ]
  },
  community_insight: {
    title: 'Community Insight',
    tableName: 'community_insight',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'role', label: 'Role', type: 'text' },
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'answers_count', label: 'Answers Count', type: 'text' },
      { key: 'views_count', label: 'Views Count', type: 'text' },
      { key: 'tags', label: 'Tags', type: 'array' },
      { key: 'gradient', label: 'Gradient', type: 'array' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  insight_photo_card: {
    title: 'Insight Photo Card',
    tableName: 'insight_photo_card',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'icon_name', label: 'Icon Name', type: 'text' },
      { key: 'gradient', label: 'Gradient', type: 'array' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  insight_article: {
    title: 'Insight Article',
    tableName: 'insight_article',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'subtitle', label: 'Subtitle', type: 'text' },
      { key: 'icon_name', label: 'Icon Name', type: 'text' },
      { key: 'color', label: 'Color', type: 'text' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  doctor_qna: {
    title: 'Doctor Q&A',
    tableName: 'doctor_qna',
    columns: [
      { key: 'doctor_name', label: 'Doctor Name', type: 'text' },
      { key: 'specialty', label: 'Specialty', type: 'text' },
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'snippet', label: 'Snippet', type: 'text' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
}; 
