// Auto-generated configuration for dynamic admin panels
export const adminConfig = {
  lab_biomarker: {
    title: 'Lab Biomarker',
    tableName: 'lab_biomarker',
    group: 'Lab Reports',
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
    title: 'Lab Report',
    tableName: 'lab_report',
    group: 'Lab Reports',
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
  yoga_workout: {
    title: 'Yoga Workout',
    tableName: 'yoga_workout',
    group: 'Yoga & Health',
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
  yoga_exercise: {
    title: 'Yoga Exercise',
    tableName: 'yoga_exercise',
    group: 'Yoga & Health',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'durationSeconds', label: 'Durationseconds', type: 'number' },
      { key: 'instructions', label: 'Instructions', type: 'text' },
      { key: 'illustration', label: 'Illustration', type: 'text' },
      { key: 'reps', label: 'Reps', type: 'number' },
    ]
  },
  pregnancy_week_data: {
    title: 'Pregnancy Week Data',
    tableName: 'pregnancy_week_data',
    group: 'Pregnancy & Tracking',
    columns: [
      { key: 'week', label: 'Week', type: 'number' },
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'babyDevelopment', label: 'Babydevelopment', type: 'text' },
      { key: 'motherTips', label: 'Mothertips', type: 'text' },
      { key: 'safetyNotice', label: 'Safetynotice', type: 'text' },
      { key: 'illustration', label: 'Illustration', type: 'text' },
    ]
  },
  pregnancy_outcome: {
    title: 'Pregnancy Outcome',
    tableName: 'pregnancy_outcome',
    group: 'Pregnancy & Tracking',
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
  bestie: {
    title: 'Bestie Companion',
    tableName: 'bestie',
    group: 'Pregnancy & Tracking',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'color', label: 'Color', type: 'text', description: 'Hex code for the primary accent color, e.g., #FF7B8B.' },
      { key: 'status', label: 'Status', type: 'text' },
      { key: 'st', label: 'St', type: 'text' },
      { key: 'on', label: 'On', type: 'boolean' },
    ]
  },
  note_entry: {
    title: 'Note Entry',
    tableName: 'note_entry',
    group: 'Pregnancy & Tracking',
    columns: [
      { key: 'text', label: 'Text', type: 'text' },
      { key: 'timestamp', label: 'Timestamp', type: 'text' },
    ]
  },
  question: {
    title: 'Question',
    tableName: 'question',
    group: 'Quizzes & Info',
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
  answer_option: {
    title: 'Answer Option',
    tableName: 'answer_option',
    group: 'Quizzes & Info',
    columns: [
      { key: 'label', label: 'Label', type: 'text' },
      { key: 'emoji', label: 'Emoji', type: 'text' },
      { key: 'imageAsset', label: 'Imageasset', type: 'text' },
      { key: 'riskScore', label: 'Riskscore', type: 'number' },
    ]
  },
  info_card: {
    title: 'Info Card',
    tableName: 'info_card',
    group: 'Quizzes & Info',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'body', label: 'Body', type: 'text' },
      { key: 'emoji', label: 'Emoji', type: 'text' },
    ]
  },
  quiz_question: {
    title: 'Quiz Question',
    tableName: 'quiz_question',
    group: 'Quizzes & Info',
    columns: [
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'options', label: 'Options', type: 'array' },
      { key: 'category', label: 'Category', type: 'text' },
    ]
  },
  quiz_answer: {
    title: 'Quiz Answer',
    tableName: 'quiz_answer',
    group: 'Quizzes & Info',
    columns: [
      { key: 'quizId', label: 'Quizid', type: 'text' },
      { key: 'userAnswer', label: 'Useranswer', type: 'text' },
      { key: 'partnerAnswer', label: 'Partneranswer', type: 'text' },
      { key: 'userAnsweredAt', label: 'Useransweredat', type: 'datetime' },
      { key: 'partnerAnsweredAt', label: 'Partneransweredat', type: 'datetime' },
    ]
  },
  insight_category: {
    title: 'Insight Category',
    tableName: 'insight_category',
    group: 'Insights',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'subtitle', label: 'Subtitle', type: 'text', description: 'A short description displayed below the category title.' },
      { key: 'section_type', label: 'Section Type', type: 'text', description: 'Defines the UI layout (e.g. grid, list, carousel).' },
      { key: 'order_index', label: 'Order Index', type: 'number', description: 'Controls the display order on the Insights screen (lower appears first).' },
    ]
  },
  community_insight: {
    title: 'Community Insight',
    tableName: 'community_insight',
    group: 'Insights',
    columns: [
      { key: 'name', label: 'Name', type: 'text' },
      { key: 'role', label: 'Role', type: 'text' },
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'answers_count', label: 'Answers Count', type: 'text' },
      { key: 'views_count', label: 'Views Count', type: 'text' },
      { key: 'tags', label: 'Tags', type: 'array' },
      { key: 'gradient', label: 'Gradient', type: 'array', description: 'JSON array of two hex colors for background gradient, e.g., ["#FF7B8B", "#FFA66E"].' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  insight_photo_card: {
    title: 'Insight Photo Card',
    tableName: 'insight_photo_card',
    group: 'Insights',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'icon_name', label: 'Icon Name', type: 'text' },
      { key: 'gradient', label: 'Gradient', type: 'array', description: 'JSON array of two hex colors for background gradient, e.g., ["#FF7B8B", "#FFA66E"].' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  insight_article: {
    title: 'Insight Article',
    tableName: 'insight_article',
    group: 'Insights',
    columns: [
      { key: 'title', label: 'Title', type: 'text' },
      { key: 'subtitle', label: 'Subtitle', type: 'text', description: 'A short description displayed below the category title.' },
      { key: 'icon_name', label: 'Icon Name', type: 'text' },
      { key: 'color', label: 'Color', type: 'text', description: 'Hex code for the primary accent color, e.g., #FF7B8B.' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  doctor_qna: {
    title: 'Doctor Q&A',
    tableName: 'doctor_qna',
    group: 'Insights',
    columns: [
      { key: 'doctor_name', label: 'Doctor Name', type: 'text' },
      { key: 'specialty', label: 'Specialty', type: 'text' },
      { key: 'question', label: 'Question', type: 'text' },
      { key: 'snippet', label: 'Snippet', type: 'text' },
      { key: 'category_id', label: 'Category ID', type: 'text' },
    ]
  },
  bloom_plan: {
    title: 'Bloom Plan',
    tableName: 'bloom_plan',
    group: 'Billing & Subscriptions',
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
    title: 'User Subscription',
    tableName: 'user_subscription',
    group: 'Billing & Subscriptions',
    columns: [
      { key: 'tier', label: 'Tier', type: 'json' },
      { key: 'isYearly', label: 'Isyearly', type: 'boolean' },
      { key: 'startDate', label: 'Startdate', type: 'datetime' },
      { key: 'renewalDate', label: 'Renewaldate', type: 'datetime' },
    ]
  },
};
