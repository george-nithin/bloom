-- Seed file generated from PDF

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    1, NULL, '🍎', 0, 0,
    'Pregnancy officially begins before conception.

In clinical practice, pregnancy is counted from the first day of your last menstrual period (LMP). 
During Week 1, the uterine lining from the previous menstrual cycle is shed through 
menstruation. Hormonal changes begin preparing a new egg for ovulation later in the cycle. 
Although there is no developing baby yet, your body is already entering the hormonal cycle that 
can support conception. Healthy habits adopted during this week can influence pregnancy 
outcomes once fertilization occurs.', 'No embryo has formed yet.

There is currently: 
●​ No fertilized egg 
●​ No embryo 
●​ No fetus 
●​ No placenta 
●​ No amniotic sac 
●​ No heartbeat 
●​ No organ development 
Instead, your ovaries begin recruiting follicles, one of which may become the dominant follicle 
that releases an egg around ovulation.', 'Your body is resetting for a potential pregnancy.

During menstruation, estrogen and progesterone levels are low. The uterine lining is shed, and 
the pituitary gland increases follicle-stimulating hormone (FSH), encouraging ovarian follicles to 
mature.', 'Hormones are preparing the next reproductive cycle.

●​ Estrogen: Low at the start of menstruation, then gradually rises. 
●​ Progesterone: Low following the end of the previous cycle. 
●​ FSH: Increases to stimulate follicle development. 
●​ LH: Remains low but will rise closer to ovulation. 
●​ hCG: Not present because pregnancy has not occurred. 
●​ Relaxin: Not elevated. 
●​ Oxytocin: No pregnancy-related changes. 
These hormonal shifts prepare the ovaries and uterus for potential conception.',
    'Build healthy habits before conception.', 'Regular physical activity supports overall health and fertility.', 'Good sleep supports hormonal balance.', 'Emotional changes during menstruation are common.', 'Yes. For most healthy individuals, sexual activity during Week 1 is safe.',
    'Travel 
Generally safe. 
Driving 
Safe unless you feel dizzy or unwell. 
Work 
Continue normal work unless otherwise advised. 
Skincare 
Most routine skincare is acceptable, but if trying to conceive, discuss high-dose topical retinoids 
or oral retinoids with your healthcare provider. 
Hair Dye 
Evidence does not suggest major risk from occasional hair coloring, but some people prefer to 
postpone it until after the first trimester if pregnancy is confirmed. 
Pets 
Cats and dogs are generally safe companions. If trying to conceive, avoid handling cat litter 
directly because of the risk of toxoplasmosis. 
Flying 
Generally safe if you are well.', '🩺 
Appointments 
If planning pregnancy, consider a preconception visit with your healthcare provider. 
Scans 
None. 
Tests 
Depending on individual circumstances, preconception evaluation may include: 
●​ Blood pressure 
●​ Blood tests 
●​ Vaccination review 
●​ Genetic carrier screening (if indicated) 
Vaccines 
Ensure routine vaccinations are up to date before pregnancy where possible.', 'PCOS 
People with PCOS may have irregular ovulation. Discuss ovulation tracking and preconception 
care with your healthcare provider. 
Thyroid Disorders 
Optimize thyroid function before conception, as uncontrolled thyroid disease can affect 
pregnancy. 
Diabetes 
Achieving good blood glucose control before conception reduces the risk of complications. 
Hypertension 
Review medications before pregnancy, as some blood pressure medicines are not 
recommended during pregnancy. 
Twin Pregnancy 
Not applicable at this stage. 
Previous C-section 
No specific Week 1 recommendations beyond routine preconception care. 
Previous Miscarriage 
Preconception counseling may help identify modifiable risk factors. 
IVF Pregnancy 
Follow your fertility specialist''s guidance regarding medications and timing.', 'Partners can support healthy habits by: 
●​ Encouraging balanced meals 
●​ Joining in physical activity 
●​ Reducing alcohol and smoking together if trying to conceive 
●​ Attending preconception appointments when appropriate',
    '["\u200b Menstrual bleeding", "\u200b Abdominal cramps", "\u200b Lower back pain", "\u200b Fatigue", "\u200b Mood changes", "\u200b Bloating", "\u200b Headaches", "\u200b Food cravings", "\u200b Breast tenderness"]'::jsonb, '["\u200b Take folic acid (if planning pregnancy)", "\u200b Eat balanced meals", "\u200b Stay hydrated", "\u200b Exercise moderately", "\u200b Get enough sleep", "\u200b Avoid alcohol and smoking", "\u200b Review medications with your healthcare provider if planning conception", "\u200b Track your menstrual cycle"]'::jsonb, '["\u200b Folic acid supplement", "\u200b Prenatal vitamin (if recommended)", "\u200b Reusable water bottle", "\u200b Healthy snacks", "\u200b Heating pad for menstrual cramps", "\u200b Cycle tracking app or journal"]'::jsonb, '[]'::jsonb, '[{"q": "Am I pregnant during Week 1?\u200b", "a": "A: Clinically, Week 1 is counted from the first day of your last menstrual period. Fertilization has \nnot yet occurred."}, {"q": "Should I start prenatal vitamins now?\u200b", "a": "A: If you are trying to conceive, starting folic acid before pregnancy is recommended because \nthe neural tube develops very early after conception."}, {"q": "Can I exercise?\u200b", "a": "A: Yes, unless you have been advised otherwise by your healthcare provider."}]'::jsonb, '[]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    2, NULL, '🍎', 0, 0,
    'Your body is preparing for conception.

During Week 2, estrogen levels rise, stimulating the growth of the uterine lining and maturation 
of an ovarian follicle. A surge in luteinizing hormone (LH) triggers ovulation. The released egg 
enters the fallopian tube, where it may be fertilized if sperm are present. 
If fertilization occurs, the fertilized egg (zygote) begins dividing into multiple cells while traveling 
toward the uterus. However, pregnancy hormones such as human chorionic gonadotropin 
(hCG) are not yet produced because implantation has not occurred.', 'Conception may occur this week.

At the start of Week 2, there is still no embryo. Around ovulation, a mature egg is released from 
the ovary. If fertilization occurs: 
●​ One sperm penetrates the egg. 
●​ Genetic material from both parents combines. 
●​ A zygote with a complete set of 46 chromosomes is formed. 
●​ Cell division begins within approximately 24–30 hours after fertilization. 
●​ The developing conceptus travels through the fallopian tube toward the uterus.', 'Your reproductive system is at peak fertility.

The ovaries prepare a mature egg for release while the uterine lining thickens to support 
potential implantation. Cervical mucus becomes clearer, thinner, and more elastic ("egg-white" 
consistency), making it easier for sperm to travel.', 'Hormones coordinate ovulation and prepare for possible pregnancy.

●​ Estrogen: Peaks just before ovulation. 
●​ LH: Surges, triggering egg release. 
●​ FSH: Supports follicle maturation. 
●​ Progesterone: Begins rising after ovulation to prepare the uterine lining. 
●​ hCG: Not present unless implantation occurs later. 
●​ Relaxin: Not elevated. 
●​ Oxytocin: No pregnancy-related changes. 
These hormonal shifts create the optimal environment for fertilization and implantation.',
    'Nutrition before implantation supports early embryonic development.', 'Regular exercise supports fertility and overall health.', 'Quality sleep supports reproductive hormones.', 'Emotions may fluctuate around ovulation.', 'Yes. For healthy individuals, intercourse is safe and recommended during the fertile window if 
pregnancy is desired.',
    'Travel 
Safe. 
Driving 
Safe. 
Work 
Normal work activities can usually continue. 
Skincare 
Avoid oral retinoids if pregnancy is possible. Discuss topical retinoid use with your healthcare 
provider. 
Hair Dye 
No strong evidence suggests occasional use before pregnancy is harmful, but discuss concerns 
with your healthcare provider. 
Pets 
Avoid handling cat litter directly due to toxoplasmosis risk. 
Flying 
Generally safe.', '🩺 
Appointments 
Consider a preconception visit if not already completed. 
Scans 
None. 
Tests 
Depending on individual needs: 
●​ Blood pressure 
●​ Blood tests 
●​ Rubella and varicella immunity 
●​ STI screening (if indicated) 
●​ Genetic carrier screening (if indicated) 
Vaccines 
Review vaccination status with your healthcare provider before conception where possible.', 'PCOS 
Ovulation may be irregular or absent. Ovulation prediction kits, ultrasound monitoring, or fertility 
treatments may be recommended by your healthcare provider. 
Thyroid Disorders 
Maintain thyroid hormone levels within the recommended range before conception. 
Diabetes 
Optimize blood glucose control before fertilization to reduce the risk of congenital anomalies. 
Hypertension 
Ensure blood pressure medications are appropriate for pregnancy if conception occurs. 
Twin Pregnancy 
Twin conception depends on the release and fertilization of two eggs or the splitting of a single 
fertilized egg. No unique Week 2 symptoms indicate twins. 
Previous C-section 
No additional Week 2 recommendations beyond routine preconception care. 
Previous Miscarriage 
Continue any individualized preconception plan recommended by your healthcare provider. 
IVF Pregnancy 
Follow your fertility specialist''s instructions regarding ovulation timing, medications, and embryo 
transfer if applicable.', 'Partners can: 
●​ Help reduce stress around conception. 
●​ Maintain healthy lifestyle habits together. 
●​ Attend preconception appointments when appropriate. 
●​ Encourage open communication and avoid placing pressure on timing.',
    '["\u200b Ovulation pain (mittelschmerz)", "\u200b Increased cervical mucus", "\u200b Mild pelvic discomfort", "\u200b Breast tenderness", "\u200b Increased libido", "\u200b Bloating", "\u200b Mild spotting", "\u200b Heightened sense of smell"]'::jsonb, '["\u200b Take folic acid or prenatal vitamins as advised.", "\u200b Stay hydrated.", "\u200b Eat nutrient-rich meals.", "\u200b Exercise moderately.", "\u200b Get 7\u20139 hours of sleep.", "\u200b Avoid alcohol, smoking, and recreational drugs.", "\u200b Have intercourse during the fertile window if trying to conceive.", "\u200b Track ovulation (if desired)."]'::jsonb, '["\u200b Ovulation predictor kit", "\u200b Basal body temperature thermometer", "\u200b Prenatal vitamin", "\u200b Folic acid supplement", "\u200b Water bottle", "\u200b Healthy snack options", "\u200b Fertility-friendly lubricant (if needed and recommended)"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe one-sided pelvic pain", "\u200b Shoulder pain with pelvic pain (possible ectopic pregnancy)", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Fainting or collapse", "\u200b Persistent severe abdominal pain"]'::jsonb, '[{"q": "Am I pregnant during Week 2?\u200b", "a": "A: Not necessarily. Pregnancy is only established after implantation, which usually occurs \nduring Week 3."}, {"q": "When is the best time to have sex if trying to conceive?\u200b", "a": "A: The fertile window includes the five days before ovulation and the day of ovulation, with \nintercourse every 1\u20132 days generally recommended."}, {"q": "Can I feel pregnant already?\u200b", "a": "A: Pregnancy symptoms are unlikely this week because implantation and hCG production have \nnot yet occurred."}]'::jsonb, '[]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    3, 'Sesame Seed', '🍎', 1.5, 1,
    'Your pregnancy can now be detected.

By Week 4, the blastocyst has implanted into the uterine lining. Specialized cells begin 
producing hCG, which signals the body to maintain the pregnancy and prevents menstruation. 
Although your baby measures only about 1–2 mm, the blueprint for every organ is already being 
established. Early prenatal care becomes increasingly important, as many of the baby''s major 
organs will begin forming over the next several weeks.', 'The embryo begins taking shape.

This week marks the transition from a blastocyst to an early embryo. 
Three germ layers develop: 
Ectoderm 
Forms: 
●​ Brain 
●​ Spinal cord 
●​ Nervous system 
●​ Skin 
●​ Hair 
●​ Nails 
●​ Eyes 
Mesoderm 
Forms: 
●​ Heart 
●​ Muscles 
●​ Bones 
●​ Kidneys 
●​ Blood vessels 
●​ Reproductive organs 
Endoderm 
Forms: 
●​ Lungs 
●​ Liver 
●​ Pancreas 
●​ Stomach 
●​ Intestines 
●​ Thyroid 
●​ Bladder lining 
The amniotic sac begins developing, providing protection for the embryo. The yolk sac supplies 
nutrients before the placenta becomes fully functional.', 'Your body begins adapting to pregnancy.

Hormonal changes accelerate as hCG rises. The uterus starts supporting the implanted embryo, 
and blood flow to the uterus increases. 
Although there may still be few outward changes, many women begin noticing early pregnancy 
symptoms.', 'Pregnancy hormones rapidly increase.

hCG 
Rapidly increases after implantation. 
Functions: 
●​ Maintains corpus luteum 
●​ Prevents menstruation 
●​ Supports progesterone production 
●​ Detectable by pregnancy tests 
Progesterone 
Continues increasing to: 
●​ Maintain uterine lining 
●​ Reduce uterine contractions 
●​ Support embryo implantation 
Estrogen 
Promotes: 
●​ Placental growth 
●​ Increased blood flow 
●​ Breast tissue development 
Relaxin 
Begins increasing slowly to prepare the body for pregnancy. 
Oxytocin 
Minimal pregnancy-related activity at this stage.',
    'Nutrition now plays a critical role in organ formation.', 'Continue safe physical activity.', 'Fatigue is common as your body adjusts.', 'Emotions may become more intense.', 'Yes. In an uncomplicated pregnancy, sexual intercourse is generally safe.',
    'Travel 
Generally safe. 
Driving 
Safe if you feel well. 
Work 
Most people can continue working normally unless advised otherwise. 
Skincare 
Avoid oral retinoids. Discuss prescription topical treatments with your healthcare provider. 
Hair Dye 
Occasional use is generally considered low risk, but some choose to wait until after the first 
trimester. 
Pets 
Avoid changing cat litter due to toxoplasmosis risk. Wash hands thoroughly after gardening or 
handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies, though many people are unaware they are 
pregnant at this stage.', '🩺 
Appointments 
Schedule your first prenatal appointment, which often occurs around Weeks 8–10 depending on 
local practice and individual circumstances. 
Scans 
Routine ultrasound is usually not performed yet unless medically indicated. 
Tests 
●​ Home pregnancy test (often positive) 
●​ Blood hCG test if clinically indicated 
●​ Review current medications with your healthcare provider 
Vaccines 
Review vaccination status. Live vaccines are generally avoided during pregnancy, while 
recommendations for other vaccines depend on timing and individual risk.', 'PCOS 
Early pregnancy may require closer monitoring if conception occurred after fertility treatment or 
irregular ovulation. 
Thyroid Disorders 
Contact your healthcare provider promptly if pregnancy is confirmed, as thyroid medication often 
requires adjustment. 
Diabetes 
Continue close glucose monitoring and follow your diabetes care plan. Good blood sugar control 
supports healthy fetal development. 
Hypertension 
Review blood pressure medications, as some are not recommended during pregnancy. 
Twin Pregnancy 
Twin pregnancies are not usually detectable by symptoms alone at this stage. 
Previous C-section 
No additional Week 4 care beyond routine early pregnancy guidance unless otherwise advised. 
Previous Miscarriage 
It''s common to feel anxious. Continue prenatal vitamins and attend scheduled appointments. 
Seek support if anxiety becomes overwhelming. 
IVF Pregnancy 
Continue fertility medications exactly as prescribed and attend scheduled monitoring visits.', 'Partners can: 
●​ Celebrate the pregnancy while understanding that emotions may vary. 
●​ Attend early appointments if possible. 
●​ Encourage healthy eating and hydration. 
●​ Share household tasks if fatigue becomes noticeable. 
●​ Listen without judgment to any worries or concerns.',
    '["\u200b Missed period", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Mild nausea", "\u200b Bloating", "\u200b Mild cramping", "\u200b Frequent urination", "\u200b Mood swings", "\u200b Food cravings", "\u200b Food aversions", "\u200b Increased saliva", "\u200b Metallic taste"]'::jsonb, '["\u200b Take prenatal vitamins or folic acid.", "\u200b Stay hydrated.", "\u200b Eat balanced meals rich in protein and folate.", "\u200b Avoid alcohol, smoking, and recreational drugs.", "\u200b Limit caffeine.", "\u200b Get adequate sleep.", "\u200b Exercise moderately if medically appropriate.", "\u200b Schedule your prenatal appointment."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Pill organizer", "\u200b Reusable water bottle", "\u200b Healthy snacks", "\u200b Pregnancy journal", "\u200b Supportive bra", "\u200b Ginger tea or ginger chews (if nausea develops and approved by your healthcare"]'::jsonb, '[]'::jsonb, '[{"q": "Why is my pregnancy test positive now?\u200b", "a": "A: After implantation, cells that will form the placenta begin producing hCG, the hormone \ndetected by pregnancy tests."}, {"q": "Is spotting normal?\u200b", "a": "A: Light spotting can occur in early pregnancy, but heavy bleeding should always be assessed \nby a healthcare professional."}, {"q": "Why am I so tired already?\u200b", "a": "A: Rising progesterone and the energy required to support early pregnancy commonly cause \nfatigue."}, {"q": "Should I stop all medications?\u200b", "a": "A: No. Do not stop prescribed medications without consulting your healthcare provider. Some \nmedications should be continued, adjusted, or changed rather than stopped abruptly."}]'::jsonb, '[]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    4, 'Lentil', '🍎', 2, 1,
    'Your baby''s heart has started beating.

Week 6 is one of the biggest developmental milestones of pregnancy. Your baby''s heart begins 
beating, and organ formation accelerates. Although your baby is still tiny, the foundations for 
every major body system are developing. Pregnancy hormones continue rising rapidly, making 
symptoms more noticeable.', 'The heart begins beating and the embryo grows rapidly.

The embryo is growing quickly. The heart begins beating and circulating blood. Tiny arm and leg 
buds appear, while the brain and spinal cord continue developing. Early facial features, 
including eye and ear structures, begin forming.', 'Pregnancy symptoms often become stronger.

Hormones continue increasing to support your growing baby. Many women notice stronger 
nausea, fatigue, breast tenderness, frequent urination, and food aversions. Your uterus is 
beginning to enlarge, although it''s still too small to show externally.', 'Pregnancy hormones continue rising rapidly.

●​ hCG increases significantly. 
●​ Progesterone supports the uterine lining and slows digestion. 
●​ Estrogen promotes uterine and breast growth. 
●​ Relaxin gradually increases to prepare the body for pregnancy. 
●​ Blood volume begins increasing.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe in uncomplicated pregnancies. 
Driving 
Safe if nausea or dizziness is not affecting your ability to drive. 
Work 
Continue normal work unless symptoms or your healthcare provider suggest modifications. 
Skincare 
Use pregnancy-safe products and avoid oral retinoids. 
Hair Dye 
Occasional use is generally considered low risk, though some choose to delay until after the first 
trimester. 
Pets 
Avoid cleaning cat litter. Wash hands after gardening or handling raw meat. 
Flying 
Generally safe if you have no pregnancy complications.', '🩺 
Appointments 
Confirm or schedule your first prenatal appointment if you haven''t already. 
Scans 
An early ultrasound may be performed in some pregnancies to confirm viability and gestational 
age. 
Tests 
●​ Pregnancy confirmation 
●​ Blood tests (if ordered) 
●​ Blood group and Rh factor 
●​ Initial prenatal screening (depending on healthcare provider) 
Vaccines 
Review recommended vaccinations with your healthcare provider.', 'PCOS 
Continue routine prenatal care and follow any additional monitoring recommended by your 
healthcare provider. 
Thyroid Disorders 
Thyroid hormone levels may need reassessment early in pregnancy. 
Diabetes 
Maintain tight glucose control and attend regular follow-up appointments. 
Hypertension 
Monitor blood pressure and continue pregnancy-safe medications if prescribed. 
Twin Pregnancy 
Symptoms such as nausea and fatigue may be more intense but are not diagnostic of twins. 
Previous C-section 
Routine early pregnancy care unless additional monitoring is advised. 
Previous Miscarriage 
Early ultrasound may provide reassurance if recommended by your healthcare provider. 
IVF Pregnancy 
Continue medications exactly as prescribed and attend fertility follow-up visits.', '●​ Help prepare meals if nausea is severe. 
●​ Encourage hydration. 
●​ Attend appointments together when possible. 
●​ Be patient with emotional and physical changes. 
●​ Help reduce household responsibilities if fatigue is significant.',
    '["\u200b Nausea", "\u200b Vomiting", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Frequent urination", "\u200b Bloating", "\u200b Constipation", "\u200b Mood swings", "\u200b Food cravings", "\u200b Food aversions"]'::jsonb, '["\u200b Take prenatal vitamins", "\u200b Stay hydrated", "\u200b Eat small, nutritious meals", "\u200b Exercise moderately", "\u200b Get enough sleep", "\u200b Avoid alcohol and smoking", "\u200b Monitor symptoms", "\u200b Confirm your prenatal appointment"]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Ginger candies or chews (if approved by your healthcare provider)", "\u200b Healthy snacks", "\u200b Water bottle", "\u200b Comfortable bras", "\u200b Pregnancy journal"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe one-sided abdominal pain", "\u200b Persistent vomiting causing dehydration", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Fainting", "\u200b Severe dizziness", "\u200b Severe pelvic pain"]'::jsonb, '[{"q": "Can my baby''s heartbeat be seen this week?\u200b", "a": "Sometimes. A transvaginal ultrasound may detect cardiac activity around Week 6, but this \nvaries depending on the exact gestational age and individual pregnancy."}, {"q": "Is severe nausea normal?\u200b", "a": "Mild to moderate nausea is common. Persistent vomiting that prevents eating or drinking \nrequires medical evaluation."}, {"q": "Why do I need to urinate so often?\u200b", "a": "Hormonal changes and increased blood flow to the kidneys cause your body to produce more \nurine."}]'::jsonb, '[{"myth": "If you don''t have morning sickness, something is wrong with your pregnancy.", "fact": "Many healthy pregnancies occur without nausea or vomiting."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    5, 'Blueberry', '🍎', 8, 1,
    'Your baby''s growth is accelerating.

Week 7 is a period of rapid development. The embryo is becoming more recognizable with 
developing facial features, tiny limbs, and a rapidly growing brain. Your body continues adjusting 
to pregnancy, and early symptoms may become stronger.', 'The brain and facial features develop rapidly.

Your baby''s brain is forming hundreds of new cells every minute. Tiny arm and leg buds 
continue growing, and fingers and toes begin separating. The heart continues beating, and early 
digestive organs begin forming.', 'Your body is working hard to support your growing baby.

Hormonal changes continue to increase. Many women experience stronger pregnancy 
symptoms, while others may still have only mild symptoms. Your uterus is now about the size of 
a lemon.', 'Hormones continue supporting your pregnancy.

●​ hCG continues rising rapidly. 
●​ Progesterone helps relax muscles and support the uterus. 
●​ Estrogen increases blood flow and breast development. 
●​ Relaxin continues preparing ligaments for pregnancy. 
●​ Blood volume gradually increases.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy is uncomplicated. 
Driving 
Safe unless nausea, dizziness, or fatigue affects your concentration. 
Work 
Continue working if you feel well, but take breaks and stay hydrated. 
Skincare 
Use pregnancy-safe skincare products and avoid retinoid medications. 
Hair Dye 
Occasional hair coloring is generally considered low risk, but discuss concerns with your 
healthcare provider. 
Pets 
Avoid changing cat litter and wash hands thoroughly after handling raw meat or gardening. 
Flying 
Generally safe in uncomplicated pregnancies.', '🩺 
Appointments 
Attend or schedule your first prenatal appointment if it has not already been arranged. 
Scans 
An early ultrasound may be performed to confirm pregnancy location, heartbeat, and gestational 
age. 
Tests 
●​ Blood group and Rh factor 
●​ Complete blood count 
●​ Urine testing 
●​ Infectious disease screening (depending on local guidelines) 
Vaccines 
Discuss vaccination recommendations with your healthcare provider.', 'PCOS 
Continue prescribed medications only under medical supervision and attend recommended 
follow-up appointments. 
Thyroid Disorders 
Early thyroid function monitoring may be recommended, as hormone needs can change during 
pregnancy. 
Diabetes 
Monitor blood glucose closely and follow your pregnancy care plan. 
Hypertension 
Continue blood pressure monitoring and pregnancy-safe medications if prescribed. 
Twin Pregnancy 
Early ultrasound may identify a multiple pregnancy. 
Previous C-section 
Routine prenatal care unless additional monitoring is recommended. 
Previous Miscarriage 
Early ultrasound may provide reassurance if recommended by your healthcare provider. 
IVF Pregnancy 
Continue fertility medications as prescribed and follow specialist monitoring.', '●​ Help with meals and household tasks. 
●​ Be patient with changing energy levels and emotions. 
●​ Attend appointments together when possible. 
●​ Offer reassurance and practical support.',
    '["\u200b Nausea", "\u200b Vomiting", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Mood swings", "\u200b Frequent urination", "\u200b Bloating", "\u200b Constipation", "\u200b Food cravings", "\u200b Food aversions", "\u200b Increased sense of smell", "\u200b Mild dizziness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Get adequate sleep.", "\u200b Avoid alcohol and smoking.", "\u200b Attend prenatal appointments.", "\u200b Track symptoms if helpful."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Healthy snacks", "\u200b Reusable water bottle", "\u200b Comfortable bra", "\u200b Ginger tea or ginger chews (if approved by your healthcare provider)", "\u200b Pregnancy journal"]'::jsonb, '[]'::jsonb, '[{"q": "Is it normal if my symptoms suddenly change?\u200b", "a": "Yes. Pregnancy symptoms can vary from day to day. However, if symptoms stop suddenly and \nyou have pain or bleeding, contact your healthcare provider."}, {"q": "Can I hear my baby''s heartbeat?\u200b", "a": "The heartbeat may be visible on an ultrasound this week, but it usually cannot be heard with a \nhandheld Doppler until later in pregnancy."}, {"q": "Why am I so emotional?\u200b", "a": "Hormonal changes, fatigue, and the emotional adjustment to pregnancy can all contribute to \nmood changes."}]'::jsonb, '[{"myth": "Eating for two means you need to double your food intake.", "fact": "During the first trimester, most people do not need significantly more calories. Focus on \nnutrient-rich foods rather than eating much larger portions."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    6, 'Raspberry', '🍎', 14, 1,
    'Your baby is becoming more recognizable.

Week 8 is a significant stage of development. Your baby''s heart is beating steadily, the brain 
continues growing rapidly, and tiny fingers, toes, eyes, ears, and facial features become more 
defined. Although your baby is still called an embryo, it now resembles a tiny human.', 'Tiny hands, feet, and facial features continue forming.

The embryo continues rapid growth. Fingers and toes become more distinct, joints begin 
forming, and the heart pumps blood throughout the developing body. Internal organs such as 
the liver, kidneys, lungs, and intestines continue developing.', 'Your body is fully adapting to early pregnancy.

Hormones continue rising to support your growing baby. Your uterus has grown to about the 
size of an orange, although it usually isn''t visible externally. Many women experience peak 
first-trimester symptoms during this period.', 'Hormone levels remain high to support your pregnancy.

●​ hCG continues rising and may approach its peak in the coming weeks. 
●​ Progesterone relaxes muscles and supports the uterus. 
●​ Estrogen promotes uterine growth and increased blood flow. 
●​ Relaxin continues softening ligaments. 
●​ Blood volume continues increasing.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy is uncomplicated. 
Driving 
Safe if nausea or dizziness is well controlled. 
Work 
Continue normal work while taking regular breaks and staying hydrated. 
Skincare 
Use pregnancy-safe skincare products and avoid retinoids. 
Hair Dye 
Occasional use is generally considered low risk. Discuss concerns with your healthcare provider 
if needed. 
Pets 
Avoid changing cat litter and practice good hand hygiene after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies.', '🩺 
Appointments 
Your first prenatal appointment may occur around this week, depending on your healthcare 
provider. 
Scans 
An early ultrasound may confirm: 
●​ Pregnancy location 
●​ Number of babies 
●​ Gestational age 
●​ Heartbeat 
Tests 
●​ Blood group and Rh factor 
●​ Complete blood count 
●​ Urine testing 
●​ Infectious disease screening 
●​ Medication review 
Vaccines 
Review vaccination status with your healthcare provider and discuss recommended vaccines 
during pregnancy.', 'PCOS 
Continue regular prenatal care and any additional monitoring recommended by your healthcare 
provider. 
Thyroid Disorders 
Regular thyroid function testing may be recommended to ensure hormone levels remain within 
the target range. 
Diabetes 
Maintain blood glucose within target levels and continue monitoring as advised. 
Hypertension 
Monitor blood pressure regularly and continue pregnancy-safe medications if prescribed. 
Twin Pregnancy 
An ultrasound may confirm a twin pregnancy during this stage. 
Previous C-section 
Routine prenatal care unless additional monitoring is recommended. 
Previous Miscarriage 
Early ultrasound may provide reassurance and confirm pregnancy progression. 
IVF Pregnancy 
Continue fertility medications as directed and attend all scheduled monitoring appointments.', '●​ Help with household tasks if fatigue is significant. 
●​ Encourage healthy eating and hydration. 
●​ Attend prenatal visits together when possible. 
●​ Be understanding if nausea or mood changes affect daily life. 
●​ Celebrate pregnancy milestones together.',
    '["\u200b Nausea", "\u200b Vomiting", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Frequent urination", "\u200b Bloating", "\u200b Constipation", "\u200b Mood swings", "\u200b Heartburn", "\u200b Food cravings", "\u200b Food aversions", "\u200b Increased saliva"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat small, balanced meals.", "\u200b Exercise moderately.", "\u200b Get enough sleep.", "\u200b Avoid alcohol and smoking.", "\u200b Attend prenatal appointments.", "\u200b Monitor symptoms and report concerning changes."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Healthy snacks", "\u200b Water bottle", "\u200b Comfortable bra", "\u200b Ginger products for nausea (if approved by your healthcare provider)", "\u200b Pregnancy journal"]'::jsonb, '[]'::jsonb, '[{"q": "Is it normal if my nausea is getting worse?\u200b", "a": "Yes. Many women experience peak nausea between Weeks 8 and 10."}, {"q": "Can my baby move already?\u200b", "a": "Yes. Tiny spontaneous movements begin, but they are too small to be felt."}, {"q": "Why am I so tired all the time?\u200b", "a": "Your body is producing hormones and supporting rapid fetal development, which requires \nsignificant energy."}]'::jsonb, '[{"myth": "You should avoid all exercise during pregnancy.", "fact": "Moderate exercise is generally recommended during uncomplicated pregnancies and \nsupports overall maternal and fetal health."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    7, 'Cherry', '🍎', 2.3, 2,
    'Your baby is becoming more active every day.

Week 9 is an important milestone because your baby''s body is becoming more developed and 
human-like. While all the major organs are present, they continue to grow and mature. Your 
body continues adapting to pregnancy, and symptoms may still be strong due to high hormone 
levels.', 'Your baby''s tiny body is becoming more complete.

The head is still proportionally large, but facial features continue developing. Tiny fingers and 
toes are fully separated, elbows and knees can bend, and the heart has four chambers. Internal 
organs continue growing and becoming more functional.', 'Your uterus continues growing to support your baby.

Your uterus is now about the size of a grapefruit. Hormonal changes continue affecting many 
body systems, and symptoms such as nausea, breast tenderness, and fatigue may remain 
noticeable.', 'Hormones continue supporting your baby''s rapid growth.

●​ hCG remains very high and may begin reaching its peak. 
●​ Progesterone helps maintain pregnancy and slows digestion. 
●​ Estrogen supports uterine growth and increased blood supply. 
●​ Relaxin continues loosening ligaments. 
●​ Blood volume continues increasing.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy is progressing normally. 
Driving 
Safe if you are not experiencing severe dizziness or fatigue. 
Work 
Continue working while taking regular breaks, staying hydrated, and avoiding prolonged 
standing if uncomfortable. 
Skincare 
Choose pregnancy-safe skincare and avoid retinoid-based products. 
Hair Dye 
Occasional use is generally considered low risk. Discuss any concerns with your healthcare 
provider. 
Pets 
Avoid changing cat litter and wash your hands thoroughly after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies.', '🩺 
Appointments 
Attend your first prenatal appointment if scheduled this week. 
Scans 
An early ultrasound may confirm: 
●​ Baby''s heartbeat 
●​ Gestational age 
●​ Due date 
●​ Number of babies 
Tests 
●​ Blood tests 
●​ Urine tests 
●​ Blood group and Rh factor 
●​ Initial prenatal screening 
●​ Review of current medications 
Vaccines 
Discuss recommended vaccines with your healthcare provider.', 'PCOS 
Continue regular prenatal care and monitor blood sugar if recommended. 
Thyroid Disorders 
Thyroid hormone levels may need continued monitoring throughout the first trimester. 
Diabetes 
Maintain excellent blood sugar control to support healthy fetal development. 
Hypertension 
Continue monitoring blood pressure and follow your treatment plan. 
Twin Pregnancy 
Symptoms may be stronger, but ultrasound is needed for confirmation. 
Previous C-section 
Routine prenatal care unless your healthcare provider recommends additional monitoring. 
Previous Miscarriage 
Continue follow-up appointments and seek support if anxiety becomes overwhelming. 
IVF Pregnancy 
Continue specialist follow-up and prescribed medications as directed.', '●​ Help prepare nutritious meals. 
●​ Encourage rest and hydration. 
●​ Attend appointments together. 
●​ Support emotionally during mood changes. 
●​ Help reduce daily stress by sharing responsibilities.',
    '["\u200b Nausea", "\u200b Vomiting", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Mood swings", "\u200b Frequent urination", "\u200b Bloating", "\u200b Heartburn", "\u200b Constipation", "\u200b Increased saliva", "\u200b Food cravings", "\u200b Food aversions"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Get enough sleep.", "\u200b Avoid alcohol and smoking.", "\u200b Attend scheduled appointments.", "\u200b Track symptoms if helpful."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Healthy snacks", "\u200b Water bottle", "\u200b Comfortable bras", "\u200b Pregnancy journal", "\u200b Small healthy meal containers"]'::jsonb, '[]'::jsonb, '[{"q": "Can my baby move already?\u200b", "a": "Yes. Your baby is making tiny movements, but they are too small to be felt."}, {"q": "Is it normal for nausea to continue?\u200b", "a": "Yes. Many women continue experiencing nausea until around Weeks 12\u201314, although timing \nvaries."}, {"q": "Why am I so bloated?\u200b", "a": "Progesterone slows digestion, which can cause bloating and constipation during early \npregnancy."}]'::jsonb, '[{"myth": "If your morning sickness is severe, you''re definitely having twins.", "fact": "Severe nausea can occur in both singleton and twin pregnancies. An ultrasound is \nneeded to determine how many babies you are carrying."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    8, 'Strawberry', '🍎', 3.1, 4,
    'Your baby''s major organs are now in place.

Week 10 marks an important milestone in pregnancy. Nearly all major organs have formed, and 
your baby is transitioning from building organs to growing and refining them. Although still very 
small, your baby looks much more like a tiny human.', 'Your baby''s body is becoming more developed every day.

The baby''s heart is fully functioning, fingers and toes are completely separated, and tiny 
fingernails begin developing. The brain continues rapid growth, while muscles and joints allow 
more frequent movements. External ears become more defined, and tooth buds begin forming 
beneath the gums.', 'Your body continues adjusting to support rapid fetal growth.

Hormone levels remain high, although some women may begin noticing slight improvements in 
nausea over the coming weeks. Your uterus has grown significantly and is now roughly the size 
of a grapefruit.', 'Hormone levels remain high while the placenta develops.

●​ hCG remains elevated and may begin plateauing soon. 
●​ Progesterone continues supporting the pregnancy. 
●​ Estrogen promotes uterine growth and breast development. 
●​ Relaxin helps soften connective tissues. 
●​ Blood volume continues increasing.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe for uncomplicated pregnancies. 
Driving 
Safe if you feel alert and are not experiencing significant dizziness. 
Work 
Continue working while taking regular breaks, staying hydrated, and avoiding prolonged 
standing if uncomfortable. 
Skincare 
Continue using pregnancy-safe skincare products and avoid retinoids. 
Hair Dye 
Occasional use is generally considered low risk. Consult your healthcare provider if you have 
concerns. 
Pets 
Avoid changing cat litter and maintain good hand hygiene after handling raw meat or gardening. 
Flying 
Generally safe in uncomplicated pregnancies.', '🩺 
Appointments 
Attend your scheduled prenatal appointment and discuss any concerns or symptoms. 
Scans 
An ultrasound may confirm: 
●​ Baby''s heartbeat 
●​ Growth 
●​ Due date 
●​ Number of babies 
Tests 
●​ Routine prenatal blood tests 
●​ Urine testing 
●​ Blood pressure measurement 
●​ Weight assessment 
●​ Discussion of first-trimester genetic screening if appropriate 
Vaccines 
Discuss recommended vaccinations based on your pregnancy stage and health history.', 'PCOS 
Continue regular prenatal care and monitor blood sugar if recommended. 
Thyroid Disorders 
Regular thyroid function testing may continue during the first trimester. 
Diabetes 
Maintain target blood glucose levels and attend specialist appointments as advised. 
Hypertension 
Monitor blood pressure regularly and continue pregnancy-safe medications if prescribed. 
Twin Pregnancy 
More frequent monitoring may be recommended after confirmation of a twin pregnancy. 
Previous C-section 
Routine prenatal care unless your healthcare provider advises additional monitoring. 
Previous Miscarriage 
Attend scheduled follow-up appointments and discuss any concerns promptly. 
IVF Pregnancy 
Continue specialist follow-up and prescribed medications as directed.', '●​ Encourage healthy eating and hydration. 
●​ Attend prenatal appointments together. 
●​ Help with household responsibilities if fatigue persists. 
●​ Be patient and supportive during emotional changes. 
●​ Celebrate each pregnancy milestone together.',
    '["\u200b Nausea", "\u200b Vomiting", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Frequent urination", "\u200b Constipation", "\u200b Heartburn", "\u200b Mood swings", "\u200b Food cravings", "\u200b Food aversions", "\u200b Mild headaches", "\u200b Increased sense of smell"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Get enough sleep.", "\u200b Avoid alcohol and smoking.", "\u200b Attend prenatal appointments.", "\u200b Monitor any new or concerning symptoms."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Healthy snacks", "\u200b Reusable water bottle", "\u200b Comfortable clothing", "\u200b Pregnancy journal", "\u200b Pill organizer"]'::jsonb, '[]'::jsonb, '[{"q": "Has my baby''s heart fully developed?\u200b", "a": "The heart has formed and is functioning, but like all organs, it will continue growing and \nmaturing throughout pregnancy."}, {"q": "Is it normal if my nausea hasn''t improved yet?\u200b", "a": "Yes. Many women continue experiencing nausea until around Weeks 12\u201314, though everyone''s \nexperience is different."}, {"q": "Can stress harm my baby?\u200b", "a": "Occasional everyday stress is common. Persistent or overwhelming stress should be discussed \nwith your healthcare provider so you can receive appropriate support."}]'::jsonb, '[{"myth": "You should avoid all fish during pregnancy.", "fact": "Low-mercury fish such as salmon and sardines provide beneficial omega-3 fatty acids and \nare generally recommended as part of a balanced pregnancy diet, while high-mercury fish \nshould be avoided."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    9, 'Fig', '🍎', 4.1, 7,
    'Your baby is now officially a fetus.

Week 11 is a major developmental milestone. The embryo has transitioned into the fetal stage, 
meaning all major organs have been formed and will now continue growing and maturing. Your 
baby is becoming more active every day, although these movements are still too small to feel.', 'Rapid growth and development continue.

Your baby''s head is becoming more proportional to the body. Bones continue hardening, fingers 
and toes are fully formed, and fingernails begin growing. The liver starts producing red blood 
cells, and the kidneys begin producing urine. Facial features become clearer, and tiny tooth 
buds continue developing beneath the gums.', 'Your body continues supporting rapid fetal growth.

Your uterus continues expanding and may now be just above your pelvic bone. Hormone levels 
remain high, but for some women, nausea may gradually begin to improve. Blood volume 
continues increasing to support your growing baby.', 'Hormones continue supporting fetal growth.

●​ hCG may begin gradually declining after reaching its peak. 
●​ Progesterone remains high to support the pregnancy. 
●​ Estrogen continues promoting uterine growth and increased blood flow. 
●​ Relaxin continues softening joints and ligaments. 
●​ Blood volume continues expanding.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy remains uncomplicated. 
Driving 
Safe if you feel alert and comfortable. 
Work 
Continue working while taking regular breaks and staying hydrated. 
Skincare 
Continue pregnancy-safe skincare and avoid retinoids. 
Hair Dye 
Occasional hair coloring is generally considered low risk. 
Pets 
Avoid changing cat litter and wash your hands after gardening or handling raw meat. 
Flying 
Generally safe during an uncomplicated pregnancy.', '🩺 
Appointments 
Continue routine prenatal care and discuss any concerns with your healthcare provider. 
Scans 
Your healthcare provider may schedule the 11–13+6 week dating or nuchal translucency 
(NT) ultrasound, depending on local practice. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ First-trimester genetic screening (if chosen) 
●​ Blood tests as recommended 
Vaccines 
Discuss vaccination recommendations appropriate for your stage of pregnancy and health 
history.', 'PCOS 
Continue regular prenatal monitoring and follow your healthcare provider''s recommendations. 
Thyroid Disorders 
Regular thyroid function tests may still be needed during the first trimester. 
Diabetes 
Monitor blood glucose closely and attend specialist appointments. 
Hypertension 
Continue monitoring blood pressure and take pregnancy-safe medications as prescribed. 
Twin Pregnancy 
Twin pregnancies may require additional ultrasounds and more frequent monitoring. 
Previous C-section 
Routine prenatal care unless additional follow-up is advised. 
Previous Miscarriage 
Continue scheduled prenatal care and discuss any new symptoms promptly. 
IVF Pregnancy 
Continue specialist follow-up according to your fertility team''s recommendations.', '●​ Attend appointments together if possible. 
●​ Encourage healthy habits. 
●​ Help reduce stress by sharing daily responsibilities. 
●​ Celebrate each pregnancy milestone. 
●​ Listen and provide emotional reassurance.',
    '["\u200b Mild nausea", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Heartburn", "\u200b Constipation", "\u200b Frequent urination", "\u200b Mood swings", "\u200b Food cravings", "\u200b Food aversions", "\u200b Increased saliva", "\u200b Mild headaches"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Get enough sleep.", "\u200b Avoid alcohol and smoking.", "\u200b Attend prenatal appointments.", "\u200b Monitor your symptoms."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Comfortable bras", "\u200b Healthy snacks", "\u200b Water bottle", "\u200b Pregnancy journal", "\u200b Comfortable maternity leggings if regular clothing is becoming tight"]'::jsonb, '[]'::jsonb, '[{"q": "Is my baby fully developed now?\u200b", "a": "Most major organs have formed, but they will continue growing and maturing throughout the \nrest of pregnancy."}, {"q": "Can I feel my baby moving?\u200b", "a": "Not yet. Your baby is moving often, but the movements are still too small to be felt."}, {"q": "Is it normal if nausea is improving?\u200b", "a": "Yes. Many women begin noticing improvement around Weeks 11\u201314, although every \npregnancy is different."}]'::jsonb, '[{"myth": "Once the first trimester is almost over, all pregnancy risks disappear.", "fact": "The risk of miscarriage generally decreases after the first trimester, but regular prenatal \ncare remains important throughout pregnancy."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    10, 'Lime', '🍎', 5.4, 14,
    'You''ve completed your first trimester.

Week 12 is a significant milestone in pregnancy. Your baby''s major organs are fully formed and 
continue to mature. The placenta now plays a larger role in nourishing your baby, and the risk of 
miscarriage is generally lower than in the earliest weeks of pregnancy. Many women also begin 
feeling more energetic during this period.', 'Your baby is growing stronger every day.

Your baby is now officially a fetus with all major organs in place. Bones continue hardening, 
muscles strengthen, and reflexes improve. Fingers and toes are fully developed, fingernails 
continue growing, and facial muscles begin making expressions. The digestive system starts 
practicing movements, and the kidneys continue producing urine.', 'You may start feeling more like yourself again.

Many women notice a gradual decrease in nausea and fatigue as the placenta becomes more 
established. Your uterus continues growing and may rise above the pelvic bone. A small baby 
bump may begin to appear, especially if this is not your first pregnancy.', 'Hormones begin stabilizing.

●​ hCG levels begin declining after reaching their peak. 
●​ Progesterone remains high to support the pregnancy. 
●​ Estrogen continues supporting fetal growth. 
●​ Relaxin continues loosening ligaments. 
●​ The placenta becomes the primary source of several pregnancy hormones.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy is progressing normally. 
Driving 
Safe if you feel comfortable and alert. 
Work 
Continue working while taking breaks, stretching regularly, and staying hydrated. 
Skincare 
Use pregnancy-safe skincare products and avoid retinoid medications. 
Hair Dye 
Occasional hair coloring is generally considered low risk. Consult your healthcare provider if you 
have specific concerns. 
Pets 
Avoid changing cat litter. Wash hands after handling raw meat or gardening. 
Flying 
Generally safe for uncomplicated pregnancies. If traveling, move around regularly and stay 
hydrated.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss any ongoing symptoms or concerns. 
Scans 
The dating scan and nuchal translucency (NT) scan (where offered) are commonly 
performed between 11 weeks and 13 weeks + 6 days. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ First-trimester genetic screening (if chosen) 
●​ Blood tests as recommended 
Vaccines 
Review recommended vaccinations with your healthcare provider based on your pregnancy 
stage and medical history.', 'PCOS 
Continue routine prenatal monitoring and follow your healthcare provider''s recommendations. 
Thyroid Disorders 
Regular thyroid monitoring may continue, and medication doses may require adjustment. 
Diabetes 
Maintain blood glucose within target levels and attend all recommended prenatal visits. 
Hypertension 
Monitor blood pressure regularly and continue pregnancy-safe treatment if prescribed. 
Twin Pregnancy 
Twin pregnancies may require additional growth monitoring and more frequent appointments. 
Previous C-section 
Routine prenatal care continues unless your healthcare provider recommends additional 
follow-up. 
Previous Miscarriage 
The overall risk of miscarriage is lower after the first trimester, but continue attending routine 
prenatal care. 
IVF Pregnancy 
Continue specialist care as recommended and follow your fertility team''s instructions.', '●​ Celebrate reaching the end of the first trimester. 
●​ Continue attending appointments together. 
●​ Encourage healthy habits. 
●​ Help with household tasks when needed. 
●​ Offer emotional reassurance and prepare together for the second trimester.',
    '["\u200b Mild nausea", "\u200b Fatigue", "\u200b Breast tenderness", "\u200b Frequent urination", "\u200b Constipation", "\u200b Heartburn", "\u200b Mild headaches", "\u200b Mood changes", "\u200b Increased appetite", "\u200b Mild dizziness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Avoid alcohol and smoking.", "\u200b Attend prenatal appointments.", "\u200b Monitor any unusual symptoms."]'::jsonb, '["\u200b Prenatal vitamins", "\u200b Comfortable maternity clothing", "\u200b Supportive bra", "\u200b Healthy snacks", "\u200b Water bottle", "\u200b Pregnancy pillow (if desired)"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Persistent vomiting causing dehydration", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Fainting", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands accompanied by severe headache or vision"]'::jsonb, '[{"q": "Is my miscarriage risk lower now?\u200b", "a": "Yes. For many pregnancies, the risk of miscarriage decreases significantly after the first \ntrimester, though regular prenatal care remains important."}, {"q": "Why is my nausea improving?\u200b", "a": "Many women notice improvement because hCG levels begin to stabilize and the placenta takes \nover much of the hormone production."}, {"q": "Can I start showing now?\u200b", "a": "Some women, particularly those who have been pregnant before, may notice a small baby \nbump by Week 12, while others may not show until later."}]'::jsonb, '[{"myth": "Once you reach Week 12, pregnancy is completely risk-free.", "fact": "While the risk of miscarriage generally decreases after the first trimester, ongoing prenatal \ncare remains essential to monitor both maternal and fetal health."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    11, 'Peach', '🍎', 6.5, 20,
    'Welcome to the second trimester.

Week 13 marks the beginning of the second trimester, often considered one of the most 
comfortable stages of pregnancy. As your placenta takes over hormone production, early 
pregnancy symptoms like nausea often improve. Your baby is growing rapidly and becoming 
more active every day.', 'Your baby is growing quickly and becoming more active.

Your baby''s body is catching up with the head in size, creating a more balanced appearance. 
Bones continue hardening, muscles strengthen, and tiny fingerprints begin forming. The 
intestines move into their permanent position inside the abdomen, and vocal cords start 
developing.', 'You may start feeling more energetic.

Many women experience a noticeable improvement in energy levels and appetite. Your uterus 
continues growing and may now be felt just above the pelvic bone. A small baby bump becomes 
more noticeable for many mothers.', 'Hormones become more stable.

●​ hCG levels continue to decrease from their peak. 
●​ Progesterone remains high to support pregnancy. 
●​ Estrogen supports uterine growth and increased blood flow. 
●​ Relaxin continues loosening joints and ligaments. 
●​ The placenta becomes the primary hormone-producing organ.',
    NULL, NULL, NULL, NULL, 'Yes, sex is generally safe during an uncomplicated pregnancy.',
    'Travel 
Generally safe. If traveling long distances, take breaks to stretch and stay hydrated. 
Driving 
Safe while wearing the seat belt correctly (lap belt below the abdomen). 
Work 
Continue working with regular movement breaks and good posture. 
Skincare 
Use sunscreen daily, as pregnancy may increase skin sensitivity and pigmentation. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Avoid cleaning cat litter and practice good hand hygiene. 
Flying 
Generally safe for uncomplicated pregnancies. Check airline policies before traveling.', '🩺 
Appointments 
Attend your routine prenatal visit. 
Scans 
If not already completed, the dating scan or nuchal translucency (NT) scan may still occur 
during this week depending on scheduling. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ First-trimester screening (if chosen) 
●​ Discussion of second-trimester screening 
Vaccines 
Review vaccination recommendations based on your pregnancy stage and local guidelines.', 'PCOS 
Continue routine prenatal care and monitor blood sugar if advised. 
Thyroid Disorders 
Continue thyroid function monitoring and medication adjustments if needed. 
Diabetes 
Continue monitoring blood glucose and follow your diabetes care plan. 
Hypertension 
Monitor blood pressure regularly and attend all prenatal visits. 
Twin Pregnancy 
Twin pregnancies require closer monitoring and may involve more frequent ultrasounds. 
Previous C-section 
Routine prenatal care continues unless additional monitoring is recommended. 
Previous Miscarriage 
Continue regular prenatal care and discuss any concerns with your healthcare provider. 
IVF Pregnancy 
Continue specialist follow-up according to your fertility team''s recommendations.', '●​ Encourage healthy eating and exercise. 
●​ Attend prenatal appointments together. 
●​ Help prepare for the baby''s arrival. 
●​ Support emotional well-being. 
●​ Spend quality time together before the baby arrives.',
    '["\u200b Increased energy", "\u200b Mild nausea", "\u200b Mild fatigue", "\u200b Heartburn", "\u200b Constipation", "\u200b Increased appetite", "\u200b Round ligament pain", "\u200b Breast fullness", "\u200b Mild headaches", "\u200b Nasal congestion"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Attend prenatal appointments.", "\u200b Monitor any new symptoms.", "\u200b Practice stress management."]'::jsonb, '["\u200b Maternity clothes", "\u200b Comfortable supportive bra", "\u200b Pregnancy pillow", "\u200b Reusable water bottle", "\u200b Healthy snacks", "\u200b Pregnancy-safe skincare products"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Severe headache with vision changes", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Persistent vomiting causing dehydration"]'::jsonb, '[{"q": "Is Week 13 considered the second trimester?\u200b", "a": "Yes. Week 13 marks the beginning of the second trimester in most medical guidelines."}, {"q": "Why am I feeling more energetic?\u200b", "a": "Many women notice improved energy because hCG levels decrease while the placenta takes \nover hormone production."}, {"q": "Can I feel my baby moving?\u200b", "a": "Some women, especially those who have been pregnant before, may notice very subtle \nmovements in the coming weeks, but most first-time mothers feel movement later."}]'::jsonb, '[{"myth": "Once you enter the second trimester, you no longer need prenatal vitamins.", "fact": "Prenatal vitamins remain important throughout pregnancy to support your baby''s growth \nand help meet your nutritional needs."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    12, 'Lemon', '🍎', 8, 40,
    'Your baby is growing taller and stronger.

Week 14 marks the beginning of a period of rapid growth. Your baby''s organs continue maturing 
while muscles, bones, and nerves work together to produce smoother movements. Many 
mothers begin enjoying the "honeymoon phase" of pregnancy with more energy and fewer 
first-trimester symptoms.', 'Your baby''s body is growing quickly.

The baby''s neck becomes longer, allowing the head to sit more upright. Fine body hair called 
lanugo begins developing to help protect the skin. The baby can make facial expressions, 
stretch, swallow amniotic fluid, and move the arms and legs more smoothly.', 'Your pregnancy becomes more visible.

Your uterus continues expanding above the pelvis, making your baby bump more noticeable. 
Many women feel more energetic and experience less nausea. Some may notice mild stretching 
sensations as the uterus grows.', 'The placenta is now doing most of the work.

●​ hCG levels continue stabilizing. 
●​ Progesterone supports uterine growth and may continue slowing digestion. 
●​ Estrogen increases blood flow to the uterus and breasts. 
●​ Relaxin keeps joints and ligaments flexible. 
●​ Blood volume continues increasing to support your growing baby.',
    NULL, NULL, NULL, NULL, 'Yes, sex is generally safe in uncomplicated pregnancies.',
    'Travel 
Generally safe. Take regular walking breaks during long trips and stay hydrated. 
Driving 
Continue wearing your seat belt correctly with the lap belt below your abdomen. 
Work 
Maintain good posture, stretch regularly, and avoid standing for prolonged periods without 
breaks. 
Skincare 
Pregnancy may increase skin sensitivity. Use sunscreen daily and choose pregnancy-safe 
skincare products. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Avoid changing cat litter and wash hands after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies. Check airline travel policies if flying.', '🩺 
Appointments 
Attend your routine prenatal appointment. 
Scans 
Most routine ultrasounds are completed later, around 18–22 weeks, unless additional imaging is 
medically indicated. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Review of first-trimester screening results 
●​ Discussion of second-trimester screening if appropriate 
Vaccines 
Follow your healthcare provider''s recommendations based on your pregnancy stage and local 
immunization guidelines.', 'PCOS 
Continue routine prenatal monitoring and follow dietary recommendations if blood sugar 
monitoring is required. 
Thyroid Disorders 
Continue medication as prescribed and monitor thyroid function when recommended. 
Diabetes 
Maintain target blood glucose levels through diet, exercise, medication, or insulin if prescribed. 
Hypertension 
Continue blood pressure monitoring and attend all prenatal visits. 
Twin Pregnancy 
Additional ultrasounds and closer monitoring may be recommended. 
Previous C-section 
Routine prenatal care continues unless additional assessment is required. 
Previous Miscarriage 
Continue regular prenatal visits and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue following your fertility specialist''s pregnancy care recommendations.', '●​ Encourage daily walks or light exercise together. 
●​ Help prepare nutritious meals. 
●​ Attend prenatal visits when possible. 
●​ Listen to any concerns without judgment. 
●​ Support healthy sleep habits and stress management.',
    '["\u200b Increased appetite", "\u200b Mild fatigue", "\u200b Heartburn", "\u200b Constipation", "\u200b Nasal congestion", "\u200b Mild headaches", "\u200b Round ligament pain", "\u200b Increased vaginal discharge", "\u200b Mild backache", "\u200b Bleeding gums"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice good oral hygiene.", "\u200b Attend scheduled prenatal appointments.", "\u200b Monitor any unusual symptoms."]'::jsonb, '["\u200b Maternity clothes", "\u200b Supportive maternity bra", "\u200b Pregnancy pillow", "\u200b Comfortable walking shoes", "\u200b Water bottle", "\u200b Pregnancy-safe sunscreen"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing"]'::jsonb, '[{"q": "Is it normal to have more energy now?\u200b", "a": "Yes. Many women experience increased energy during the second trimester as hormone levels \nstabilize."}, {"q": "Why do I have round ligament pain?\u200b", "a": "As your uterus grows, the supporting ligaments stretch, causing brief, sharp pains or aches, \nespecially when changing positions."}, {"q": "Can I feel my baby moving yet?\u200b", "a": "Some women who have been pregnant before may notice subtle movements, but most \nfirst-time mothers feel movement between Weeks 16 and 20."}]'::jsonb, '[{"myth": "If your belly is small, your baby isn''t growing properly.", "fact": "Belly size varies greatly depending on body type, muscle tone, previous pregnancies, and \nthe baby''s position. Your healthcare provider monitors your baby''s growth through examinations \nand ultrasound rather than belly size alone."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    13, 'Apple', '🍎', 9.5, 65,
    'Your baby''s movements are becoming more coordinated.

Week 15 focuses on growth and movement. Your baby''s skeleton continues hardening, muscles 
become stronger, and joints allow smoother movements. Although most first-time mothers may 
not feel movement yet, babies are actively stretching, kicking, and rolling inside the uterus.', 'Your baby is practicing movement every day.

Bones continue replacing cartilage, making the skeleton stronger. The baby''s skin remains thin 
and translucent, while lanugo (fine hair) covers much of the body. Taste buds continue 
developing, and the baby practices swallowing amniotic fluid, helping the digestive system 
mature.', 'Your growing baby bump becomes more noticeable.

Your uterus continues expanding upward into your abdomen, making pregnancy more visible. 
Increased blood flow supports your growing baby and placenta. Many women feel healthier and 
more energetic compared to the first trimester.', 'Your pregnancy hormones continue supporting growth.

●​ Progesterone remains high to maintain the pregnancy. 
●​ Estrogen increases blood flow and supports fetal development. 
●​ Relaxin continues loosening joints and ligaments. 
●​ Blood volume continues expanding to meet your baby''s increasing needs. 
●​ The placenta is now fully supporting hormone production.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe. Take breaks every 1–2 hours during long journeys to stretch and walk. 
Driving 
Wear your seat belt correctly, placing the lap belt below your abdomen. 
Work 
Continue taking regular breaks, stretching, and maintaining good posture throughout the day. 
Skincare 
Pregnancy pigmentation (melasma) may become more noticeable. Wear sunscreen daily. 
Hair Dye 
Occasional hair coloring is generally considered low risk during pregnancy. 
Pets 
Continue avoiding cat litter and wash hands thoroughly after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies. Stay hydrated and walk periodically during 
longer flights.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss any new symptoms. 
Scans 
No routine scan is usually scheduled this week, although preparations for the 18–22 week 
anatomy scan may be discussed. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Discussion of maternal serum screening (where applicable) 
●​ Review of overall pregnancy progress 
Vaccines 
Discuss vaccination recommendations based on your health status and local guidelines.', 'PCOS 
Continue regular prenatal care and monitor blood sugar if recommended. 
Thyroid Disorders 
Continue medication and thyroid function monitoring as advised. 
Diabetes 
Monitor blood glucose carefully and attend all scheduled appointments. 
Hypertension 
Monitor blood pressure and continue pregnancy-safe medications if prescribed. 
Twin Pregnancy 
Twin pregnancies usually require more frequent prenatal visits and ultrasounds. 
Previous C-section 
Routine prenatal care continues unless additional assessment is needed. 
Previous Miscarriage 
Continue routine prenatal monitoring and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue following your obstetrician''s and fertility specialist''s recommendations.', '●​ Join your partner for walks or prenatal exercise. 
●​ Help with household tasks. 
●​ Attend prenatal appointments when possible. 
●​ Encourage healthy eating and hydration. 
●​ Begin discussing your birth plan and parenting goals together.',
    '["\u200b Increased appetite", "\u200b Mild backache", "\u200b Round ligament pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Mild headaches", "\u200b Nasal congestion", "\u200b Bleeding gums", "\u200b Increased vaginal discharge", "\u200b Mild swelling"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice good posture.", "\u200b Attend prenatal appointments.", "\u200b Monitor any unusual symptoms."]'::jsonb, '["\u200b Comfortable maternity clothes", "\u200b Supportive walking shoes", "\u200b Pregnancy pillow", "\u200b Water bottle", "\u200b Healthy snacks", "\u200b Stretch mark moisturizer (optional)"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing"]'::jsonb, '[{"q": "Can I feel my baby moving this week?\u200b", "a": "Some women, especially those who have been pregnant before, may begin feeling light \nfluttering sensations (\"quickening\"). Many first-time mothers may not notice movement until \nWeeks 16\u201320."}, {"q": "Is round ligament pain normal?\u200b", "a": "Yes. As the uterus grows, stretching of the supporting ligaments can cause brief, sharp pains, \nparticularly when standing up quickly or changing positions."}, {"q": "Why are my gums bleeding?\u200b", "a": "Pregnancy hormones increase blood flow to the gums, making them more sensitive and prone \nto bleeding. Maintaining good oral hygiene is important."}]'::jsonb, '[{"myth": "If you don''t feel your baby move by Week 15, something is wrong.", "fact": "Most first-time mothers don''t feel fetal movement until around Weeks 16\u201320. This is \ncompletely normal."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    14, 'Avocado', '🍎', 10.5, 90,
    'Your baby''s movements are becoming stronger.

Week 16 is an exciting milestone as your baby''s muscles, nerves, and skeleton continue 
working together, allowing smoother and stronger movements. Many mothers start enjoying 
increased energy, a growing baby bump, and fewer first-trimester symptoms.', 'Your baby is becoming stronger and more active.

Your baby''s muscles continue developing, allowing coordinated movements of the arms, legs, 
fingers, and toes. The skeleton becomes stronger as calcium is deposited into the bones. Facial 
muscles continue maturing, allowing blinking, swallowing, and facial expressions.', 'Your pregnancy becomes more noticeable.

Your uterus continues expanding, making your baby bump more visible. Many women 
experience increased energy and improved appetite. Some may begin feeling their baby''s first 
gentle kicks or fluttering sensations.', 'Hormones continue supporting steady fetal growth.

●​ Progesterone continues relaxing muscles and supporting the uterus. 
●​ Estrogen increases blood flow throughout your body. 
●​ Relaxin helps soften ligaments and joints. 
●​ Blood volume continues increasing. 
●​ The placenta provides oxygen, nutrients, and hormones to support your growing baby.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe. Stay hydrated and take walking breaks during long journeys. 
Driving 
Always wear your seat belt correctly with the lap belt positioned below your abdomen. 
Work 
Take regular breaks, stretch often, and maintain good posture if sitting for long periods. 
Skincare 
Continue using sunscreen daily and pregnancy-safe skincare products. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid changing cat litter and wash hands thoroughly after gardening or handling raw meat. 
Flying 
Generally safe in uncomplicated pregnancies. Check airline policies if planning air travel.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss any new symptoms, including fetal movements. 
Scans 
Your healthcare provider may discuss or schedule the 18–22 week anatomy scan. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Review of screening results 
●​ Maternal serum screening (if applicable) 
Vaccines 
Follow your healthcare provider''s recommendations regarding vaccinations during pregnancy.', 'PCOS 
Continue routine prenatal monitoring and maintain healthy blood sugar levels if advised. 
Thyroid Disorders 
Continue medication and regular thyroid function testing. 
Diabetes 
Monitor blood glucose closely and follow dietary recommendations. 
Hypertension 
Monitor blood pressure regularly and attend all prenatal visits. 
Twin Pregnancy 
Twin pregnancies require additional monitoring and may involve more frequent ultrasounds. 
Previous C-section 
Routine prenatal care continues unless additional monitoring is recommended. 
Previous Miscarriage 
Continue attending routine appointments and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue specialist follow-up according to your obstetrician''s recommendations.', '●​ Celebrate the first baby movements together if they begin. 
●​ Attend prenatal appointments. 
●​ Encourage healthy meals and exercise. 
●​ Help with physically demanding household tasks. 
●​ Continue planning for your baby''s arrival.',
    '["\u200b Increased appetite", "\u200b Mild backache", "\u200b Round ligament pain", "\u200b Constipation", "\u200b Heartburn", "\u200b Mild leg cramps", "\u200b Nasal congestion", "\u200b Bleeding gums", "\u200b Mild swelling", "\u200b First fetal movements"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Stretch regularly.", "\u200b Attend prenatal appointments.", "\u200b Monitor your baby''s movements if you''ve started feeling them."]'::jsonb, '["\u200b Maternity clothing", "\u200b Pregnancy pillow", "\u200b Comfortable walking shoes", "\u200b Supportive maternity bra", "\u200b Water bottle", "\u200b Healthy snacks"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing"]'::jsonb, '[{"q": "What does the baby''s first movement feel like?\u200b", "a": "Many mothers describe early movements as gentle flutters, bubbles, butterflies, or light tapping \ninside the abdomen."}, {"q": "Should I be worried if I don''t feel movement yet?\u200b", "a": "No. Many first-time mothers do not feel movement until between Weeks 18 and 20. This is \ncompletely normal."}, {"q": "Why am I getting leg cramps?\u200b", "a": "Leg cramps may be related to changes in circulation, muscle fatigue, and mineral balance. \nGentle stretching, hydration, and adequate calcium and magnesium intake may help."}]'::jsonb, '[{"myth": "You should stop exercising once you begin feeling the baby move.", "fact": "For most uncomplicated pregnancies, moderate exercise remains beneficial for both \nmother and baby. Always follow your healthcare provider''s advice."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    15, 'Pomegranate', '🍎', 12, 140,
    'Your baby''s senses and movements continue to develop.

Week 17 is a week of rapid growth and increasing activity. Your baby is becoming more 
coordinated, practicing movements, and responding to sounds from the outside world. Your 
uterus continues expanding, and your pregnancy becomes more noticeable.', 'Your baby''s body is becoming stronger and more coordinated.

The skeleton continues changing from cartilage to bone, while muscles become stronger and 
movements more controlled. Fat begins developing beneath the skin, and the baby''s hearing 
becomes more sensitive to voices and surrounding sounds. The umbilical cord becomes thicker 
and stronger to support your growing baby.', 'Your baby bump continues growing.

Your uterus is expanding steadily, making your abdomen more prominent. Many mothers now 
feel regular fluttering or gentle kicks. Increased blood flow may cause warmer skin, mild 
swelling, or occasional dizziness.', 'Your body continues adapting to support your growing baby.

●​ Progesterone continues relaxing muscles and slowing digestion. 
●​ Estrogen supports uterine growth and increased circulation. 
●​ Relaxin continues softening joints and ligaments. 
●​ Blood volume continues increasing. 
●​ The placenta remains the primary source of pregnancy hormones.',
    NULL, NULL, NULL, NULL, 'Yes, in most uncomplicated pregnancies.',
    'Travel 
Generally safe. Walk and stretch regularly during long journeys. 
Driving 
Wear your seat belt correctly, keeping the lap belt low across your hips. 
Work 
Maintain good posture, avoid prolonged standing, and take regular movement breaks. 
Skincare 
Stretch marks may begin appearing. Moisturizing can help relieve itching, though it has not 
been proven to prevent stretch marks. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Avoid changing cat litter and maintain good hand hygiene after gardening. 
Flying 
Generally safe for uncomplicated pregnancies. Confirm airline policies before travel.', '🩺 
Appointments 
Attend your routine prenatal appointment. 
Scans 
Your anatomy (mid-pregnancy) scan is usually scheduled between 18 and 22 weeks, so your 
healthcare provider may confirm the appointment this week. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal growth assessment (if appropriate) 
●​ Review of screening results 
Vaccines 
Discuss any recommended vaccinations based on your health history and local guidelines.', 'PCOS 
Continue routine prenatal monitoring and healthy lifestyle habits. 
Thyroid Disorders 
Continue medication and regular thyroid function monitoring. 
Diabetes 
Monitor blood glucose carefully and follow your treatment plan. 
Hypertension 
Continue monitoring blood pressure and report persistent headaches or swelling. 
Twin Pregnancy 
Twin pregnancies usually require more frequent ultrasounds and specialist follow-up. 
Previous C-section 
Routine prenatal care continues unless additional monitoring is recommended. 
Previous Miscarriage 
Continue routine prenatal care and discuss any concerns with your healthcare provider. 
IVF Pregnancy 
Continue specialist follow-up according to your obstetrician''s recommendations.', '●​ Enjoy feeling the baby''s kicks together if possible. 
●​ Help with physically demanding tasks. 
●​ Encourage healthy eating and exercise. 
●​ Attend upcoming anatomy scan appointments. 
●​ Continue discussing birth and parenting plans.',
    '["\u200b Growing baby bump", "\u200b Mild back pain", "\u200b Round ligament pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Increased appetite", "\u200b Mild dizziness", "\u200b Regular fetal movements (for many mothers)"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink enough water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Stretch your legs regularly.", "\u200b Attend prenatal appointments.", "\u200b Monitor your baby''s movements if you have started feeling them."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Supportive maternity bra", "\u200b Comfortable walking shoes", "\u200b Stretch mark moisturizer (optional)", "\u200b Water bottle", "\u200b Healthy snacks"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing"]'::jsonb, '[{"q": "Is it normal if I feel the baby some days but not others?\u200b", "a": "Yes. At this stage, fetal movements can still be irregular, especially for first-time mothers."}, {"q": "Why are my legs cramping at night?\u200b", "a": "Leg cramps are common during pregnancy and may be related to changes in circulation, \nmuscle fatigue, or mineral balance. Gentle stretching and staying hydrated may help."}, {"q": "Are stretch marks normal?\u200b", "a": "Yes. Stretch marks are common during pregnancy and vary depending on genetics, skin type, \nand how quickly the abdomen grows."}]'::jsonb, '[{"myth": "Stretch mark creams can completely prevent stretch marks.", "fact": "Moisturizers may reduce itching and improve skin comfort, but there is no strong evidence \nthat any cream can completely prevent stretch marks."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    16, 'Bell Pepper', '🍎', 14, 190,
    'Your baby''s senses are becoming more active.

Week 18 is an exciting stage as your baby''s hearing improves and movements become 
stronger. Your baby is practicing swallowing, yawning, stretching, and kicking while continuing to 
grow rapidly. For many parents, this is also the week they prepare for or undergo the anatomy 
scan.', 'Your baby''s brain and senses continue developing.

The nervous system continues maturing, allowing better coordination of movements. The ears 
are fully positioned on the sides of the head, and your baby can hear your heartbeat, voice, and 
some outside sounds. A protective coating called vernix caseosa begins covering the skin.', 'Baby movements become easier to recognize.

Many mothers now feel regular kicks, flutters, rolls, or gentle punches. Your uterus continues 
growing upward, and your center of gravity begins shifting, which may affect posture and 
balance.', 'Hormones continue supporting your baby''s rapid growth.

●​ Progesterone continues relaxing smooth muscles. 
●​ Estrogen supports blood circulation and uterine growth. 
●​ Relaxin keeps ligaments flexible. 
●​ Blood volume continues increasing. 
●​ The placenta continues producing hormones essential for pregnancy.',
    NULL, NULL, NULL, NULL, 'Yes, in uncomplicated pregnancies.',
    'Travel 
Generally safe. Stay hydrated and walk regularly during long journeys. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen. 
Work 
Maintain good posture, avoid sitting for prolonged periods, and stretch regularly. 
Skincare 
Itchy skin is common as your abdomen stretches. Use fragrance-free moisturizers if needed. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid changing cat litter and maintain good hygiene after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies. Check airline travel policies before flying.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss any concerns about fetal movement or symptoms. 
Scans 
The 18–22 week anatomy (anomaly) scan is commonly performed during this period to 
evaluate your baby''s growth and anatomy. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Anatomy scan (if scheduled) 
●​ Review of previous screening results 
Vaccines 
Follow your healthcare provider''s recommendations based on your pregnancy stage and local 
guidelines.', 'PCOS 
Continue routine prenatal monitoring and maintain a balanced diet. 
Thyroid Disorders 
Continue medication and thyroid function monitoring as advised. 
Diabetes 
Monitor blood glucose carefully and attend all scheduled appointments. 
Hypertension 
Continue monitoring blood pressure and report severe headaches or swelling. 
Twin Pregnancy 
Twin pregnancies often include more frequent ultrasounds and specialist care. 
Previous C-section 
Routine prenatal care continues unless otherwise advised. 
Previous Miscarriage 
Continue regular prenatal appointments and discuss any concerns promptly. 
IVF Pregnancy 
Continue routine obstetric follow-up and specialist recommendations.', '●​ Attend the anatomy scan together if possible. 
●​ Talk or read to the baby together. 
●​ Help with household tasks. 
●​ Encourage regular walks and healthy meals. 
●​ Continue preparing for your baby''s arrival.',
    '["\u200b Regular baby movements", "\u200b Mild backache", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Round ligament pain", "\u200b Nasal congestion", "\u200b Itchy skin", "\u200b Mild dizziness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice good posture.", "\u200b Attend prenatal appointments.", "\u200b Pay attention to your baby''s movements."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Maternity leggings", "\u200b Supportive maternity bra", "\u200b Comfortable walking shoes", "\u200b Reusable water bottle", "\u200b Pregnancy-safe moisturizer"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Severe abdominal or pelvic pain", "\u200b Leakage of fluid", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A noticeable decrease in previously regular fetal movements (discuss promptly with your"]'::jsonb, '[{"q": "Can my baby hear me now?\u200b", "a": "Yes. Your baby''s hearing has developed enough to recognize sounds, including your voice and \nheartbeat."}, {"q": "Is it normal if the baby''s movements are irregular?\u200b", "a": "Yes. At this stage, movement patterns are still developing and may not be consistent every day."}, {"q": "What is the anatomy scan?\u200b", "a": "The anatomy (or anomaly) scan is a detailed ultrasound, usually performed between 18 and 22 \nweeks, to assess your baby''s growth, organs, placenta, and amniotic fluid."}]'::jsonb, '[{"myth": "Playing music to your belly will make your baby more intelligent.", "fact": "Babies can hear sounds during pregnancy, but there is no strong scientific evidence that \nplaying music increases intelligence. Reading, talking, and singing can still be meaningful ways \nto bond with your baby."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    17, 'Mango', '🍎', 15, 240,
    'Your baby is becoming stronger, smarter, and more active.

Week 19 is a period of rapid brain and sensory development. Your baby continues practicing 
swallowing, kicking, stretching, yawning, and sucking. Most parents begin noticing a stronger 
emotional connection as movements become more frequent and predictable.', 'Your baby''s brain and senses continue maturing.

Millions of nerve cells continue forming and connecting inside your baby''s brain. Areas 
responsible for taste, touch, hearing, smell, and vision become more specialized. Vernix 
caseosa thickens over the skin to protect it from prolonged exposure to amniotic fluid.', 'Your growing uterus changes your posture and balance.

As your uterus expands, your center of gravity shifts forward. You may notice changes in 
posture, occasional lower back discomfort, and increased pressure on your hips and pelvis. 
Baby movements often become stronger and easier to recognize.', 'Your body continues adapting for your growing baby.

●​ Progesterone continues relaxing muscles and slowing digestion. 
●​ Estrogen supports increased blood circulation. 
●​ Relaxin continues loosening pelvic ligaments. 
●​ Blood volume continues increasing. 
●​ Placental hormones continue supporting fetal growth and development.',
    NULL, NULL, NULL, NULL, 'Yes, in uncomplicated pregnancies.',
    'Travel 
Generally safe. Stay hydrated and take walking breaks every 1–2 hours during long trips. 
Driving 
Wear your seat belt properly with the lap belt positioned below your abdomen. 
Work 
Take frequent movement breaks, maintain proper posture, and avoid lifting heavy objects. 
Skincare 
Itching is common as the skin stretches. Pregnancy-safe moisturizers can improve comfort. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Avoid cleaning cat litter and wash hands thoroughly after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies. Check airline policies before booking travel.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss fetal movements or any concerns. 
Scans 
Most mothers undergo the 18–22 week anatomy (anomaly) scan during this period if it has not 
already been completed. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Anatomy scan review 
●​ Growth assessment 
Vaccines 
Follow your healthcare provider''s recommendations regarding pregnancy vaccinations.', 'PCOS 
Continue prenatal monitoring and maintain healthy nutrition and physical activity. 
Thyroid Disorders 
Continue thyroid medication and routine blood tests as advised. 
Diabetes 
Monitor blood sugar closely and follow dietary recommendations. 
Hypertension 
Continue monitoring blood pressure and report persistent headaches or vision changes 
immediately. 
Twin Pregnancy 
Twin pregnancies require additional ultrasounds and closer monitoring of fetal growth. 
Previous C-section 
Routine prenatal care continues unless additional evaluation is recommended. 
Previous Miscarriage 
Continue routine prenatal care and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue regular obstetric care and specialist follow-up as recommended.', '●​ Talk and sing to the baby together. 
●​ Attend the anatomy scan if possible. 
●​ Help reduce physical strain at home. 
●​ Encourage healthy meals and hydration. 
●​ Begin discussing baby gear and nursery planning.',
    '["\u200b Regular baby movements", "\u200b Mild backache", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Round ligament pain", "\u200b Nasal congestion", "\u200b Difficulty sleeping", "\u200b Mild pelvic discomfort"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Stretch regularly.", "\u200b Attend prenatal appointments.", "\u200b Pay attention to your baby''s movement patterns."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Supportive maternity belt (if recommended)", "\u200b Comfortable maternity clothing", "\u200b Supportive walking shoes", "\u200b Reusable water bottle", "\u200b Pregnancy-safe body moisturizer"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Severe abdominal or pelvic pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A significant decrease in your baby''s usual movements after they have become"]'::jsonb, '[{"q": "Is it normal if my baby is more active at night?\u200b", "a": "Yes. Many babies are more active during the evening or when you are resting because you are \nmore likely to notice their movements."}, {"q": "What is vernix caseosa?\u200b", "a": "Vernix caseosa is a white, creamy protective coating that covers your baby''s skin. It helps \nprotect the skin from amniotic fluid and plays a role in temperature regulation and skin health \nafter birth."}, {"q": "Should I be counting kicks now?\u200b", "a": "Not yet. While you should become familiar with your baby''s usual movement patterns, formal \ndaily kick counting is generally recommended later in pregnancy (often beginning around 28 \nweeks for uncomplicated pregnancies, or earlier if advised by your healthcare provider)."}]'::jsonb, '[{"myth": "If your baby moves a lot, they will be hyperactive after birth.", "fact": "There is no scientific evidence linking normal fetal activity during pregnancy with a child''s \nfuture personality or activity level."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    18, 'Banana', '🍎', 16, 300,
    'You''re halfway through your pregnancy.

Week 20 marks one of the biggest milestones in pregnancy. Your baby is growing rapidly, 
practicing movements, swallowing, and responding to sounds. Your uterus has reached 
approximately the level of your belly button, making your pregnancy clearly visible. Many 
mothers feel regular kicking, rolling, and stretching throughout the day.', 'Your baby''s senses and movements continue to mature.

The brain develops millions of nerve connections, helping coordinate movement and sensory 
responses. Your baby''s hearing becomes more refined and can recognize familiar voices. The 
digestive system practices swallowing amniotic fluid, while the lungs continue developing in 
preparation for breathing after birth.', 'Your baby bump is now unmistakable.

Your uterus is now approximately level with your belly button. Most mothers experience regular 
fetal movement, increased appetite, and continued weight gain. As your body adapts, posture 
changes may contribute to mild back pain or pelvic discomfort.', 'Your hormones continue supporting rapid fetal growth.

●​ Progesterone continues relaxing smooth muscles. 
●​ Estrogen supports increased blood flow and uterine growth. 
●​ Relaxin keeps pelvic joints flexible. 
●​ Blood volume has increased significantly compared to before pregnancy. 
●​ Placental hormones continue supporting your baby''s development.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe. Stay hydrated and walk every 1–2 hours during long trips. 
Driving 
Wear your seat belt properly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Maintain good posture, stretch regularly, and avoid prolonged sitting or standing. 
Skincare 
Stretching skin may become itchy. Use pregnancy-safe moisturizers and sunscreen daily. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid cleaning cat litter and wash your hands thoroughly after gardening or handling raw meat. 
Flying 
Generally safe for uncomplicated pregnancies. Confirm airline travel policies before flying.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss your baby''s movement patterns and any 
concerns. 
Scans 
The 20-week Anatomy (Anomaly) Scan is commonly performed during this week. It evaluates: 
●​ Baby''s brain 
●​ Heart 
●​ Spine 
●​ Kidneys 
●​ Limbs 
●​ Face 
●​ Placenta location 
●​ Amniotic fluid 
●​ Umbilical cord 
●​ Growth measurements 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Anatomy scan 
●​ Review of fetal growth 
●​ Cervical assessment (if indicated) 
Vaccines 
Review vaccination recommendations with your healthcare provider according to local 
guidelines.', 'PCOS 
Continue routine prenatal care and monitor blood sugar if recommended. 
Thyroid Disorders 
Continue medication and regular thyroid function monitoring. 
Diabetes 
Maintain target blood glucose levels and attend all scheduled appointments. 
Hypertension 
Continue monitoring blood pressure and report severe headaches, swelling, or vision changes 
immediately. 
Twin Pregnancy 
Twin pregnancies require more frequent growth monitoring and specialist follow-up. 
Previous C-section 
Routine prenatal care continues while discussing future birth planning with your healthcare 
provider. 
Previous Miscarriage 
Continue routine prenatal care and discuss any new symptoms promptly. 
IVF Pregnancy 
Continue regular obstetric care and follow specialist recommendations.', '●​ Attend the anatomy scan together if possible. 
●​ Talk, read, or sing to the baby. 
●​ Help prepare the nursery. 
●​ Support healthy meals and regular exercise. 
●​ Continue discussing your birth plan and parenting expectations.',
    '["\u200b Regular fetal movements", "\u200b Mild backache", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild ankle swelling", "\u200b Round ligament pain", "\u200b Difficulty sleeping", "\u200b Mild breathlessness", "\u200b Itchy stretching skin"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink enough water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice good posture.", "\u200b Monitor your baby''s daily movement patterns.", "\u200b Attend your anatomy scan or prenatal appointment."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Supportive maternity belt (if recommended)", "\u200b Comfortable maternity clothes", "\u200b Pregnancy-safe body moisturizer", "\u200b Comfortable walking shoes", "\u200b Baby milestone journal"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Severe abdominal or pelvic pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A significant decrease in previously regular fetal movements"]'::jsonb, '[{"q": "What happens during the 20-week anatomy scan?\u200b", "a": "A detailed ultrasound examines your baby''s organs, growth, placenta, amniotic fluid, and \noverall development. It also helps identify many structural abnormalities, although not all \nconditions can be detected before birth."}, {"q": "Should I feel my baby every day now?\u200b", "a": "Most mothers feel regular movement by Week 20, but movement patterns can still vary. Rather \nthan counting kicks, begin becoming familiar with your baby''s normal activity pattern."}, {"q": "Can my baby hear conversations?\u200b", "a": "Yes. Your baby can hear voices, your heartbeat, and many external sounds. Talking, reading, or \nsinging to your baby can be a meaningful way to bond."}]'::jsonb, '[{"myth": "If the anatomy scan is normal, no future pregnancy complications can occur.", "fact": "A normal anatomy scan is very reassuring, but it does not guarantee that all medical \nconditions or future pregnancy complications can be detected or prevented. Regular prenatal \ncare remains essential throughout pregnancy."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    19, 'Carrot', '🍎', 26, 360,
    'Your baby is becoming stronger every day.

Week 21 marks the beginning of the second half of the second trimester. Your baby''s muscles, 
bones, and digestive system continue developing rapidly while body fat slowly begins 
accumulating. Many mothers now recognize their baby''s daily activity patterns and experience 
stronger kicks throughout the day.', 'Your baby''s body is preparing for life outside the womb.

Your baby''s digestive system practices processing swallowed amniotic fluid, while the liver and 
pancreas continue maturing. Bone marrow begins contributing more actively to blood cell 
production. The skin remains thin but is increasingly protected by vernix caseosa.', 'Your baby bump continues growing steadily.

Your uterus now extends above your belly button. Many mothers experience stronger fetal 
movements, increased appetite, and gradual weight gain. As your body grows, your back and 
pelvic muscles work harder to support the additional weight.', 'Your body continues adapting to pregnancy.

●​ Progesterone continues relaxing smooth muscles, contributing to heartburn and 
constipation. 
●​ Estrogen supports increased blood flow and breast development. 
●​ Relaxin keeps pelvic joints flexible in preparation for birth. 
●​ Blood volume continues increasing to support both mother and baby.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe. Stay hydrated and walk every 1–2 hours during long journeys. 
Driving 
Wear your seat belt properly with the lap belt positioned below your abdomen. 
Work 
Take regular movement breaks and maintain proper posture while sitting or standing. 
Skincare 
Stretch marks and itching may increase. Moisturizers can improve skin comfort. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid cleaning cat litter and maintain proper hand hygiene. 
Flying 
Generally safe for uncomplicated pregnancies. Check airline travel restrictions before flying.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss your baby''s movement pattern. 
Scans 
If not already completed, the 18–22 week anatomy scan may still be performed during this 
week. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Review of anatomy scan results 
●​ Fundal height measurement (if appropriate) 
Vaccines 
Review recommended vaccinations with your healthcare provider based on local guidelines.', 'PCOS 
Continue routine prenatal care and maintain healthy blood sugar levels if recommended. 
Thyroid Disorders 
Continue medication and regular thyroid monitoring. 
Diabetes 
Continue blood glucose monitoring and dietary management. 
Hypertension 
Continue blood pressure monitoring and report severe headaches or vision changes 
immediately. 
Twin Pregnancy 
Twin pregnancies usually require additional ultrasounds and more frequent prenatal visits. 
Previous C-section 
Routine prenatal care continues while discussing future birth planning. 
Previous Miscarriage 
Continue regular prenatal care and report any concerning symptoms. 
IVF Pregnancy 
Continue specialist follow-up according to your healthcare provider''s recommendations.', '●​ Spend time talking or reading to the baby. 
●​ Help reduce physical strain at home. 
●​ Encourage healthy meals and exercise. 
●​ Attend prenatal appointments together. 
●​ Begin preparing for childbirth classes and hospital planning.',
    '["\u200b Strong baby movements", "\u200b Mild backache", "\u200b Heartburn", "\u200b Constipation", "\u200b Braxton Hicks contractions", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Round ligament pain", "\u200b Difficulty sleeping", "\u200b Stretch marks"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice good posture.", "\u200b Monitor your baby''s movement patterns.", "\u200b Attend scheduled prenatal appointments."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Supportive maternity belt (if recommended)", "\u200b Comfortable maternity clothes", "\u200b Compression socks (if advised by your healthcare provider)", "\u200b Water bottle", "\u200b Baby movement journal"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A significant decrease in your baby''s usual movements"]'::jsonb, '[{"q": "What are Braxton Hicks contractions?\u200b", "a": "Braxton Hicks contractions are irregular, usually painless tightening of the uterus that may \nbegin during the second trimester. They often improve with rest, hydration, or changing \npositions. Regular, painful contractions should be evaluated promptly."}, {"q": "Should I feel my baby every day?\u200b", "a": "Yes. By this stage, most mothers notice daily movements, though the timing and intensity may \nvary. Becoming familiar with your baby''s usual movement pattern is helpful."}, {"q": "Why do I feel hungrier now?\u200b", "a": "Your baby is growing rapidly, and your body requires additional nutrients and energy to support \npregnancy. Focus on nutrient-rich meals rather than simply increasing portion sizes."}]'::jsonb, '[{"myth": "Every tightening of the uterus means labor has started.", "fact": "Braxton Hicks contractions are common during the second and third trimesters. They are \nusually irregular, mild, and settle with rest or hydration, unlike true labor contractions."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    20, 'Papaya', '🍎', 27, 430,
    'Your baby''s lungs and brain are developing rapidly.

Week 22 is an exciting stage of pregnancy. Your baby''s movements are becoming stronger and 
more coordinated, and their sleep-wake cycle is becoming more predictable. You may even 
notice that your baby is active at certain times of the day. Your body continues adapting as your 
uterus expands and your baby grows steadily.', 'Your baby''s senses continue becoming more advanced.

Your baby''s lungs continue producing the structures needed for breathing after birth, although 
they are still immature. The brain develops rapidly with millions of new neural connections 
forming every day. Eyelids and eyebrows are fully formed, and your baby can respond to sound, 
light, and touch.', 'Your body continues preparing for your growing baby.

Your uterus continues growing upward, placing pressure on your diaphragm, bladder, and 
digestive system. Baby movements become stronger and easier to recognize. Some mothers 
begin noticing mild swelling in the feet, hands, or ankles, especially after long periods of 
standing.', 'Your hormones continue supporting pregnancy and fetal growth.

●​ Progesterone continues relaxing muscles, including those in the digestive tract. 
●​ Estrogen supports breast growth and increased circulation. 
●​ Relaxin keeps pelvic joints flexible. 
●​ Blood volume is now significantly higher than before pregnancy. 
●​ Placental hormones continue supporting your baby''s development.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe for uncomplicated pregnancies. Take breaks every 1–2 hours during long trips to 
walk and stretch. 
Driving 
Wear your seat belt properly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Take regular movement breaks, avoid prolonged standing if possible, and maintain good 
posture. 
Skincare 
Stretching skin may become itchy. Use pregnancy-safe moisturizers and sunscreen daily. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid cleaning cat litter and maintain good hygiene after gardening or handling raw meat. 
Flying 
Generally safe before the third trimester in uncomplicated pregnancies. Check your airline''s 
pregnancy travel policy before flying.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss any changes in your baby''s movement 
patterns or new symptoms. 
Scans 
If not already completed, your 18–22 week anatomy scan may occur this week. Your 
healthcare provider will review the results and discuss any follow-up if needed. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Review of anatomy scan 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
Vaccines 
Discuss upcoming vaccinations, including Tdap, which is commonly recommended later in 
pregnancy (timing varies by country).', 'PCOS 
Continue routine prenatal care and monitor blood sugar if advised. 
Thyroid Disorders 
Continue thyroid medication and regular thyroid function testing. 
Diabetes 
Maintain target blood glucose levels through nutrition, activity, and medication if prescribed. 
Hypertension 
Monitor blood pressure regularly and report severe headaches, vision changes, or sudden 
swelling. 
Twin Pregnancy 
Twin pregnancies often require more frequent growth scans and specialist monitoring. 
Previous C-section 
Continue routine prenatal care while discussing delivery planning with your healthcare provider. 
Previous Miscarriage 
Continue attending regular prenatal appointments and seek medical advice promptly for 
concerning symptoms. 
IVF Pregnancy 
Continue following your obstetrician''s and fertility specialist''s recommendations.', '●​ Talk, read, or sing to your baby daily. 
●​ Help with physically demanding household tasks. 
●​ Attend prenatal visits whenever possible. 
●​ Encourage healthy meals and regular hydration. 
●​ Begin discussing birth plans, childcare, and postpartum support.',
    '["\u200b Strong fetal movements", "\u200b Heartburn", "\u200b Mild backache", "\u200b Leg cramps", "\u200b Braxton Hicks contractions", "\u200b Constipation", "\u200b Mild swelling", "\u200b Round ligament pain", "\u200b Difficulty sleeping", "\u200b Mild breathlessness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink enough water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Practice good posture.", "\u200b Attend scheduled prenatal appointments."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Supportive maternity belt (if recommended)", "\u200b Comfortable maternity clothes", "\u200b Compression socks (if advised)", "\u200b Nursing bras", "\u200b Hospital bag planning checklist"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Severe abdominal or pelvic pain", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A noticeable decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal for my baby to have active and quiet periods?\u200b", "a": "Yes. By Week 22, babies have developing sleep and wake cycles. It''s normal to notice periods \nof activity followed by quieter times."}, {"q": "Why do I feel short of breath sometimes?\u200b", "a": "Your growing uterus can push upward against your diaphragm, making deep breaths feel more \ndifficult, especially during physical activity. However, severe or sudden shortness of breath \nshould be evaluated promptly."}, {"q": "Should I start preparing for childbirth now?\u200b", "a": "Yes. Many parents begin researching childbirth classes, breastfeeding education, pediatricians, \nand hospital or birth center options during the second trimester."}]'::jsonb, '[{"myth": "If your baby kicks a lot, they are uncomfortable inside the womb.", "fact": "Regular fetal movement is usually a reassuring sign of normal development. Babies \nnaturally move, stretch, and change positions throughout pregnancy."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    21, 'Grapefruit', '🍎', 28, 500,
    'Your baby''s movements are becoming stronger and more coordinated.

Week 23 is a major milestone in your baby''s growth. Rapid brain development, improving lung 
maturity, and increasing muscle strength allow your baby to move more purposefully. Your 
pregnancy is becoming more physically demanding as your growing uterus affects your posture, 
breathing, and sleep.', 'Your baby''s brain, lungs, and senses continue maturing.

The lungs continue developing tiny air sacs (alveoli), although they are not yet fully mature. The 
brain is growing rapidly, creating millions of new neural connections. Hearing is well developed, 
allowing your baby to recognize familiar voices and react to loud sounds.', 'Your body continues adapting to your baby''s rapid growth.

Your uterus now extends well above your belly button. Baby movements become stronger and 
more frequent, and you may even notice patterns of activity. Some mothers experience mild 
swelling, pelvic pressure, and occasional Braxton Hicks contractions.', 'Hormones continue preparing your body for the months ahead.

●​ Progesterone continues relaxing muscles and slowing digestion. 
●​ Estrogen supports uterine growth and breast development. 
●​ Relaxin maintains flexibility of pelvic joints and ligaments. 
●​ Blood volume continues increasing to meet your baby''s growing needs. 
●​ Breast tissue continues preparing for milk production.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe. Take breaks every 1–2 hours during long trips to walk and stretch. 
Driving 
Continue wearing your seat belt correctly with the lap belt below your abdomen. 
Work 
Take movement breaks every hour, maintain good posture, and avoid lifting heavy objects. 
Skincare 
Stretch marks may continue appearing. Moisturizers help relieve dryness and itching but may 
not prevent stretch marks. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Continue avoiding cat litter and practice good hygiene after handling pets or gardening. 
Flying 
Generally safe before 36 weeks for uncomplicated pregnancies. Check airline policies before 
booking.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss any new symptoms or changes in fetal movement. 
Scans 
If your anatomy scan has already been completed, your healthcare provider will review the 
findings and discuss any follow-up if needed. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review of anatomy scan results 
Vaccines 
Discuss upcoming Tdap vaccination, which is commonly recommended between 27 and 36 
weeks (timing varies by country and individual circumstances).', 'PCOS 
Continue healthy eating, physical activity, and routine prenatal care. 
Thyroid Disorders 
Continue medication and thyroid monitoring as recommended. 
Diabetes 
Maintain target blood glucose levels and attend all specialist appointments. 
Hypertension 
Monitor blood pressure regularly and seek immediate care for severe headache, vision 
changes, or sudden swelling. 
Twin Pregnancy 
Twin pregnancies generally require additional growth scans and more frequent prenatal visits. 
Previous C-section 
Continue routine prenatal care while discussing delivery options with your healthcare provider. 
Previous Miscarriage 
Continue attending all scheduled appointments and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue routine obstetric care and follow specialist recommendations.', '●​ Feel the baby''s kicks together. 
●​ Help prepare the nursery. 
●​ Attend prenatal appointments when possible. 
●​ Encourage healthy meals and daily walks. 
●​ Discuss postpartum support and household responsibilities after delivery.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Heartburn", "\u200b Constipation", "\u200b Mild back pain", "\u200b Leg cramps", "\u200b Difficulty sleeping", "\u200b Mild swelling", "\u200b Round ligament pain", "\u200b Shortness of breath during activity"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement patterns.", "\u200b Practice good posture.", "\u200b Attend all scheduled prenatal appointments."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Maternity support belt (if recommended)", "\u200b Nursing bras", "\u200b Comfortable maternity sleepwear", "\u200b Reusable water bottle", "\u200b Baby monitor research guide"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal or pelvic pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b A noticeable decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is my baby considered viable now?\u200b", "a": "At around 23 weeks, some babies born prematurely may survive with highly specialized \nneonatal intensive care. However, survival rates remain relatively low at this stage, and the risk \nof serious complications is high. Each additional week of pregnancy significantly improves \noutcomes."}, {"q": "Why is my baby more active at night?\u200b", "a": "Many babies are naturally more active in the evening or when you''re resting because you''re \nmore likely to notice their movements. Your daytime activity may also gently rock the baby to \nsleep."}, {"q": "Are Braxton Hicks contractions normal now?\u200b", "a": "Yes. Irregular, mild uterine tightenings are common. They usually improve with hydration, rest, \nor changing positions. Regular, painful contractions or contractions that become closer together \nshould be assessed promptly."}]'::jsonb, '[{"myth": "Frequent Braxton Hicks contractions mean labor is about to begin.", "fact": "Braxton Hicks contractions are a normal part of pregnancy and help prepare the uterus for \nlabor. They are usually irregular, mild, and do not cause progressive cervical changes like true \nlabor contractions."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    22, 'Ear of Corn', '🍎', 30, 600,
    'Your baby is becoming more prepared for life outside the womb.

Week 24 marks an important milestone in pregnancy. Your baby''s organs continue maturing, 
particularly the lungs and brain. While your baby still needs many more weeks to develop, 
survival outside the womb improves significantly with specialized neonatal intensive care 
compared with earlier weeks.', 'Your baby''s lungs and brain are developing rapidly.

The lungs begin producing surfactant, a substance that helps keep the tiny air sacs open after 
birth. The brain continues rapid growth with increasing neural connections, while the inner ear is 
now fully developed, helping your baby sense movement and balance.', 'Your growing uterus continues changing your body.

Your uterus is now several centimeters above your belly button. Your baby is growing rapidly, 
leading to stronger kicks and more noticeable movement patterns. You may experience 
increased back pain, swelling, pelvic pressure, and occasional Braxton Hicks contractions.', 'Hormones continue preparing your body for the third trimester.

●​ Progesterone continues relaxing muscles and slowing digestion. 
●​ Estrogen supports uterine growth and breast development. 
●​ Relaxin continues loosening pelvic joints and ligaments. 
●​ Blood volume has increased by approximately 40–50% compared to before pregnancy. 
●​ Breast tissue continues preparing for milk production.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe in uncomplicated pregnancies. Stay hydrated, wear comfortable clothing, and 
walk regularly during long journeys. 
Driving 
Continue wearing your seat belt correctly with the lap belt below your abdomen. 
Work 
Maintain proper posture, avoid prolonged standing, and take movement breaks every hour. 
Skincare 
Stretch marks and itching are common. Use pregnancy-safe moisturizers and sunscreen 
regularly. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Continue avoiding cat litter and wash hands thoroughly after gardening or handling raw meat. 
Flying 
Most airlines allow travel until approximately 36 weeks for uncomplicated singleton 
pregnancies, but policies vary. Check with your airline before traveling.', '🩺 
Appointments 
Attend your routine prenatal visit and discuss any changes in fetal movement or new symptoms. 
Scans 
Routine ultrasounds are not usually scheduled this week unless medically indicated or follow-up 
imaging is required. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Glucose Screening Test (Gestational Diabetes Screening) may be scheduled 
between 24–28 weeks, depending on local guidelines. 
Vaccines 
Discuss Tdap vaccination, typically recommended between 27–36 weeks (timing varies by 
country). Seasonal influenza vaccination may also be recommended if appropriate.', 'PCOS 
Continue monitoring blood sugar, maintain a healthy diet, and attend all prenatal appointments. 
Thyroid Disorders 
Continue thyroid medication and regular thyroid function testing. 
Diabetes 
This is an important period for gestational diabetes screening. Follow your healthcare provider''s 
recommendations regarding glucose testing. 
Hypertension 
Monitor blood pressure closely and report headaches, vision changes, upper abdominal pain, or 
sudden swelling immediately. 
Twin Pregnancy 
Twin pregnancies require closer monitoring of fetal growth, cervical length, and preterm labor 
symptoms. 
Previous C-section 
Continue routine prenatal care while discussing delivery options with your healthcare provider. 
Previous Miscarriage 
Continue routine prenatal monitoring and report any unusual symptoms promptly. 
IVF Pregnancy 
Continue specialist follow-up according to your obstetrician''s recommendations.', '●​ Help prepare for glucose testing and upcoming appointments. 
●​ Continue talking and reading to the baby. 
●​ Assist with household tasks as physical discomfort increases. 
●​ Encourage regular walks and healthy meals. 
●​ Begin finalizing your birth and postpartum support plans.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Swollen feet or ankles", "\u200b Difficulty sleeping", "\u200b Mild breathlessness", "\u200b Stretching abdominal skin"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Practice good posture.", "\u200b Prepare for your glucose screening test if scheduled."]'::jsonb, '["\u200b Pregnancy pillow", "\u200b Compression socks (if recommended)", "\u200b Supportive maternity belt", "\u200b Nursing bras", "\u200b Comfortable maternity sleepwear", "\u200b Baby carrier research guide"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands", "\u200b A noticeable decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "What is the glucose screening test?\u200b", "a": "The glucose screening test checks for gestational diabetes, a type of diabetes that develops \nduring pregnancy. It is commonly performed between 24 and 28 weeks and helps identify \nmothers who may need additional monitoring or treatment."}, {"q": "Is my baby viable now?\u200b", "a": "Yes. Babies born around 24 weeks may survive with advanced neonatal intensive care, \nalthough the risk of serious complications remains high. Every additional week in the womb \ngreatly improves survival and long-term health outcomes."}, {"q": "Why do my baby''s movements feel stronger?\u200b", "a": "Your baby has grown larger and stronger, with better muscle coordination and more developed \nbones. There is still enough room inside the uterus to kick, roll, and stretch actively."}]'::jsonb, '[{"myth": "Braxton Hicks contractions always mean labor is about to begin.", "fact": "Braxton Hicks contractions are common during the second and third trimesters. They are \nusually irregular, mild, and often improve with rest or hydration. Regular, painful contractions \nthat become stronger or closer together require medical evaluation."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    23, 'Cauliflower', '🍎', 33, 660,
    'Your baby is becoming stronger and more responsive.

Week 25 is an exciting stage where your baby''s brain, lungs, and nervous system continue 
developing rapidly. Many babies now respond consistently to voices, music, and touch. Your 
uterus continues expanding, and you may experience more Braxton Hicks contractions, pelvic 
pressure, and changes in posture as your pregnancy progresses.', 'Your baby''s brain and lungs continue developing rapidly.

The brain develops complex folds and grooves, increasing its surface area. The lungs continue 
producing surfactant, preparing for breathing after birth. Your baby''s grip becomes stronger, 
hearing becomes more refined, and movements become increasingly coordinated.', 'Your body continues preparing for the third trimester.

Your uterus continues growing upward, placing additional pressure on your bladder, stomach, 
and diaphragm. Baby movements become stronger, and your abdomen may visibly move during 
kicks. Many mothers experience increased fatigue compared to earlier weeks as the body''s 
energy demands rise.', 'Your hormones continue supporting your baby''s growth.

●​ Progesterone continues relaxing muscles and slowing digestion. 
●​ Estrogen supports breast development and increased blood flow. 
●​ Relaxin continues loosening ligaments in preparation for childbirth. 
●​ Blood volume remains significantly elevated. 
●​ Prolactin levels continue increasing to prepare the breasts for breastfeeding.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel is generally safe for uncomplicated pregnancies. Stay hydrated and take walking breaks 
every 1–2 hours. 
Driving 
Continue wearing your seat belt correctly, with the lap belt below your abdomen and the 
shoulder belt across your chest. 
Work 
Maintain good posture, avoid prolonged standing, and take regular breaks to stretch and walk. 
Skincare 
Dryness, itching, and stretch marks are common. Use pregnancy-safe moisturizers and 
sunscreen. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Avoid changing cat litter and continue practicing good hygiene after gardening or handling raw 
meat. 
Flying 
Most airlines allow travel until approximately 36 weeks for uncomplicated pregnancies, but 
requirements vary. Confirm policies before travel.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss your baby''s movement patterns, Braxton 
Hicks contractions, and any new symptoms. 
Scans 
Routine ultrasounds are generally not scheduled this week unless medically indicated or 
follow-up imaging is required. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Glucose screening or oral glucose tolerance test (if not already completed) 
●​ Hemoglobin testing (if indicated) 
Vaccines 
Discuss the timing of the Tdap vaccine, usually recommended between 27–36 weeks, and 
seasonal influenza vaccination if appropriate.', 'PCOS 
Continue monitoring blood sugar and maintain a balanced diet and regular activity. 
Thyroid Disorders 
Continue prescribed medication and scheduled thyroid function testing. 
Diabetes 
If diagnosed with gestational diabetes, follow your individualized nutrition, monitoring, and 
treatment plan. 
Hypertension 
Monitor blood pressure closely and report severe headaches, vision changes, upper abdominal 
pain, or sudden swelling immediately. 
Twin Pregnancy 
Twin pregnancies require additional monitoring for growth and signs of preterm labor. 
Previous C-section 
Discuss delivery planning with your healthcare provider as pregnancy progresses. 
Previous Miscarriage 
Continue routine prenatal care and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue specialist follow-up according to your obstetrician''s recommendations.', '●​ Continue talking and reading to the baby. 
●​ Help reduce physical strain with household tasks. 
●​ Attend prenatal appointments together. 
●​ Support healthy eating and daily physical activity. 
●​ Begin preparing the hospital bag and installing the baby''s car seat.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Pelvic pressure", "\u200b Difficulty sleeping", "\u200b Carpal tunnel symptoms"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat balanced, nutritious meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Practice pelvic floor exercises.", "\u200b Attend all scheduled prenatal appointments."]'::jsonb, '["\u200b Nursing bras", "\u200b Pregnancy pillow", "\u200b Maternity support belt", "\u200b Comfortable slip-on shoes", "\u200b Compression socks (if recommended)", "\u200b Baby car seat research", "\u200b Breastfeeding essentials checklist"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands", "\u200b A noticeable decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal for my belly to move visibly?\u200b", "a": "Yes. As your baby grows stronger, kicks, rolls, and stretches may be visible through your \nabdomen."}, {"q": "Why are my hands tingling or becoming numb?\u200b", "a": "Fluid retention during pregnancy can compress nerves in the wrist, leading to \npregnancy-related carpal tunnel syndrome. Wearing a wrist splint at night and avoiding \nrepetitive wrist movements may help. Persistent or severe symptoms should be discussed with \nyour healthcare provider."}, {"q": "Should I start preparing for breastfeeding?\u200b", "a": "Yes. Week 25 is a good time to begin learning about breastfeeding, attending classes if \navailable, and discussing feeding plans with your healthcare provider."}]'::jsonb, '[{"myth": "Frequent baby hiccups mean the umbilical cord is wrapped around the baby''s neck.", "fact": "Fetal hiccups are common during the second and third trimesters and are usually a \nnormal part of your baby''s neurological and breathing development. They are not considered a \nreliable sign of umbilical cord problems."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    24, 'Zucchini', '🍎', 34, 760,
    'Your baby is becoming more aware of the outside world.

Week 26 marks the final weeks of the second trimester. Your baby''s nervous system, lungs, and 
immune system continue developing rapidly. Their movements become stronger and more 
predictable, while your body prepares for the transition into the third trimester.', 'Your baby''s brain and lungs continue maturing.

Your baby''s brain is forming billions of neural connections, allowing better coordination of 
movement and sensory responses. The lungs continue producing surfactant, helping prepare 
for breathing after birth. Around this time, your baby''s eyelids begin opening, allowing them to 
detect changes in light.', 'Your body is preparing for the third trimester.

Your uterus continues expanding upward, placing more pressure on your lungs, stomach, and 
bladder. Baby movements become powerful enough to be seen from outside your abdomen. 
Some mothers also begin noticing small amounts of colostrum, the first form of breast milk.', 'Hormones continue preparing your body for birth and breastfeeding.

●​ Progesterone continues relaxing muscles throughout the body. 
●​ Estrogen supports continued uterine growth and breast development. 
●​ Relaxin softens pelvic ligaments in preparation for childbirth. 
●​ Prolactin continues increasing, preparing the breasts for milk production. 
●​ Oxytocin receptors slowly increase in the uterus as pregnancy progresses.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Generally safe if your pregnancy is uncomplicated. Stay hydrated, stretch frequently, and wear 
comfortable clothing during long journeys. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Avoid prolonged standing or sitting. Stretch regularly and maintain proper posture throughout 
the day. 
Skincare 
Continue using pregnancy-safe moisturizers and sunscreen. Itching and stretch marks are 
common. 
Hair Dye 
Occasional use is generally considered low risk during pregnancy. 
Pets 
Continue avoiding cat litter and practice proper hygiene after handling pets or gardening. 
Flying 
Most airlines permit travel until approximately 36 weeks for uncomplicated pregnancies. Always 
verify airline requirements before travel.', '🩺 
Appointments 
Attend your routine prenatal appointment and discuss fetal movement, contractions, swelling, or 
any new symptoms. 
Scans 
Routine ultrasounds are generally not scheduled unless medically indicated or follow-up 
imaging is required. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review glucose screening results 
●​ Additional blood tests if indicated (such as anemia screening) 
Vaccines 
Your healthcare provider may recommend scheduling the Tdap vaccine during the coming 
weeks (typically 27–36 weeks, depending on national guidelines). Seasonal influenza 
vaccination may also be appropriate.', 'PCOS 
Continue routine prenatal care and monitor blood sugar if advised. 
Thyroid Disorders 
Continue prescribed medication and routine thyroid monitoring. 
Diabetes 
Follow your gestational diabetes management plan, including nutrition, glucose monitoring, 
physical activity, and medication if prescribed. 
Hypertension 
Continue monitoring blood pressure. Seek immediate medical attention for severe headaches, 
vision changes, sudden swelling, or upper abdominal pain. 
Twin Pregnancy 
Twin pregnancies require closer monitoring for fetal growth, cervical changes, and signs of 
preterm labor. 
Previous C-section 
Continue discussing delivery planning with your obstetrician. 
Previous Miscarriage 
Continue routine prenatal monitoring and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue specialist follow-up according to your obstetrician''s recommendations.', '●​ Continue talking and reading to the baby daily. 
●​ Help prepare the hospital bag. 
●​ Assist with household chores as physical discomfort increases. 
●​ Encourage healthy eating, hydration, and regular walks. 
●​ Discuss your postpartum support plan and newborn responsibilities.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Mild swelling", "\u200b Pelvic pressure", "\u200b Leg cramps", "\u200b Difficulty sleeping", "\u200b Occasional colostrum leakage"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend all prenatal appointments."]'::jsonb, '["\u200b Nursing bras", "\u200b Breast pads (for colostrum leakage)", "\u200b Pregnancy pillow", "\u200b Maternity support belt", "\u200b Comfortable maternity pajamas", "\u200b Hospital bag essentials checklist", "\u200b Infant car seat"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands", "\u200b A noticeable decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal for my breasts to leak?\u200b", "a": "Yes. Some mothers begin leaking small amounts of colostrum, the nutrient-rich first milk, \nduring the second or third trimester. This is completely normal and not everyone experiences it."}, {"q": "Can my baby see now?\u200b", "a": "Your baby''s eyes are beginning to open and can detect bright light, although vision is still \ndeveloping and remains limited."}, {"q": "What happens if my baby is born now?\u200b", "a": "At 26 weeks, survival rates with modern neonatal intensive care are much higher than earlier in \npregnancy, but babies born this early still face significant health risks and usually require \nprolonged specialized medical care."}]'::jsonb, '[{"myth": "If your baby hiccups often, it means something is wrong.", "fact": "Fetal hiccups are common during the second and third trimesters and are generally \nconsidered a normal part of nervous system and breathing development."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    25, 'Head of Lettuce', '🍎', 36, 875.0,
    'You''re about to enter the third trimester.

Week 27 marks an important milestone as you complete the second trimester. Your baby''s 
organs continue maturing rapidly while gaining weight and body fat. Many mothers notice 
stronger kicks, more frequent Braxton Hicks contractions, and increasing physical discomfort as 
pregnancy progresses.', 'Your baby is growing stronger every day.

Your baby''s brain is developing rapidly, creating millions of new neural connections. The lungs 
continue producing surfactant, helping prepare for breathing after birth. Eyes can open and 
close, and your baby can respond to light, voices, and familiar sounds. Fat continues building 
beneath the skin, helping regulate body temperature after birth.', 'Your body prepares for the third trimester.

Your uterus continues growing, placing additional pressure on your lungs, bladder, stomach, and 
lower back. Baby movements become stronger and easier to recognize. Braxton Hicks 
contractions may become more frequent, especially after activity or dehydration.', 'Hormones continue preparing your body for birth.

●​ Progesterone continues relaxing muscles and ligaments. 
●​ Estrogen supports uterine growth and breast development. 
●​ Relaxin continues softening pelvic joints. 
●​ Prolactin continues preparing the breasts for breastfeeding. 
●​ Oxytocin receptors gradually increase as labor approaches over the coming weeks.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel is generally safe for uncomplicated pregnancies. Carry your prenatal records, stay 
hydrated, and walk regularly during long journeys. 
Driving 
Wear your seat belt properly with the lap belt positioned below your abdomen and the shoulder 
belt across your chest. 
Work 
Continue taking frequent movement breaks and avoid lifting heavy objects. If your work involves 
prolonged standing, discuss modifications with your employer if needed. 
Skincare 
Stretch marks, dry skin, and itching may increase. Continue using pregnancy-safe moisturizers 
and sunscreen. 
Hair Dye 
Occasional use is generally considered low risk. 
Pets 
Continue avoiding cat litter and practice good hygiene after handling pets or gardening. 
Flying 
Most airlines allow travel until approximately 36 weeks for uncomplicated pregnancies, although 
some require medical documentation after 28 weeks. Check your airline''s policy before 
traveling.', '🩺 
Appointments 
Attend your routine prenatal appointment. From the third trimester onward, prenatal visits often 
become more frequent depending on your healthcare provider and pregnancy risk. 
Scans 
Routine ultrasounds are generally performed only if medically indicated after the anatomy scan. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review glucose screening results 
●​ Complete blood count (if indicated) 
Vaccines 
The Tdap vaccine is commonly recommended between 27–36 weeks to help protect your 
newborn from pertussis (whooping cough). Influenza vaccination is also recommended during 
flu season if appropriate.', 'PCOS 
Continue healthy nutrition, blood sugar monitoring if recommended, and regular prenatal care. 
Thyroid Disorders 
Continue prescribed medication and thyroid function monitoring. 
Diabetes 
Maintain blood glucose targets and attend all diabetes follow-up appointments. 
Hypertension 
Continue monitoring blood pressure carefully and seek immediate care for severe headache, 
vision changes, upper abdominal pain, or sudden swelling. 
Twin Pregnancy 
Twin pregnancies require more frequent growth scans and monitoring for preterm labor. 
Previous C-section 
Discuss birth planning, including vaginal birth after cesarean (VBAC) eligibility or repeat 
cesarean planning if appropriate. 
Previous Miscarriage 
Continue routine prenatal care and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue specialist follow-up and routine obstetric care.', '●​ Attend prenatal appointments together. 
●​ Help finalize the hospital bag. 
●​ Install the baby''s car seat. 
●​ Continue talking and reading to the baby. 
●​ Help reduce physical strain by assisting with household tasks. 
●​ Discuss emergency contact and transportation plans for labor.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Leg cramps", "\u200b Mild swelling", "\u200b Pelvic pressure", "\u200b Difficulty sleeping", "\u200b Occasional colostrum leakage"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend scheduled prenatal appointments."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Infant car seat", "\u200b Baby monitor", "\u200b Maternity support belt", "\u200b Nursing pillow", "\u200b Newborn diapers"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Severe abdominal pain", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is Week 27 the beginning of the third trimester?\u200b", "a": "Not quite. Week 27 is generally considered the final week of the second trimester, with the \nthird trimester beginning around Week 28 according to most medical guidelines."}, {"q": "Why are my Braxton Hicks contractions happening more often?\u200b", "a": "As your uterus prepares for labor, irregular tightening becomes more common. They often \nimprove with hydration, rest, or changing positions. Regular, painful contractions should always \nbe evaluated promptly."}, {"q": "Should I start packing my hospital bag?\u200b", "a": "Yes. This is an excellent time to begin preparing your hospital bag, installing the baby''s car \nseat, and completing other important preparations before entering the third trimester."}]'::jsonb, '[{"myth": "Every decrease in baby movement means something is seriously wrong.", "fact": "Babies naturally have sleep cycles lasting 20\u201340 minutes (sometimes longer). However, if \nyou notice a persistent or significant decrease in your baby''s usual movement pattern, \ncontact your healthcare provider immediately for assessment."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    26, 'Eggplant', '🍎', 37, 1000.0,
    'The final stage of pregnancy begins.

Week 28 marks the beginning of the third trimester. During the coming weeks, your baby will 
gain most of their body fat and weight while the brain, lungs, and immune system continue 
maturing. Your body also prepares for labor, breastfeeding, and birth through hormonal and 
physical changes.', 'Your baby''s brain is developing faster than ever.

Your baby''s brain develops complex folds and grooves, increasing its ability to process 
information. The lungs continue producing surfactant, and breathing movements become more 
frequent. The eyes can open, blink, and detect light more effectively. Your baby also begins 
regulating body temperature with increasing fat stores.', 'Your body prepares for the final months of pregnancy.

As your uterus grows higher into your abdomen, pressure on your lungs, stomach, and bladder 
increases. Many mothers experience stronger fetal movements, increasing pelvic pressure, mild 
swelling, and occasional Braxton Hicks contractions. Fatigue may begin returning as your 
baby''s growth accelerates.', 'Your hormones begin preparing your body for labor.

●​ Progesterone continues supporting pregnancy and relaxing muscles. 
●​ Estrogen rises steadily, increasing blood flow and preparing the uterus for labor. 
●​ Relaxin continues loosening pelvic joints. 
●​ Prolactin prepares the breasts for breastfeeding. 
●​ Oxytocin receptors gradually increase in preparation for labor during the coming weeks.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel is generally safe for uncomplicated pregnancies but may become less comfortable. Carry 
your prenatal records and take regular walking breaks during long trips. 
Driving 
Wear your seat belt correctly, keeping the lap belt below your abdomen and the shoulder belt 
across your chest. 
Work 
Take frequent movement breaks, maintain good posture, and avoid prolonged standing or heavy 
lifting. 
Skincare 
Stretch marks, itching, and dry skin may become more noticeable. Continue using 
pregnancy-safe moisturizers and sunscreen. 
Hair Dye 
Occasional use remains generally considered low risk during pregnancy. 
Pets 
Avoid changing cat litter and continue practicing good hygiene after handling pets or gardening. 
Flying 
Many airlines begin requesting a medical certificate after 28 weeks of pregnancy. Policies vary, 
so confirm with your airline before booking.', '🩺 
Appointments 
Routine prenatal visits often become every two weeks from approximately 28–36 weeks, 
depending on your healthcare provider and pregnancy risk. 
Scans 
Routine ultrasounds are usually performed only if medically indicated or for high-risk 
pregnancies. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review glucose screening results 
●​ Blood tests if needed 
●​ Rh(D) immune globulin administration for Rh-negative mothers (typically around 28 
weeks if indicated) 
Vaccines 
●​ Tdap vaccine is commonly recommended between 27–36 weeks. 
●​ Influenza vaccination is recommended during flu season. 
●​ Other vaccines may be recommended based on local guidelines and medical history.', 'PCOS 
Continue routine prenatal care, monitor blood sugar if advised, and follow your nutrition and 
exercise plan. 
Thyroid Disorders 
Continue prescribed medication and routine thyroid monitoring. 
Diabetes 
Maintain target blood glucose levels and attend all diabetes-related appointments. Pay close 
attention to fetal movement patterns. 
Hypertension 
Monitor blood pressure carefully and seek immediate medical attention for severe headaches, 
blurred vision, upper abdominal pain, or sudden swelling. 
Twin Pregnancy 
Twin pregnancies require closer monitoring, more frequent ultrasounds, and assessment for 
preterm labor. 
Previous C-section 
Continue discussing delivery planning, including repeat cesarean or VBAC (if appropriate), with 
your healthcare provider. 
Previous Miscarriage 
Continue routine prenatal care and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue specialist follow-up alongside routine obstetric care.', '●​ Attend prenatal visits together whenever possible. 
●​ Learn the signs of preterm labor and when to seek medical care. 
●​ Help prepare the nursery and hospital bag. 
●​ Continue talking and reading to the baby. 
●​ Offer emotional support as physical discomfort and anxiety may increase.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Back pain", "\u200b Heartburn", "\u200b Constipation", "\u200b Mild swelling", "\u200b Pelvic pressure", "\u200b Difficulty sleeping", "\u200b Leg cramps", "\u200b Mild breathlessness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend scheduled prenatal appointments.", "\u200b Begin preparing your hospital bag if you haven''t already."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Nursing pillow", "\u200b Infant car seat", "\u200b Baby clothes (newborn and 0\u20133 months)", "\u200b Baby thermometer", "\u200b Diapers and wipes", "\u200b Postpartum recovery supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s movement pattern"]'::jsonb, '[{"q": "Should I start counting my baby''s kicks now?\u200b", "a": "Yes. Around 28 weeks, many healthcare providers recommend becoming familiar with your \nbaby''s normal movement pattern and may advise formal daily kick counting, especially in \nhigher-risk pregnancies. Follow your provider''s specific instructions."}, {"q": "Why are my prenatal appointments becoming more frequent?\u200b", "a": "As you enter the third trimester, more frequent visits allow your healthcare provider to closely \nmonitor your baby''s growth, your blood pressure, fetal movements, and any signs of pregnancy \ncomplications."}, {"q": "Is it normal to leak colostrum now?\u200b", "a": "Yes. Some mothers notice small amounts of yellowish colostrum leaking from the breasts \nduring the third trimester. Others may not notice leakage until after delivery\u2014both are normal."}]'::jsonb, '[{"myth": "If your baby moves less because there is less room, it''s always normal.", "fact": "Although movement may feel different as your baby grows, the frequency of movement \nshould not decrease. A noticeable reduction in your baby''s usual movement pattern should \nalways be assessed promptly by your healthcare provider."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    27, 'Butternut Squash', '🍎', 38, 1150.0,
    'Your baby is growing stronger and gaining weight rapidly.

Week 29 marks the beginning of a period of rapid weight gain. Your baby''s brain, lungs, immune 
system, and muscles continue maturing while your body prepares for labor. Regular fetal 
movement becomes an important indicator of your baby''s well-being.', 'Your baby''s brain is developing at an incredible pace.

The brain continues developing complex folds (gyri and sulci), allowing for more advanced 
neurological function. The lungs continue producing surfactant, and muscles become stronger 
every day. Fat continues building beneath the skin, making your baby appear less wrinkled.', 'Your growing baby places more demands on your body.

As your baby gains weight rapidly, your uterus continues expanding upward. Increased pressure 
on your bladder, diaphragm, and pelvis may cause more frequent urination, mild 
breathlessness, and pelvic discomfort. Many mothers also notice stronger fetal movements and 
visible kicks.', 'Your hormones continue preparing your body for childbirth.

●​ Progesterone continues supporting pregnancy while relaxing smooth muscles. 
●​ Estrogen levels continue rising to support fetal growth. 
●​ Relaxin maintains flexibility of pelvic ligaments. 
●​ Prolactin continues preparing your breasts for breastfeeding. 
●​ Oxytocin receptors continue increasing in preparation for labor.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel may still be possible for uncomplicated pregnancies but becomes less comfortable. Carry 
your medical records and take walking breaks during long trips. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen. 
Work 
Take frequent movement breaks, avoid prolonged standing, and maintain proper posture. 
Skincare 
Stretch marks and itching may continue increasing. Use pregnancy-safe moisturizers and 
sunscreen. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Continue avoiding cat litter and maintain proper hand hygiene. 
Flying 
Many airlines require a medical certificate after 28 weeks. Always confirm travel policies before 
booking.', '🩺 
Appointments 
Continue attending your biweekly prenatal appointments, or more frequently if recommended. 
Scans 
Additional ultrasounds are usually performed only if medically indicated or if your pregnancy is 
considered high-risk. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review glucose screening results 
●​ Review fetal movement pattern 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (during flu season) 
●​ Other vaccines as recommended by your healthcare provider', 'PCOS 
Continue healthy eating, regular activity, and blood sugar monitoring if recommended. 
Thyroid Disorders 
Continue medication and thyroid function monitoring. 
Diabetes 
Continue blood glucose monitoring and follow your individualized treatment plan. 
Hypertension 
Monitor blood pressure closely and seek immediate care for severe headache, vision changes, 
upper abdominal pain, or sudden swelling. 
Twin Pregnancy 
More frequent growth scans and monitoring for preterm labor are usually recommended. 
Previous C-section 
Continue discussing your delivery plan with your healthcare provider. 
Previous Miscarriage 
Continue attending routine prenatal appointments and promptly report any concerning 
symptoms. 
IVF Pregnancy 
Continue specialist monitoring alongside routine obstetric care.', '●​ Learn the signs of labor together. 
●​ Help finish the nursery. 
●​ Support healthy meals and daily walks. 
●​ Attend prenatal appointments whenever possible. 
●​ Practice breathing techniques together. 
●​ Prepare emergency transportation plans.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Heartburn", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Pelvic pressure", "\u200b Difficulty sleeping", "\u200b Leg cramps", "\u200b Mild breathlessness"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Practice relaxation techniques."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pump research", "\u200b Baby monitor", "\u200b Infant clothing", "\u200b Swaddles", "\u200b Newborn diapers", "\u200b Postpartum recovery supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Sudden swelling of the face or hands", "\u200b A significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal for my baby''s movements to feel stronger now?\u200b", "a": "Yes. Your baby has grown larger and stronger, making kicks, rolls, stretches, and hiccups much \neasier to feel."}, {"q": "Should I count kicks every day?\u200b", "a": "Many healthcare providers recommend becoming familiar with your baby''s normal movement \npattern from around 28 weeks onward. Some recommend formal daily kick counting, especially \nfor high-risk pregnancies. Follow your provider''s advice."}, {"q": "Why am I urinating so often again?\u200b", "a": "Your growing uterus places increasing pressure on your bladder, making frequent urination \ncommon during the third trimester."}]'::jsonb, '[{"myth": "Sleeping on your back will always harm your baby.", "fact": "Sleeping on your side is generally recommended in late pregnancy because it may \nimprove comfort and circulation. If you wake up on your back, simply roll onto your side. Don''t \npanic\u2014brief periods on your back are common."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    28, 'Large Cabbage', '🍎', 39, 1300.0,
    'Your baby is becoming stronger and preparing for birth.

Week 30 is an important stage where your baby''s organs are mostly developed and are now 
focusing on maturation. The brain, lungs, immune system, and digestive system continue 
preparing for life outside the womb. Your body is also preparing for labor, with noticeable 
physical and hormonal changes becoming more common.', 'Your baby''s brain and lungs continue their final stages of development.

Your baby''s brain surface becomes increasingly folded, allowing more room for brain cells. The 
lungs continue producing surfactant, and breathing practice becomes more frequent. Your 
baby''s bones continue hardening, although the skull remains flexible to allow passage through 
the birth canal.', 'Your body continues adapting to your baby''s rapid growth.

As your baby grows larger, your uterus places more pressure on your diaphragm, bladder, and 
pelvis. You may experience increasing fatigue, back pain, pelvic pressure, and occasional 
swelling. Baby movements remain regular but may feel more like stretching and rolling than 
quick kicks due to reduced space.', 'Your body is actively preparing for labor and breastfeeding.

●​ Progesterone continues maintaining pregnancy. 
●​ Estrogen continues increasing to prepare the uterus for labor. 
●​ Relaxin keeps pelvic joints flexible. 
●​ Prolactin prepares breast tissue for milk production. 
●​ Oxytocin receptors continue increasing, preparing the uterus for contractions closer to 
labor.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel is still possible for uncomplicated pregnancies but may become less comfortable. Carry 
prenatal records and take frequent walking breaks. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Reduce prolonged standing or sitting. Take movement breaks every hour and avoid lifting heavy 
objects. 
Skincare 
Continue using pregnancy-safe moisturizers and sunscreen. Stretch marks and itching are 
common. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Avoid cleaning cat litter and continue good hygiene after gardening or handling pets. 
Flying 
Many airlines require a medical certificate after 28–32 weeks. Always confirm your airline''s 
policy before traveling.', '🩺 
Appointments 
Continue prenatal visits every two weeks unless your healthcare provider recommends more 
frequent monitoring. 
Scans 
Growth ultrasounds may be recommended for high-risk pregnancies or if there are concerns 
about your baby''s growth or amniotic fluid. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Blood sugar monitoring (if gestational diabetes) 
●​ Blood tests if indicated 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (during flu season) 
●​ RSV vaccine (where recommended and available, according to local guidelines and 
eligibility)', 'PCOS 
Continue healthy eating, regular physical activity, and blood sugar monitoring if recommended. 
Thyroid Disorders 
Continue medication and scheduled thyroid function tests. 
Diabetes 
Continue blood glucose monitoring, nutrition management, and medication if prescribed. 
Monitor fetal movements daily. 
Hypertension 
Monitor blood pressure carefully and seek urgent medical care for severe headache, blurred 
vision, sudden swelling, or upper abdominal pain. 
Twin Pregnancy 
Twin pregnancies require closer monitoring, more frequent ultrasounds, and assessment for 
preterm labor. 
Previous C-section 
Continue discussing delivery planning, including VBAC eligibility or repeat cesarean timing. 
Previous Miscarriage 
Continue attending all prenatal appointments and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue routine obstetric care and specialist follow-up as recommended.', '●​ Practice labor breathing and relaxation techniques together. 
●​ Ensure the hospital bag is packed. 
●​ Confirm transportation and emergency contact plans. 
●​ Help with physically demanding household tasks. 
●​ Continue talking, reading, and singing to the baby. 
●​ Offer emotional reassurance as labor approaches.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Heartburn", "\u200b Mild swelling", "\u200b Difficulty sleeping", "\u200b Leg cramps", "\u200b Hemorrhoids"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Practice relaxation and breathing exercises."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pump (if planning to use one)", "\u200b Nursing pillow", "\u200b Baby clothes", "\u200b Newborn diapers", "\u200b Baby carrier", "\u200b Postpartum recovery kit", "\u200b Infant first-aid kit"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal if my baby moves differently now?\u200b", "a": "Yes. As your baby grows, movements may feel more like rolling, stretching, or pushing rather \nthan quick kicks because there is less room inside the uterus. However, your baby''s usual \nmovement pattern should remain consistent."}, {"q": "Why do I feel more tired again?\u200b", "a": "It''s common for fatigue to return during the third trimester due to your baby''s rapid growth, \nincreased physical demands, hormonal changes, and sleep disruption."}, {"q": "Can I start collecting colostrum now?\u200b", "a": "Some healthcare providers may discuss antenatal colostrum expression later in pregnancy for \ncertain individuals. Do not begin expressing colostrum unless your healthcare provider advises \nit, as recommendations vary based on your pregnancy and medical history."}]'::jsonb, '[{"myth": "The baby stops moving because there isn''t enough room.", "fact": "Although the type of movement changes as your baby grows, healthy babies should \ncontinue moving regularly throughout pregnancy. A significant decrease in your baby''s \nusual movement pattern should always be evaluated promptly."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    29, 'Coconut', '🍎', 40, 1500.0,
    'Your baby is preparing for life outside the womb.

Week 31 is an important period of growth and maturation. Your baby''s organs are nearly fully 
formed and are now refining their function. Weight gain becomes rapid, muscles become 
stronger, and the immune system continues developing with antibodies passed from you 
through the placenta.', 'Your baby''s body is becoming stronger every day.

The brain continues developing complex neural pathways that will support learning, movement, 
and memory. The lungs continue maturing and producing surfactant, while the digestive system 
practices swallowing and processing amniotic fluid. Fat accumulates beneath the skin, helping 
regulate body temperature after birth.', 'Your body continues preparing for labor.

Your uterus is now much larger, placing pressure on your bladder, diaphragm, ribs, and pelvis. 
Baby movements remain strong but may feel more like stretches, rolls, or pushes due to 
reduced space. Fatigue often increases as your body works harder to support your growing 
baby.', 'Your hormones continue preparing your body for childbirth.

●​ Progesterone continues maintaining pregnancy and relaxing muscles. 
●​ Estrogen continues increasing to support uterine growth and prepare for labor. 
●​ Relaxin keeps pelvic ligaments flexible. 
●​ Prolactin continues preparing the breasts for breastfeeding. 
●​ Placental hormones continue supporting your baby''s rapid growth.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel is still possible for many uncomplicated pregnancies but should be discussed with your 
healthcare provider, especially if traveling long distances. 
Driving 
Continue wearing your seat belt correctly with the lap belt below your abdomen. 
Work 
Take regular breaks, avoid prolonged standing, and use ergonomic seating when possible. 
Skincare 
Continue using pregnancy-safe moisturizers for dry or itchy skin and sunscreen when outdoors. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Avoid changing cat litter and continue practicing good hygiene after handling pets. 
Flying 
Many airlines require a medical certificate after 28–32 weeks. Always check airline policies 
before traveling.', '🩺 
Appointments 
Continue attending prenatal appointments every two weeks, or more frequently if advised. 
Scans 
Growth ultrasounds may be recommended if your healthcare provider has concerns about your 
baby''s growth, amniotic fluid, or placenta. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Blood sugar monitoring (if needed) 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (during flu season) 
●​ RSV vaccine (where recommended and appropriate)', 'PCOS 
Continue routine prenatal care, healthy eating, and glucose monitoring if recommended. 
Thyroid Disorders 
Continue medication and scheduled thyroid function tests. 
Diabetes 
Maintain blood glucose targets and attend all diabetes-related appointments. 
Hypertension 
Continue monitoring blood pressure and seek urgent medical care for severe headache, blurred 
vision, upper abdominal pain, or sudden swelling. 
Twin Pregnancy 
Expect more frequent prenatal visits and ultrasounds to monitor fetal growth and signs of 
preterm labor. 
Previous C-section 
Continue discussing delivery planning and hospital arrangements with your healthcare provider. 
Previous Miscarriage 
Continue routine prenatal monitoring and report any unusual symptoms immediately. 
IVF Pregnancy 
Continue routine obstetric care with specialist follow-up as recommended.', '●​ Practice labor breathing techniques together. 
●​ Confirm your hospital route and transportation plans. 
●​ Help finish preparing the nursery. 
●​ Continue talking, singing, and reading to the baby. 
●​ Support healthy meals, hydration, and rest. 
●​ Learn about newborn care and diaper changing.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Difficulty sleeping", "\u200b Heartburn", "\u200b Leg cramps", "\u200b Shortness of breath during activity"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink enough water.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s daily movement pattern.", "\u200b Practice pelvic floor exercises.", "\u200b Attend scheduled prenatal appointments.", "\u200b Practice labor breathing techniques."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Breast pump (if planning to use one)", "\u200b Baby monitor", "\u200b Infant car seat", "\u200b Newborn clothing", "\u200b Baby sleeping essentials", "\u200b Postpartum recovery supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Has my baby turned head-down yet?\u200b", "a": "Many babies begin moving into the head-down position around this time, but some may not do \nso until later in pregnancy. Your healthcare provider will monitor your baby''s position during \nupcoming appointments."}, {"q": "Why do I feel pressure low in my pelvis?\u200b", "a": "Your growing baby places increasing pressure on your pelvic muscles, bladder, and cervix. This \ncan cause a feeling of heaviness or pressure, which is common during the third trimester."}, {"q": "Should I be monitoring my baby''s movements every day?\u200b", "a": "Yes. By this stage, you should be familiar with your baby''s normal movement pattern. If you \nnotice a significant decrease in movement, contact your healthcare provider immediately."}]'::jsonb, '[{"myth": "If the baby turns head-down early, labor will happen soon.", "fact": "Many babies move into the head-down position weeks before labor begins. Being \nhead-down does not necessarily mean labor is imminent."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    30, 'Jicama (or Large Squash)', '🍎', 41, 1700.0,
    'Your baby is entering the final stages of development.

Week 32 is a period of rapid weight gain and continued organ maturation. Your baby''s immune 
system is becoming stronger as antibodies pass from you through the placenta. Your body 
continues preparing for labor with hormonal changes, pelvic relaxation, and increasing uterine 
activity.', 'Your baby continues preparing for life outside the womb.

Your baby''s lungs are becoming increasingly efficient, although they continue maturing until 
birth. The brain develops rapidly with more complex neural connections, and the digestive 
system is fully capable of swallowing and processing amniotic fluid. Fingernails and toenails are 
almost completely developed.', 'Your body is working harder than ever.

Your uterus has expanded significantly, causing increased pressure on your lungs, bladder, 
stomach, ribs, and pelvis. Baby movements remain regular but may feel slower, stronger, or 
more like stretches because there is less room inside the uterus.', 'Your hormones continue preparing your body for childbirth.

●​ Progesterone continues maintaining pregnancy. 
●​ Estrogen continues rising and prepares the uterus for labor. 
●​ Relaxin further softens pelvic joints and ligaments. 
●​ Prolactin continues preparing your breasts for breastfeeding. 
●​ Oxytocin receptors continue increasing as labor gradually approaches.',
    NULL, NULL, NULL, NULL, 'Yes, for most low-risk pregnancies.',
    'Travel 
Travel should be discussed with your healthcare provider. Long-distance travel becomes less 
comfortable, and some airlines restrict travel after this stage. 
Driving 
Continue wearing your seat belt correctly with the lap belt below your abdomen. 
Work 
If possible, reduce prolonged standing, heavy lifting, and repetitive physical work. Take frequent 
movement breaks. 
Skincare 
Continue moisturizing to reduce discomfort from dry, stretching skin. Use sunscreen daily. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Continue avoiding cat litter and wash your hands after gardening or handling pets. 
Flying 
Many airlines require medical clearance after 32 weeks, and some restrict travel after this point. 
Always confirm airline policies before making travel plans.', '🩺 
Appointments 
Continue attending prenatal appointments every two weeks. Your healthcare provider will 
monitor your baby''s growth, blood pressure, fetal position, and signs of labor. 
Scans 
Growth ultrasounds may be recommended if there are concerns about fetal growth, placenta 
function, or amniotic fluid levels. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Blood glucose monitoring (if applicable) 
●​ Additional blood tests if medically indicated 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (during flu season) 
●​ RSV vaccine (where recommended and available)', 'PCOS 
Continue healthy nutrition, blood sugar monitoring if advised, and routine prenatal care. 
Thyroid Disorders 
Continue prescribed medication and thyroid monitoring. 
Diabetes 
Maintain blood glucose targets, monitor fetal movements, and attend all specialist 
appointments. 
Hypertension 
Monitor blood pressure carefully and seek immediate medical attention for severe headache, 
blurred vision, upper abdominal pain, or sudden swelling. 
Twin Pregnancy 
Twin pregnancies require closer monitoring with more frequent ultrasounds and assessment for 
preterm labor. 
Previous C-section 
Continue discussing your planned mode of delivery with your obstetrician. 
Previous Miscarriage 
Continue routine prenatal monitoring and promptly report any unusual symptoms. 
IVF Pregnancy 
Continue routine obstetric care with specialist follow-up as recommended.', '●​ Finalize the hospital route and transportation plan. 
●​ Learn the signs of labor together. 
●​ Continue talking, reading, and singing to the baby. 
●​ Help with physically demanding household tasks. 
●​ Encourage rest and hydration. 
●​ Prepare the baby''s sleeping area and essentials.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Mild back pain", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Heartburn", "\u200b Swollen feet", "\u200b Difficulty sleeping", "\u200b Leg cramps", "\u200b Fatigue"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Practice pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Review your birth plan.", "\u200b Keep your hospital bag ready."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Breast pump", "\u200b Baby diapers", "\u200b Baby wipes", "\u200b Baby carrier", "\u200b Swaddles", "\u200b Nursing pillow", "\u200b Postpartum recovery kit"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal if my baby pushes instead of kicks?\u200b", "a": "Yes. As your baby grows and space becomes more limited, movements often feel like \nstretches, rolls, or firm pushes instead of quick kicks. The important thing is that your baby''s \nusual movement pattern continues."}, {"q": "Can my baby still change position?\u200b", "a": "Yes. Although many babies are head-down by Week 32, some may still turn in the coming \nweeks. Your healthcare provider will continue checking your baby''s position during prenatal \nvisits."}, {"q": "Why am I feeling more pressure in my pelvis?\u200b", "a": "As your baby grows and may begin settling lower into the pelvis, increased pressure on the \npelvic floor, bladder, and hips is common during the third trimester."}]'::jsonb, '[{"myth": "Once the baby is head-down, they cannot change position again.", "fact": "Many babies remain head-down after turning, but some can still change position until the \nlater weeks of pregnancy. Your healthcare provider will monitor your baby''s position throughout \nthe remainder of your pregnancy."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    31, 'Pineapple', '🍎', 43, 1900.0,
    'Your baby is almost fully developed.

Week 33 marks another major milestone in pregnancy. Nearly all of your baby''s organs are fully 
formed and are now focused on maturation and growth. Your baby''s immune system continues 
strengthening with antibodies transferred through the placenta, while your body prepares for 
labor and breastfeeding.', 'Your baby''s organs are nearly ready for birth.

Your baby''s brain continues developing rapidly, improving coordination, memory, and sensory 
processing. The lungs continue producing surfactant and are close to being fully mature. Body 
fat continues increasing, giving your baby a smoother appearance and helping regulate body 
temperature after birth.', 'Your body is preparing for labor.

Your uterus is now just below your rib cage, making your abdomen feel very full. As your baby 
grows, pressure on your bladder, pelvis, and diaphragm increases. Many mothers notice more 
frequent Braxton Hicks contractions, increased fatigue, swelling, and discomfort while sleeping.', 'Hormones continue preparing your body for birth.

●​ Progesterone continues supporting pregnancy. 
●​ Estrogen levels continue rising to prepare the uterus for labor. 
●​ Relaxin further softens pelvic joints and ligaments. 
●​ Prolactin prepares the breasts for breastfeeding. 
●​ Oxytocin receptors continue increasing as labor approaches.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Travel should be discussed with your healthcare provider. Long-distance travel becomes 
increasingly uncomfortable, and some providers recommend staying closer to your planned 
birth location. 
Driving 
Wear your seat belt properly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Reduce prolonged standing or physically demanding tasks where possible. Continue taking 
regular movement breaks. 
Skincare 
Continue using pregnancy-safe moisturizers and sunscreen. Dry, itchy skin and stretch marks 
are common. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Avoid cleaning cat litter and maintain good hygiene after handling pets or gardening. 
Flying 
Many airlines restrict travel after 34–36 weeks, and medical clearance is often required after 32 
weeks. Always check airline policies before travel.', '🩺 
Appointments 
Continue prenatal visits every two weeks. Your healthcare provider will monitor: 
●​ Baby''s growth 
●​ Baby''s position 
●​ Blood pressure 
●​ Weight 
●​ Fetal heart rate 
●​ Signs of preterm labor 
Scans 
Growth ultrasounds may be performed if medically indicated or if there are concerns about fetal 
growth, placenta function, or amniotic fluid. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Blood glucose monitoring (if applicable) 
●​ Additional blood tests if clinically indicated 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended according to local guidelines)', 'PCOS 
Continue healthy eating, routine prenatal care, and blood sugar monitoring if advised. 
Thyroid Disorders 
Continue medication and thyroid function monitoring. 
Diabetes 
Maintain blood glucose targets and attend all scheduled specialist appointments. 
Hypertension 
Monitor blood pressure closely and seek urgent medical care for severe headache, blurred 
vision, upper abdominal pain, sudden swelling, or reduced fetal movement. 
Twin Pregnancy 
Expect more frequent ultrasounds and monitoring for fetal growth and signs of preterm labor. 
Previous C-section 
Continue discussing your delivery plan, including VBAC eligibility or repeat cesarean timing. 
Previous Miscarriage 
Continue attending routine prenatal appointments and promptly report any concerning 
symptoms. 
IVF Pregnancy 
Continue routine obstetric care with specialist follow-up as recommended.', '●​ Keep the hospital bag and important documents ready. 
●​ Learn the signs of labor together. 
●​ Help with physically demanding household chores. 
●​ Continue reading, talking, and singing to the baby. 
●​ Support healthy meals, hydration, and rest. 
●​ Prepare for the first few weeks after birth by organizing household essentials.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Back pain", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Heartburn", "\u200b Difficulty sleeping", "\u200b Leg cramps", "\u200b Fatigue"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Perform pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Keep your hospital bag ready.", "\u200b Review emergency contact numbers."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Nursing pillow", "\u200b Baby diapers", "\u200b Swaddles", "\u200b Baby blankets", "\u200b Infant first-aid kit", "\u200b Postpartum care supplies", "\u200b Baby bath essentials"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal to feel stronger pressure in my pelvis?\u200b", "a": "Yes. As your baby grows and may begin settling lower into your pelvis, increased pelvic \npressure and heaviness are common during the third trimester."}, {"q": "How much should my baby move now?\u200b", "a": "Your baby should continue following their usual movement pattern. Movements may feel \ndifferent because there is less room, but they should not become significantly less frequent."}, {"q": "Should I have my hospital bag packed?\u200b", "a": "Yes. By Week 33, it''s a good idea to have your hospital bag packed and your transportation \nplan ready, as labor can occasionally begin earlier than expected."}]'::jsonb, '[{"myth": "Braxton Hicks contractions always mean labor is about to start.", "fact": "Braxton Hicks contractions are common during late pregnancy and help prepare your \nuterus for labor. They are usually irregular, mild, and often improve with rest or hydration. \nRegular, increasingly painful contractions should be evaluated promptly."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    32, 'Cantaloupe (Muskmelon)', '🍎', 44, 2100.0,
    'Your baby is almost ready for birth.

Week 34 marks the beginning of the final stretch of pregnancy. Your baby''s body is primarily 
focused on gaining weight and maturing the lungs, brain, and immune system. Your healthcare 
provider will also begin paying closer attention to your baby''s position and signs of labor.', 'Your baby''s organs are almost fully mature.

Your baby''s lungs are nearly ready to function independently after birth. The brain continues 
forming millions of neural connections every day, and body fat continues increasing to help 
regulate temperature after delivery. Vernix caseosa (the creamy protective coating) becomes 
thicker while much of the lanugo begins disappearing.', 'Your body is entering the final preparation phase.

Your uterus is now close to its highest point beneath your rib cage. Pressure on your lungs and 
stomach may increase, making deep breathing and large meals uncomfortable. Many mothers 
experience fatigue, pelvic discomfort, frequent urination, and stronger Braxton Hicks 
contractions.', 'Your hormones continue preparing your body for labor and breastfeeding.

●​ Progesterone continues supporting pregnancy. 
●​ Estrogen reaches higher levels to prepare the uterus for labor. 
●​ Relaxin keeps softening pelvic ligaments. 
●​ Prolactin prepares the breasts for milk production. 
●​ Oxytocin receptor numbers continue increasing as your body prepares for labor.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Stay close to your planned delivery hospital if possible. Long-distance travel should be 
discussed with your healthcare provider. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen. 
Work 
If possible, reduce physically demanding work and take frequent breaks throughout the day. 
Skincare 
Continue moisturizing dry or itchy skin and using sunscreen outdoors. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Continue avoiding cat litter and practice proper hand hygiene. 
Flying 
Many airlines restrict travel after 34–36 weeks, particularly without medical clearance. Confirm 
airline requirements before making travel plans.', '🩺 
Appointments 
Continue prenatal visits every two weeks. Your healthcare provider will monitor: 
●​ Baby''s position 
●​ Baby''s growth 
●​ Blood pressure 
●​ Weight 
●​ Fundal height 
●​ Fetal heart rate 
●​ Signs of preterm labor 
Scans 
Growth ultrasounds may be recommended if medically indicated or for high-risk pregnancies. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height measurement 
●​ Fetal heart rate assessment 
●​ Fetal movement review 
●​ Blood glucose monitoring (if applicable) 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended according to local guidelines)', 'PCOS 
Continue healthy eating, regular prenatal care, and blood sugar monitoring if advised. 
Thyroid Disorders 
Continue medication and thyroid monitoring. 
Diabetes 
Maintain blood glucose targets and continue fetal movement monitoring. 
Hypertension 
Seek immediate care for severe headache, blurred vision, upper abdominal pain, sudden 
swelling, or reduced fetal movement. 
Twin Pregnancy 
Continue frequent monitoring for fetal growth, labor symptoms, and placental health. 
Previous C-section 
Continue discussing delivery planning and hospital admission with your obstetrician. 
Previous Miscarriage 
Continue routine prenatal care and promptly report concerning symptoms. 
IVF Pregnancy 
Continue routine obstetric care with specialist follow-up.', '●​ Keep the car fueled and transportation ready. 
●​ Learn the signs of labor together. 
●​ Help complete any remaining nursery setup. 
●​ Support healthy meals and hydration. 
●​ Encourage rest and relaxation. 
●​ Review emergency contacts and hospital admission procedures.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Mild swelling", "\u200b Frequent urination", "\u200b Back pain", "\u200b Heartburn", "\u200b Difficulty sleeping", "\u200b Fatigue", "\u200b Mild shortness of breath"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Sleep 7\u20139 hours.", "\u200b Monitor your baby''s movement pattern.", "\u200b Practice pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Keep your hospital bag ready.", "\u200b Review labor warning signs."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Nursing pillow", "\u200b Baby diapers", "\u200b Baby wipes", "\u200b Infant clothing", "\u200b Car seat", "\u200b Baby blanket", "\u200b Postpartum recovery supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is my baby fully developed now?\u200b", "a": "Almost. Most organs are fully formed, but the lungs, brain, and immune system continue \nmaturing during the remaining weeks of pregnancy."}, {"q": "Why do I feel a strong urge to clean and organize?\u200b", "a": "Many parents experience a \"nesting instinct\" in late pregnancy. This natural urge to prepare \nyour home for the baby''s arrival is common, but avoid overexertion and ask for help with \nphysically demanding tasks."}, {"q": "Should I worry if my baby hiccups every day?\u200b", "a": "No. Regular fetal hiccups are common during this stage and are generally considered a normal \npart of breathing muscle and nervous system development. If you notice any sudden or \nconcerning changes in your baby''s movement pattern, contact your healthcare provider."}]'::jsonb, '[{"myth": "Drinking castor oil or eating spicy food will safely start labor.", "fact": "There is no reliable evidence that these methods safely induce labor. Castor oil can \ncause diarrhea, dehydration, and discomfort. Labor induction should only be performed under \nmedical guidance when appropriate."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    33, 'Honeydew Melon', '🍎', 45, 2400.0,
    'Your baby is almost ready to meet you.

Week 35 marks the beginning of the final month before full term. Your baby''s body is primarily 
focused on gaining weight, strengthening the lungs, brain, and immune system, and preparing 
for birth. Your body also begins making final preparations for labor.', 'Your baby''s body is nearly ready for life outside the womb.

Your baby''s lungs are almost fully mature and continue producing surfactant. The kidneys and 
liver are functioning well, and the digestive system is ready to process breast milk after birth. 
Most of the lanugo has disappeared, while vernix continues protecting the skin.', 'Your body is preparing for labor.

Your uterus has reached one of its largest sizes, placing pressure on your lungs, stomach, 
bladder, and pelvis. Braxton Hicks contractions may become more noticeable, and you may 
experience increased pelvic heaviness as your baby settles lower into the pelvis.', 'Your body continues preparing for labor and breastfeeding.

●​ Estrogen continues increasing, helping prepare the uterus for labor. 
●​ Progesterone continues supporting pregnancy. 
●​ Relaxin keeps softening pelvic joints and ligaments. 
●​ Prolactin prepares the breasts for breastfeeding. 
●​ Oxytocin receptors continue increasing, making the uterus more responsive as labor 
approaches.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies.',
    'Travel 
Stay close to your planned birth hospital. Long-distance travel is generally discouraged unless 
approved by your healthcare provider. 
Driving 
Wear your seat belt correctly with the lap belt below your abdomen and the shoulder belt across 
your chest. 
Work 
Reduce physically demanding activities and begin maternity leave if recommended or planned. 
Skincare 
Continue moisturizing dry or itchy skin and protecting your skin from excessive sun exposure. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Avoid changing cat litter and continue practicing good hygiene. 
Flying 
Many airlines do not allow travel after 36 weeks, and some require medical clearance after 
34–35 weeks. Always verify airline policies before traveling.', '🩺 
Appointments 
Continue attending prenatal appointments every two weeks. Your healthcare provider will 
monitor: 
●​ Baby''s position 
●​ Blood pressure 
●​ Baby''s growth 
●​ Fetal heart rate 
●​ Weight 
●​ Signs of labor 
Scans 
Ultrasound examinations are usually performed only if medically indicated or if additional 
monitoring is needed. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate assessment 
●​ Fetal movement review 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended according to local guidelines)', 'PCOS 
Continue following your nutrition plan and monitor blood sugar if advised. 
Thyroid Disorders 
Continue medication and routine thyroid monitoring. 
Diabetes 
Maintain target blood glucose levels and continue monitoring fetal movements carefully. 
Hypertension 
Report severe headaches, vision changes, upper abdominal pain, sudden swelling, or reduced 
fetal movement immediately. 
Twin Pregnancy 
Twins often receive closer monitoring, and delivery planning may begin around this stage. 
Previous C-section 
Review your delivery plan and discuss the timing of a repeat cesarean or VBAC with your 
obstetrician. 
Previous Miscarriage 
Continue routine prenatal monitoring and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue routine obstetric care and specialist follow-up as advised.', '●​ Keep transportation available at all times. 
●​ Review the route to the hospital. 
●​ Help with household chores to reduce physical strain. 
●​ Continue talking and reading to the baby. 
●​ Learn newborn feeding and diaper-changing basics. 
●​ Be prepared to support your partner emotionally and physically during labor.',
    '["\u200b Strong fetal movements", "\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Back pain", "\u200b Heartburn", "\u200b Difficulty sleeping", "\u200b Fatigue", "\u200b Lightning crotch"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Exercise moderately.", "\u200b Monitor your baby''s movement pattern.", "\u200b Sleep 7\u20139 hours.", "\u200b Practice pelvic floor exercises.", "\u200b Attend prenatal appointments.", "\u200b Keep your hospital bag packed.", "\u200b Review labor warning signs."]'::jsonb, '["\u200b Hospital bag essentials", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Nursing pillow", "\u200b Newborn diapers", "\u200b Baby wipes", "\u200b Infant clothing", "\u200b Baby blankets", "\u200b Car seat (installed)", "\u200b Postpartum recovery essentials"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage of amniotic fluid", "\u200b Regular painful contractions occurring every 5\u201310 minutes", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it normal to feel sharp pain low in my pelvis?\u200b", "a": "Yes. \"Lightning crotch\" is a common third-trimester symptom caused by your baby''s position \nand increased pressure on pelvic nerves. If pain is severe, persistent, or accompanied by \nbleeding or contractions, contact your healthcare provider."}, {"q": "Could I go into labor this week?\u200b", "a": "Yes. Labor can begin at any time, although Week 35 is still considered late preterm. Contact \nyour healthcare provider if you have regular contractions, your water breaks, or you notice \nvaginal bleeding."}, {"q": "Should my baby''s movements still be strong?\u200b", "a": "Yes. Movements may feel different because space is limited, but your baby should continue \nmoving regularly every day."}]'::jsonb, '[{"myth": "Once your baby \"drops,\" labor will start within a day or two.", "fact": "Some babies move lower into the pelvis weeks before labor begins, especially in first \npregnancies. Others may not \"drop\" until labor has already started."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    34, 'Romaine Lettuce', '🍎', 46, 2600.0,
    'You''re entering the final weeks before meeting your baby.

Week 36 marks the beginning of your last month of pregnancy. Your baby is putting on the 
finishing touches before birth, while your body prepares for labor. Healthcare providers begin 
monitoring you more closely for signs of labor and your baby''s position.', 'Your baby is almost ready for birth.

Most of your baby''s organs are fully developed and functioning. The lungs are nearly mature, 
although they continue producing surfactant. The brain will continue growing rapidly even after 
birth. Body fat continues increasing, helping your baby regulate body temperature.', 'Your body is making the final preparations for labor.

Your baby may begin dropping lower into your pelvis (lightening), especially in a first pregnancy. 
This may reduce pressure on your lungs but increase pressure on your bladder and pelvis. 
Braxton Hicks contractions may become more frequent, and many mothers notice an increase 
in vaginal discharge.', 'Your hormones are preparing your body for labor.

●​ Estrogen levels continue increasing. 
●​ Progesterone continues supporting pregnancy while preparing for labor. 
●​ Relaxin keeps loosening pelvic joints. 
●​ Prolactin prepares the breasts for milk production. 
●​ Oxytocin receptors increase significantly, preparing your uterus for effective contractions.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider advises otherwise.',
    'Travel 
Stay close to your planned birth hospital. Avoid unnecessary long-distance travel unless 
approved by your healthcare provider. 
Driving 
Continue wearing your seat belt properly. Avoid driving if contractions begin or if you feel unwell. 
Work 
Many parents begin maternity leave around this time. Reduce physical exertion and prioritize 
rest. 
Skincare 
Continue moisturizing itchy skin and protecting yourself from excessive sun exposure. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Continue avoiding cat litter and ensure pets are prepared for the baby''s arrival. 
Flying 
Most airlines do not allow travel after 36 weeks for uncomplicated singleton pregnancies. 
Check airline policies if travel is unavoidable.', '🩺 
Appointments 
From this week onward, prenatal appointments are typically weekly until delivery. 
Your healthcare provider may assess: 
●​ Baby''s position 
●​ Baby''s heart rate 
●​ Blood pressure 
●​ Weight 
●​ Cervical changes (if clinically indicated) 
●​ Signs of labor 
●​ Fetal movement 
Scans 
Ultrasound examinations are performed only if medically indicated or for high-risk pregnancies. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate 
●​ Group B Streptococcus (GBS) screening is commonly performed between 36–37 
weeks in many countries. 
●​ Blood glucose review (if applicable) 
Vaccines 
●​ Tdap vaccine (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended according to local guidelines)', 'PCOS 
Continue following your nutrition and monitoring plan. Attend all weekly appointments. 
Thyroid Disorders 
Continue medication and thyroid monitoring as advised. 
Diabetes 
Maintain blood glucose targets and continue fetal movement monitoring. Delivery timing may be 
discussed depending on glucose control and fetal growth. 
Hypertension 
Blood pressure monitoring becomes especially important. Seek immediate care for severe 
headache, blurred vision, upper abdominal pain, sudden swelling, or reduced fetal movement. 
Twin Pregnancy 
Many twin pregnancies deliver between 36–38 weeks, depending on the type of twins and 
maternal-fetal health. Your provider will discuss the safest timing. 
Previous C-section 
Finalize delivery planning, including the timing of a repeat cesarean or plans for VBAC if 
appropriate. 
Previous Miscarriage 
Continue routine monitoring and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue specialist and routine obstetric care. Delivery planning discussions often begin around 
this stage.', '●​ Keep the hospital bag and important documents easily accessible. 
●​ Make sure the car has fuel and the baby car seat is properly installed. 
●​ Learn the signs of true labor. 
●​ Help with physically demanding tasks. 
●​ Encourage rest, hydration, and nutritious meals. 
●​ Be emotionally available, as anxiety often increases during these final weeks.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Back pain", "\u200b Heartburn", "\u200b Fatigue", "\u200b Difficulty sleeping", "\u200b Lightning crotch", "\u200b Increased vaginal discharge"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat balanced meals.", "\u200b Exercise if comfortable.", "\u200b Monitor your baby''s movement pattern.", "\u200b Sleep 7\u20139 hours.", "\u200b Attend weekly prenatal appointments.", "\u200b Keep your hospital bag ready.", "\u200b Keep emergency contact numbers available.", "\u200b Review the signs of labor with your partner."]'::jsonb, '["\u200b Hospital admission documents", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Newborn diapers", "\u200b Baby wipes", "\u200b Baby clothes", "\u200b Swaddles", "\u200b Car seat (installed)", "\u200b Postpartum recovery kit", "\u200b Breastfeeding supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Leakage or a gush of amniotic fluid", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is my baby considered full term now?\u200b", "a": "No. At 36 weeks, your baby is considered late preterm. A pregnancy reaches early term at 37 \nweeks and full term between 39 weeks 0 days and 40 weeks 6 days."}, {"q": "What is the Group B Strep (GBS) test?\u200b", "a": "GBS screening is a simple swab test performed around 36\u201337 weeks in many countries. It \nchecks for Group B Streptococcus bacteria, which are usually harmless to adults but can cause \nserious infections in newborns. If positive, antibiotics are typically given during labor to reduce \nthe baby''s risk of infection."}, {"q": "How do I know if labor is starting?\u200b", "a": "Signs of labor may include regular contractions that become stronger and closer together, your \nwater breaking, bloody show (passing the mucus plug with blood), and increasing pelvic \npressure. Contact your healthcare provider if you think labor has begun."}]'::jsonb, '[{"myth": "Losing your mucus plug means you''ll definitely go into labor within a few hours.", "fact": "Losing the mucus plug may happen days or even weeks before labor starts. While it can \nbe a sign that your cervix is changing, it does not reliably predict when labor will begin."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    35, 'Swiss Chard (or Winter Melon)', '🍎', 47, 2900.0,
    'Your baby is ready to arrive whenever labor begins.

Week 37 marks an exciting milestone. Your baby is considered early term and has an excellent 
chance of thriving after birth. While every additional week until full term provides further benefits, 
most babies born from this point onward require little or no specialized medical care.', 'Your baby is fully developed and gaining the finishing touches.

Your baby''s lungs are functioning well, body fat continues to increase, and the immune system 
continues strengthening through antibodies received from you. The brain is still growing rapidly, 
and this development will continue well after birth.', 'Your body is preparing for active labor.

Many mothers notice increased pelvic pressure as the baby settles lower into the pelvis. 
Breathing may become easier if the baby has "dropped," but bladder pressure usually 
increases. Braxton Hicks contractions may become more frequent and stronger, making it 
difficult to distinguish them from early labor.', 'Your hormones are preparing for childbirth.

●​ Estrogen reaches very high levels. 
●​ Progesterone continues supporting pregnancy while its effects gradually become less 
dominant. 
●​ Oxytocin receptors continue increasing, making contractions more effective. 
●​ Relaxin continues loosening pelvic joints. 
●​ Prolactin prepares your breasts for breastfeeding.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider advises otherwise.',
    'Travel 
Remain close to your planned delivery hospital. Long-distance travel is generally discouraged. 
Driving 
Drive only if you feel comfortable and are not experiencing contractions or signs of labor. 
Work 
Many parents are now on maternity leave. Focus on rest, hydration, and preparing for delivery. 
Skincare 
Continue using pregnancy-safe moisturizers and sunscreen. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Prepare your pets for the baby''s arrival and continue avoiding cat litter. 
Flying 
Most airlines do not allow travel after 36 weeks in uncomplicated singleton pregnancies.', '🩺 
Appointments 
Prenatal visits are typically weekly from now until delivery. 
Your healthcare provider may monitor: 
●​ Baby''s position 
●​ Cervical changes (if clinically indicated) 
●​ Blood pressure 
●​ Weight 
●​ Baby''s heart rate 
●​ Signs of labor 
●​ Fetal movement 
Scans 
Ultrasound is usually performed only if medically indicated or if additional monitoring is required. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate assessment 
●​ Review of Group B Streptococcus (GBS) results 
●​ Blood glucose review (if applicable) 
Vaccines 
●​ Tdap (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (if eligible and available according to local recommendations)', 'PCOS 
Continue attending weekly appointments and monitor blood sugar if advised. 
Thyroid Disorders 
Continue medication and thyroid monitoring until delivery. 
Diabetes 
Monitor blood glucose closely. Delivery timing may be discussed depending on blood sugar 
control and fetal well-being. 
Hypertension 
Continue close monitoring. Seek urgent medical attention for severe headache, blurred vision, 
upper abdominal pain, sudden swelling, or reduced fetal movement. 
Twin Pregnancy 
Many twin pregnancies are delivered between 36–38 weeks, depending on the type of twins 
and maternal-fetal health. 
Previous C-section 
Confirm your scheduled cesarean date if planned, or review labor instructions if attempting a 
VBAC. 
Previous Miscarriage 
Continue routine prenatal care and report any concerning symptoms promptly. 
IVF Pregnancy 
Continue routine obstetric care and finalize delivery planning with your healthcare team.', '●​ Keep your phone available at all times. 
●​ Know the quickest route to the hospital. 
●​ Help monitor contraction timing if labor begins. 
●​ Support healthy meals and hydration. 
●​ Continue encouraging rest and relaxation. 
●​ Provide reassurance and emotional support as labor approaches.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Back pain", "\u200b Difficulty sleeping", "\u200b Heartburn", "\u200b Increased vaginal discharge", "\u200b Nesting instinct", "\u200b Fatigue"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Drink plenty of water.", "\u200b Eat nutritious meals.", "\u200b Monitor your baby''s movement pattern.", "\u200b Walk if comfortable.", "\u200b Practice breathing exercises.", "\u200b Attend weekly prenatal appointments.", "\u200b Keep your hospital bag and documents ready.", "\u200b Charge your phone and arrange transportation.", "\u200b Review labor signs with your partner."]'::jsonb, '["\u200b Hospital admission documents", "\u200b Nursing bras", "\u200b Breastfeeding pillow", "\u200b Breast pads", "\u200b Newborn diapers", "\u200b Baby wipes", "\u200b Infant clothing", "\u200b Swaddles", "\u200b Car seat (installed)", "\u200b Postpartum care kit"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Water breaking", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is my baby full term now?\u200b", "a": "Your baby is Early Term at 37 weeks. While most babies born now do very well, pregnancies \nthat continue until 39\u201340 weeks are considered Full Term and generally have the lowest risk of \nbreathing and feeding difficulties."}, {"q": "What is a bloody show?\u200b", "a": "A bloody show is the passage of blood-tinged mucus from the cervix as it begins to soften and \nopen. It can occur hours, days, or even weeks before labor begins."}, {"q": "How do I know if my water has broken?\u200b", "a": "You may notice a sudden gush or a steady trickle of clear or pale fluid from the vagina. If you \nthink your water has broken, contact your healthcare provider or maternity unit promptly, even if \ncontractions have not started."}]'::jsonb, '[{"myth": "Once you''re 37 weeks pregnant, there''s no benefit to staying pregnant longer.", "fact": "Although 37 weeks is considered Early Term, important development\u2014especially of the \nbrain and lungs\u2014continues through 39\u201340 weeks. Unless there is a medical reason to deliver \nsooner, allowing labor to begin naturally or waiting until the recommended time often provides \nadditional benefits for the baby."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    36, 'Leek', '🍎', 48, 3000.0,
    'Your baby is fully developed and ready for birth.

Week 38 is considered Full Term, meaning your baby has completed nearly all fetal 
development. The remaining days in the womb mainly support continued brain growth, weight 
gain, and immune protection. Your healthcare provider will continue monitoring both you and 
your baby weekly until delivery.', 'Your baby is ready to meet you.

Your baby''s lungs are fully mature, and breathing movements are well established. The 
digestive system is ready to process breast milk, and the sucking, swallowing, grasping, and 
blinking reflexes are fully developed. Most babies remain in the head-down position while 
waiting for labor to begin.', 'Your body is ready for labor.

Your cervix may begin softening (ripening), thinning (effacement), and gradually opening 
(dilation). Braxton Hicks contractions may become stronger, making it difficult to distinguish 
them from early labor. Pelvic pressure usually increases as your baby settles lower into your 
pelvis.', 'Your body is preparing to begin labor.

●​ Estrogen reaches peak levels. 
●​ Progesterone continues supporting pregnancy while labor signaling increases. 
●​ Oxytocin receptors are abundant in the uterus. 
●​ Prostaglandins help soften and prepare the cervix. 
●​ Relaxin continues loosening pelvic ligaments.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider advises otherwise.',
    'Travel 
Stay close to your planned delivery hospital. Avoid unnecessary travel. 
Driving 
Drive only if you are comfortable and not experiencing contractions. 
Work 
Most parents have already started maternity leave. Prioritize rest and preparation for birth. 
Skincare 
Continue using pregnancy-safe moisturizers and sunscreen. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Prepare pets for the baby''s arrival and maintain good hygiene. 
Flying 
Commercial flying is generally not recommended after 36 weeks for singleton pregnancies.', '🩺 
Appointments 
Continue weekly prenatal appointments. 
Your healthcare provider may assess: 
●​ Baby''s position 
●​ Blood pressure 
●​ Baby''s heart rate 
●​ Weight 
●​ Cervical changes (when clinically appropriate) 
●​ Signs of labor 
●​ Fetal movement 
●​ Review GBS results 
Scans 
Ultrasound is generally performed only if medically indicated. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Additional monitoring if medically indicated 
Vaccines 
●​ Tdap (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended and appropriate)', 'PCOS 
Continue weekly prenatal care and monitor blood sugar if recommended. 
Thyroid Disorders 
Continue medication and monitoring until delivery. 
Diabetes 
Maintain blood glucose control. Your healthcare provider may discuss induction timing 
depending on your pregnancy. 
Hypertension 
Monitor blood pressure carefully. Immediate medical evaluation is needed for severe headache, 
blurred vision, severe swelling, upper abdominal pain, or decreased fetal movement. 
Twin Pregnancy 
Many twin pregnancies have already delivered by this stage. If still pregnant, expect close 
monitoring and delivery planning. 
Previous C-section 
Review your scheduled cesarean date or VBAC labor instructions. 
Previous Miscarriage 
Continue routine monitoring and promptly report concerning symptoms. 
IVF Pregnancy 
Continue weekly monitoring and finalize delivery planning.', '●​ Keep the hospital bag in the car or near the door. 
●​ Be ready to time contractions. 
●​ Keep emergency contact numbers accessible. 
●​ Help maintain a calm environment. 
●​ Encourage hydration and rest. 
●​ Be prepared to leave for the hospital at any time.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Back pain", "\u200b Difficulty sleeping", "\u200b Mild swelling", "\u200b Heartburn", "\u200b Lightning crotch", "\u200b Nesting instinct", "\u200b Fatigue"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Monitor your baby''s movement pattern.", "\u200b Walk if comfortable.", "\u200b Practice breathing techniques.", "\u200b Attend weekly prenatal appointments.", "\u200b Keep your hospital bag ready.", "\u200b Keep your phone fully charged.", "\u200b Review labor signs daily."]'::jsonb, '["\u200b Final hospital checklist", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Breastfeeding supplies", "\u200b Baby diapers", "\u200b Baby wipes", "\u200b Infant clothing", "\u200b Car seat", "\u200b Baby blanket", "\u200b Postpartum recovery essentials"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Water breaking", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is my baby fully developed now?\u200b", "a": "Yes. At 38 weeks, your baby is considered Full Term and is fully developed. However, the \nbrain and lungs continue to mature slightly until birth."}, {"q": "Is it normal to lose my mucus plug now?\u200b", "a": "Yes. Losing your mucus plug is common during the final weeks of pregnancy. Labor may begin \nwithin hours, days, or even weeks afterward, so it does not predict exactly when labor will start."}, {"q": "When should I go to the hospital?\u200b", "a": "Follow your healthcare provider''s instructions. Many providers recommend going when \ncontractions are regular (often every 5 minutes, lasting about 1 minute for at least 1 hour), if \nyour water breaks, if you have heavy bleeding, or if you notice reduced fetal movement."}]'::jsonb, '[{"myth": "Due dates are the exact day your baby will be born.", "fact": "A due date is an estimate. Most babies are born between 37 and 42 weeks, and only a \nsmall percentage are born exactly on their estimated due date."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    37, 'Mini Watermelon', '🍎', 49, 3200.0,
    'Your baby is ready for life outside the womb.

Week 39 is considered the ideal time for most babies to be born. Research shows babies born 
during this week generally have the lowest risk of breathing difficulties, feeding problems, and 
neonatal complications compared with babies born earlier.', 'Your baby is fully prepared for birth.

Your baby''s lungs are fully mature, body fat continues increasing, and the brain keeps 
developing rapidly. The placenta continues supplying oxygen and nutrients while also 
transferring antibodies that help protect your baby after birth.', 'Your body is ready for labor.

Your cervix continues softening, thinning, and may begin dilating. Braxton Hicks contractions 
may become difficult to distinguish from true labor contractions. You may also notice increased 
pelvic pressure, back discomfort, and changes in vaginal discharge.', 'Your body is actively preparing for labor.

●​ Estrogen reaches its highest levels. 
●​ Oxytocin receptors peak, preparing the uterus for effective contractions. 
●​ Prostaglandins continue softening the cervix. 
●​ Relaxin maintains flexibility of the pelvis. 
●​ Prolactin prepares the breasts for breastfeeding.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider recommends 
otherwise.',
    'Travel 
Remain close to your planned birth hospital and avoid unnecessary travel. 
Driving 
Drive only if comfortable and you are not experiencing contractions or labor symptoms. 
Work 
Most parents are now on maternity leave. Prioritize rest and preparing for your baby''s arrival. 
Skincare 
Continue pregnancy-safe moisturizers and sunscreen. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Ensure pet care arrangements are ready for your hospital stay. 
Flying 
Commercial air travel is generally not recommended after 36 weeks.', '🩺 
Appointments 
Continue weekly prenatal appointments. 
Your healthcare provider may assess: 
●​ Baby''s position 
●​ Blood pressure 
●​ Baby''s heart rate 
●​ Weight 
●​ Cervical changes (if appropriate) 
●​ Fetal movement 
●​ Signs of labor 
Scans 
Ultrasound examinations are generally performed only if medically indicated. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate assessment 
●​ Review fetal movement 
●​ Additional fetal monitoring if necessary 
Vaccines 
●​ Tdap (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended and appropriate)', 'PCOS 
Continue weekly prenatal care and follow your healthcare provider''s recommendations 
regarding blood sugar and labor planning. 
Thyroid Disorders 
Continue medication and routine monitoring until delivery. 
Diabetes 
Delivery timing may be planned depending on blood glucose control and fetal well-being. 
Continue glucose monitoring. 
Hypertension 
Continue close monitoring. Seek immediate medical care for severe headache, vision changes, 
upper abdominal pain, sudden swelling, or reduced fetal movement. 
Twin Pregnancy 
Most twin pregnancies have delivered by this stage. If still pregnant, expect intensive monitoring 
and individualized delivery planning. 
Previous C-section 
If a repeat cesarean is planned, it is commonly scheduled around this time unless labor begins 
earlier. If attempting a VBAC, review labor instructions with your healthcare provider. 
Previous Miscarriage 
Continue routine monitoring and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue routine obstetric care and follow your individualized birth plan.', '●​ Stay ready to leave for the hospital at any time. 
●​ Continue timing contractions if they begin. 
●​ Help maintain a calm environment. 
●​ Encourage hydration and light meals. 
●​ Keep all important documents together. 
●​ Offer reassurance and emotional support throughout labor preparation.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Back pain", "\u200b Difficulty sleeping", "\u200b Mild swelling", "\u200b Loose stools", "\u200b Fatigue", "\u200b Heartburn", "\u200b Nesting instinct"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Monitor your baby''s movement pattern.", "\u200b Walk if comfortable.", "\u200b Practice breathing exercises.", "\u200b Attend weekly appointments.", "\u200b Keep your hospital bag ready.", "\u200b Keep emergency contacts accessible.", "\u200b Rest as much as possible."]'::jsonb, '["\u200b Double-check hospital bag", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Breastfeeding supplies", "\u200b Infant diapers", "\u200b Baby wipes", "\u200b Going-home outfit for baby", "\u200b Installed infant car seat", "\u200b Postpartum recovery supplies", "\u200b Newborn feeding supplies"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Water breaking", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is Week 39 the best time for my baby to be born?\u200b", "a": "For most uncomplicated pregnancies, yes. Babies born at 39\u201340 weeks generally have the \nlowest risk of breathing problems, feeding difficulties, and neonatal complications."}, {"q": "How do I know if contractions are real labor?\u200b", "a": "True labor contractions become regular, stronger, longer, and closer together, and they \nusually continue despite resting or changing positions. Braxton Hicks contractions are typically \nirregular and often ease with hydration or rest."}, {"q": "Should my baby still move every day?\u200b", "a": "Absolutely. Your baby''s movements may feel different because there is less room, but they \nshould remain regular. A significant decrease in movement requires immediate medical \nevaluation."}]'::jsonb, '[{"myth": "If labor hasn''t started by Week 39, something is wrong.", "fact": "Labor begins naturally at different times for different pregnancies. Many healthy \npregnancies continue into Weeks 40 and 41. Your healthcare provider will monitor you and your \nbaby closely and discuss options if pregnancy continues beyond your due date."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    38, 'Small Pumpkin', '🍎', 50, 3300.0,
    'Your baby is ready to meet you.

Week 40 marks your estimated due date for a 40-week pregnancy. While many babies are born 
this week, it is also completely normal for pregnancy to continue into Weeks 41 or even 42 with 
appropriate medical monitoring. Your body continues preparing for labor through cervical 
changes, hormonal shifts, and regular uterine activity.', 'Your baby is fully developed and waiting for birth.

Your baby''s lungs are fully mature and ready for independent breathing. The brain continues 
developing rapidly and will keep growing after birth. Body fat helps regulate temperature, and 
the digestive system is prepared for breast milk or infant formula.', 'Your body is prepared for labor.

Your cervix may continue softening, thinning, and opening. Braxton Hicks contractions may 
become difficult to distinguish from true labor. Increased pelvic pressure, loose stools, back 
pain, and a bloody show may all be signs that labor is approaching.', 'Your body is preparing to begin labor naturally.

●​ Estrogen remains at peak levels. 
●​ Oxytocin receptors are highly active. 
●​ Prostaglandins continue softening the cervix. 
●​ Relaxin maintains pelvic flexibility. 
●​ Prolactin prepares your breasts for breastfeeding.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider advises otherwise. 
Some studies suggest semen may help soften the cervix, but there is no strong evidence that 
intercourse reliably induces labor.',
    'Travel 
Stay close to your hospital or birth center. Avoid unnecessary travel. 
Driving 
Avoid driving yourself if you think labor has started. Arrange for someone else to drive you to the 
hospital. 
Work 
Most parents have already started maternity leave. Focus on rest and preparing for your baby''s 
arrival. 
Skincare 
Continue pregnancy-safe skincare and stay hydrated. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Finalize arrangements for pet care during your hospital stay. 
Flying 
Commercial air travel is generally not recommended after 36 weeks.', '🩺 
Appointments 
Continue weekly prenatal appointments. If labor has not started, your healthcare provider may 
discuss additional monitoring or induction based on your health, your baby''s condition, and local 
guidelines. 
Your healthcare provider may assess: 
●​ Baby''s position 
●​ Blood pressure 
●​ Baby''s heart rate 
●​ Weight 
●​ Cervical changes (when clinically appropriate) 
●​ Fetal movement 
●​ Signs of labor 
Scans 
Additional ultrasounds or fetal monitoring (such as a non-stress test or biophysical profile) may 
be recommended if your pregnancy continues beyond your due date or if there are medical 
concerns. 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ Fundal height 
●​ Fetal heart rate assessment 
●​ Fetal movement review 
●​ Additional fetal surveillance if medically indicated 
Vaccines 
●​ Tdap (if not already received) 
●​ Influenza vaccine (seasonal) 
●​ RSV vaccine (where recommended and appropriate)', 'PCOS 
Continue attending appointments and follow your individualized birth plan. 
Thyroid Disorders 
Continue medication until delivery unless advised otherwise. 
Diabetes 
Your healthcare provider may recommend delivery around this time depending on blood glucose 
control and your baby''s well-being. 
Hypertension 
Continue close monitoring. Immediate medical evaluation is needed for severe headache, vision 
changes, severe swelling, upper abdominal pain, or reduced fetal movement. 
Twin Pregnancy 
Most twin pregnancies have already delivered. If still pregnant, close monitoring and 
individualized delivery planning are essential. 
Previous C-section 
Follow your scheduled cesarean plan or VBAC instructions provided by your healthcare team. 
Previous Miscarriage 
Continue routine monitoring and promptly report any concerning symptoms. 
IVF Pregnancy 
Continue following your individualized delivery plan with your obstetric team.', '●​ Keep your phone charged and available. 
●​ Be ready to leave for the hospital at any time. 
●​ Know how to time contractions. 
●​ Help create a calm environment. 
●​ Offer encouragement and reassurance during early labor. 
●​ Support hydration, nutrition, and rest while waiting for labor.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Frequent urination", "\u200b Difficulty sleeping", "\u200b Mild swelling", "\u200b Back pain", "\u200b Loose stools", "\u200b Fatigue", "\u200b Nesting instinct", "\u200b Increased vaginal discharge"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Monitor your baby''s movement pattern.", "\u200b Walk if comfortable.", "\u200b Practice labor breathing techniques.", "\u200b Attend prenatal appointments.", "\u200b Keep your hospital bag ready.", "\u200b Keep emergency contact numbers accessible.", "\u200b Rest and conserve energy for labor."]'::jsonb, '["\u200b Final hospital checklist", "\u200b Going-home outfit for baby", "\u200b Breastfeeding supplies", "\u200b Nursing bras", "\u200b Newborn diapers", "\u200b Baby wipes", "\u200b Infant car seat", "\u200b Postpartum recovery kit", "\u200b Baby blankets", "\u200b Infant thermometer"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Water breaking", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "My due date is today, but labor hasn''t started. Is that normal?\u200b", "a": "Yes. Only about 5% of babies are born exactly on their estimated due date. Many healthy \npregnancies continue into Weeks 41 or even 42 with appropriate monitoring."}, {"q": "Will my doctor recommend inducing labor?\u200b", "a": "It depends on your health, your baby''s condition, and local clinical guidelines. Many healthcare \nproviders discuss induction if pregnancy continues beyond 41 weeks, though recommendations \nmay vary based on individual circumstances."}, {"q": "Should I still monitor my baby''s movements?\u200b", "a": "Yes. Continue monitoring your baby''s usual movement pattern every day. A noticeable \ndecrease in movement should always be reported immediately."}]'::jsonb, '[{"myth": "Walking long distances will definitely start labor.", "fact": "Gentle walking may help you stay comfortable and can support overall well-being, but \nthere is no strong scientific evidence that walking alone reliably starts labor. Labor begins \nthrough a complex combination of hormonal and biological processes."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    39, 'Small Watermelon', '🍎', 50, 3400.0,
    'Your baby is fully developed and ready for birth.

Many healthy pregnancies continue into Week 41. Although most babies continue doing well, 
your healthcare provider will closely monitor your baby''s movements, heart rate, amniotic fluid, 
and overall well-being. The goal is to ensure both mother and baby remain healthy while 
deciding the safest timing for delivery.', 'Your baby is simply waiting for birth.

Your baby''s organs are fully mature. The brain continues developing, body fat remains stable, 
and the lungs are completely prepared for breathing. Some babies begin losing more of the 
protective vernix coating, and their skin may appear slightly dry after birth if pregnancy 
continues beyond the due date.', 'Your body is waiting for labor to begin.

You may continue experiencing irregular contractions, pelvic pressure, back pain, and cervical 
changes. Some mothers notice stronger nesting instincts, emotional ups and downs, or 
frustration while waiting for labor.', 'Your body continues preparing for labor.

●​ Oxytocin receptors remain highly active. 
●​ Prostaglandins continue softening the cervix. 
●​ Estrogen remains elevated. 
●​ Relaxin maintains pelvic flexibility. 
●​ Prolactin prepares the breasts for breastfeeding after birth.',
    NULL, NULL, NULL, NULL, 'Yes, for most uncomplicated pregnancies unless your healthcare provider advises otherwise. 
Intercourse is generally not recommended after your water has broken because it may 
increase the risk of infection.',
    'Travel 
Stay close to your birth hospital or birthing center. 
Driving 
Avoid driving yourself if contractions begin or if your healthcare provider advises against it. 
Work 
Most mothers are on maternity leave. Prioritize rest and prepare for delivery. 
Skincare 
Continue pregnancy-safe skincare and stay hydrated. 
Hair Dye 
Occasional use remains generally considered low risk. 
Pets 
Ensure someone is available to care for pets during labor and your hospital stay. 
Flying 
Commercial flying is not recommended at this stage.', '🩺 
Appointments 
You will usually have frequent monitoring, often every few days, depending on your healthcare 
provider and local guidelines. 
Your healthcare provider may perform: 
●​ Blood pressure assessment 
●​ Baby''s heart rate monitoring 
●​ Cervical examination (if appropriate) 
●​ Non-Stress Test (NST) 
●​ Biophysical Profile (BPP) 
●​ Ultrasound to assess amniotic fluid 
●​ Fetal movement review 
Scans 
Additional ultrasounds are commonly performed to monitor: 
●​ Amniotic fluid levels 
●​ Placental function 
●​ Baby''s well-being 
●​ Baby''s position 
Tests 
●​ Blood pressure 
●​ Weight 
●​ Urine testing 
●​ NST 
●​ BPP 
●​ Ultrasound assessment 
●​ Cervical assessment (when appropriate) 
Vaccines 
No additional routine pregnancy vaccines are typically scheduled during this week unless 
specifically recommended.', 'PCOS 
Continue close monitoring and follow your individualized delivery plan. 
Thyroid Disorders 
Continue medication until delivery. 
Diabetes 
Your healthcare provider may recommend delivery during this week depending on glucose 
control and fetal well-being. 
Hypertension 
Close monitoring is essential. Report severe headache, blurred vision, upper abdominal pain, 
sudden swelling, or decreased fetal movement immediately. 
Twin Pregnancy 
Very few twin pregnancies continue to Week 41. If applicable, care should be individualized by 
your maternal-fetal medicine team. 
Previous C-section 
Follow your planned cesarean schedule or VBAC management plan. 
Previous Miscarriage 
Continue routine monitoring and report any concerning symptoms immediately. 
IVF Pregnancy 
Continue individualized monitoring and delivery planning with your healthcare provider.', '●​ Stay calm and reassuring. 
●​ Be available at all times. 
●​ Help monitor contractions. 
●​ Drive to appointments if possible. 
●​ Support healthy meals and hydration. 
●​ Be prepared to leave for the hospital immediately if labor begins.',
    '["\u200b Braxton Hicks contractions", "\u200b Pelvic pressure", "\u200b Back pain", "\u200b Difficulty sleeping", "\u200b Frequent urination", "\u200b Mild swelling", "\u200b Fatigue", "\u200b Loose stools", "\u200b Increased vaginal discharge", "\u200b Emotional ups and downs"]'::jsonb, '["\u200b Take prenatal vitamins.", "\u200b Stay hydrated.", "\u200b Eat nutritious meals.", "\u200b Monitor your baby''s movement pattern.", "\u200b Attend all monitoring appointments.", "\u200b Practice breathing exercises.", "\u200b Keep your hospital bag ready.", "\u200b Keep your phone charged.", "\u200b Stay close to your hospital.", "\u200b Rest whenever possible."]'::jsonb, '["\u200b Final hospital checklist", "\u200b Infant feeding supplies", "\u200b Nursing bras", "\u200b Breast pads", "\u200b Newborn diapers", "\u200b Baby wipes", "\u200b Going-home outfit", "\u200b Postpartum recovery supplies", "\u200b Infant thermometer", "\u200b Extra newborn clothing"]'::jsonb, '["\u200b Heavy vaginal bleeding", "\u200b Water breaking", "\u200b Regular painful contractions", "\u200b Persistent severe headache", "\u200b Vision changes", "\u200b Severe abdominal pain", "\u200b Chest pain", "\u200b Difficulty breathing", "\u200b Fever above 38\u00b0C (100.4\u00b0F)", "\u200b Sudden swelling of the face or hands", "\u200b Significant decrease in your baby''s usual movement pattern"]'::jsonb, '[{"q": "Is it safe to still be pregnant at 41 weeks?\u200b", "a": "Yes. Many healthy pregnancies continue into Week 41 with appropriate medical monitoring. \nYour healthcare provider will monitor your baby closely and discuss the safest timing for \ndelivery."}, {"q": "Will I need to be induced?\u200b", "a": "Many healthcare providers recommend discussing or offering labor induction during Week 41 \nbecause the risks associated with continuing pregnancy gradually increase after this point. The \ndecision depends on your health, your baby''s condition, and local clinical guidelines."}, {"q": "Should I continue counting my baby''s movements?\u200b", "a": "Absolutely. Continue monitoring your baby''s usual movement pattern every day. If movements \ndecrease or change significantly, seek medical evaluation immediately."}]'::jsonb, '[{"myth": "Every pregnancy that reaches 41 weeks is dangerous.", "fact": "Many pregnancies remain healthy at 41 weeks with proper monitoring. However, because \ncertain risks gradually increase after the due date, healthcare providers typically recommend \ncloser surveillance and may discuss induction of labor during this period."}]'::jsonb
) ON CONFLICT (week_number) DO UPDATE SET
    fruit_size_name = EXCLUDED.fruit_size_name,
    baby_length_cm = EXCLUDED.baby_length_cm,
    baby_weight_g = EXCLUDED.baby_weight_g,
    overview = EXCLUDED.overview,
    baby_development = EXCLUDED.baby_development,
    mothers_body = EXCLUDED.mothers_body,
    hormones = EXCLUDED.hormones,
    nutrition = EXCLUDED.nutrition,
    exercise = EXCLUDED.exercise,
    sleep = EXCLUDED.sleep,
    mental_health = EXCLUDED.mental_health,
    sex_and_intimacy = EXCLUDED.sex_and_intimacy,
    lifestyle = EXCLUDED.lifestyle,
    medical_care = EXCLUDED.medical_care,
    special_conditions = EXCLUDED.special_conditions,
    partner_tips = EXCLUDED.partner_tips,
    symptoms = EXCLUDED.symptoms,
    checklist = EXCLUDED.checklist,
    shopping = EXCLUDED.shopping,
    red_flags = EXCLUDED.red_flags,
    faq = EXCLUDED.faq,
    myth_vs_fact = EXCLUDED.myth_vs_fact;

