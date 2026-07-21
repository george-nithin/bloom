-- ============================================================================
-- BLOOM APP: YOGA SEED DATA V2
-- Run AFTER yoga_schema_v2.sql
-- Populates: levels, body_focus, goals, poses (70+), routines (40+),
--            routine_poses, symptoms, phase_collections, featured_collections
-- ============================================================================

-- ============================================================================
-- LEVELS
-- ============================================================================
INSERT INTO public.yoga_levels (id, name, description, emoji, sort_order) VALUES
('lvl_beginner',     'Beginner',         'Perfect for those just starting their yoga journey', '🌱', 1),
('lvl_intermediate', 'Intermediate',     'For practitioners with some experience', '🌿', 2),
('lvl_advanced',     'Advanced',         'Challenging poses for experienced yogis', '🦋', 3),
('lvl_pregnancy',    'Pregnancy Safe',   'Gentle and safe during pregnancy', '🤰', 4),
('lvl_period',       'Period Safe',      'Gentle practices during menstruation', '🌸', 5),
('lvl_senior',       'Senior Friendly',  'Low-impact for all ages', '☀️', 6),
('lvl_chair',        'Chair Yoga',       'Seated yoga for accessibility', '🪑', 7),
('lvl_bed',          'Bed Yoga',         'Do it right from your bed', '🛏️', 8)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- BODY FOCUS
-- ============================================================================
INSERT INTO public.yoga_body_focus (id, name, emoji, sort_order) VALUES
('bf_neck',       'Neck',         '🫀', 1),
('bf_shoulders',  'Shoulders',    '💪', 2),
('bf_upper_back', 'Upper Back',   '🔙', 3),
('bf_lower_back', 'Lower Back',   '🔙', 4),
('bf_spine',      'Spine',        '🦴', 5),
('bf_chest',      'Chest',        '❤️', 6),
('bf_core',       'Core',         '⚡', 7),
('bf_abs',        'Abs',          '🔥', 8),
('bf_glutes',     'Glutes',       '🍑', 9),
('bf_hips',       'Hips',         '🌀', 10),
('bf_pelvis',     'Pelvis',       '🔵', 11),
('bf_hamstrings', 'Hamstrings',   '🦵', 12),
('bf_quads',      'Quads',        '🦵', 13),
('bf_calves',     'Calves',       '🦶', 14),
('bf_ankles',     'Ankles',       '🦶', 15),
('bf_feet',       'Feet',         '👣', 16),
('bf_full_body',  'Full Body',    '🧘', 17)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- GOALS
-- ============================================================================
INSERT INTO public.yoga_goals (id, name, description, emoji, category, sort_order) VALUES
('goal_cramps',      'Reduce Cramps',      'Relieve menstrual cramping and pelvic pain', '🩸', 'wellness', 1),
('goal_pms',         'Reduce PMS',         'Ease premenstrual symptoms', '💊', 'wellness', 2),
('goal_sleep',       'Sleep Better',       'Improve sleep quality and duration', '🌙', 'wellness', 3),
('goal_stress',      'Reduce Stress',      'Lower cortisol and calm the nervous system', '😌', 'mindfulness', 4),
('goal_posture',     'Improve Posture',    'Align spine and strengthen supporting muscles', '🏛️', 'fitness', 5),
('goal_flexibility', 'Improve Flexibility','Increase range of motion and suppleness', '🤸', 'fitness', 6),
('goal_weightloss',  'Lose Weight',        'Support healthy weight management', '⚖️', 'fitness', 7),
('goal_calories',    'Burn Calories',      'Increase metabolic rate through movement', '🔥', 'fitness', 8),
('goal_tone',        'Tone Body',          'Strengthen and sculpt muscles', '💎', 'fitness', 9),
('goal_strength',    'Strength',           'Build functional muscle strength', '💪', 'fitness', 10),
('goal_core',        'Core',               'Strengthen abdominal and back muscles', '⚡', 'fitness', 11),
('goal_balance',     'Balance',            'Improve stability and body awareness', '🎯', 'fitness', 12),
('goal_mobility',    'Mobility',           'Enhance joint health and movement quality', '🌀', 'fitness', 13),
('goal_hormones',    'Hormone Balance',    'Support endocrine health through movement', '🌸', 'wellness', 14),
('goal_pelvic',      'Pelvic Floor',       'Strengthen and restore pelvic floor muscles', '💗', 'wellness', 15),
('goal_fertility',   'Boost Fertility',    'Support reproductive health', '🌱', 'wellness', 16),
('goal_energy',      'Morning Energy',     'Wake up the body and boost vitality', '☀️', 'wellness', 17),
('goal_calm',        'Calm Mind',          'Find inner peace and mental clarity', '🧘', 'mindfulness', 18),
('goal_anxiety',     'Reduce Anxiety',     'Soothe the nervous system and ease worry', '🌊', 'mindfulness', 19),
('goal_mood',        'Boost Mood',         'Uplift spirits and emotional wellbeing', '🌈', 'mindfulness', 20),
('goal_digestion',   'Better Digestion',   'Stimulate digestive organs and reduce bloating', '🍃', 'wellness', 21)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- YOGA POSES (70+ poses)
-- ============================================================================
INSERT INTO public.yoga_poses (id, name, sanskrit, emoji, difficulty, duration_seconds, category,
    body_focus, best_phase, benefits, avoid_if, steps, breathing, tips, modification,
    is_pregnancy_safe, is_period_safe) VALUES

-- ── RELAXATION / RESTORATIVE ──────────────────────────────────────────────────
('pose_001', 'Child''s Pose', 'Balasana', '🙏', 'Beginner', 60, 'Relaxation',
 '["Hips","Back","Spine"]', '["Period","Luteal"]',
 '["Relieves cramps","Calms nervous system","Reduces stress","Gently stretches hips"]',
 '["Knee injury","Ankle issues"]',
 '["Kneel and sit back on heels","Separate knees hip-width","Fold torso forward","Extend arms forward or alongside body","Rest forehead on mat","Breathe deeply into back body"]',
 'Slow deep belly breathing', 'Place a bolster under your chest for support', 'Place a pillow under chest or between thighs', TRUE, TRUE),

('pose_002', 'Butterfly Pose', 'Baddha Konasana', '🦋', 'Beginner', 90, 'Hip Opening',
 '["Hips","Pelvis","Groin"]', '["Period","Luteal","Follicular"]',
 '["Opens hips","Relieves pelvic tension","Improves circulation","Reduces cramps"]',
 '["Groin injury","Knee injury"]',
 '["Sit tall on floor","Bring soles of feet together","Let knees fall open like wings","Hold ankles or feet","Inhale to lengthen spine","Exhale to fold forward gently"]',
 'Slow diaphragmatic breathing', 'Sit on a folded blanket to lift hips', 'Place yoga blocks under knees for support', TRUE, TRUE),

('pose_003', 'Happy Baby', 'Ananda Balasana', '👶', 'Beginner', 60, 'Relaxation',
 '["Hips","Lower Back","Spine","Groin"]', '["Period","Luteal"]',
 '["Releases lower back","Stretches inner groin","Calms the mind","Relieves fatigue"]',
 '["Pregnancy (late stages)","Knee injury"]',
 '["Lie on back","Exhale, bend knees to belly","Inhale, grip outer feet","Open knees wider than torso","Draw knees toward armpits","Rock gently side to side"]',
 'Natural easy breathing', 'Rock gently to massage the spine', 'Hold shins instead of feet if needed', FALSE, TRUE),

('pose_004', 'Supine Twist', 'Supta Matsyendrasana', '🔄', 'Beginner', 60, 'Relaxation',
 '["Spine","Lower Back","Hips","Chest"]', '["Period","Luteal","Follicular"]',
 '["Relieves back tension","Detoxifies organs","Improves spinal mobility","Eases digestion"]',
 '["Pregnancy","Hip injury","Spinal injury"]',
 '["Lie flat on back","Hug right knee to chest","Drop knee across body to left","Extend right arm wide","Look right if comfortable","Hold 1 minute each side"]',
 'Inhale to lengthen, exhale to deepen twist', 'Keep both shoulders grounded', 'Place a pillow under bent knee', FALSE, TRUE),

('pose_005', 'Knees to Chest', 'Apanasana', '🤗', 'Beginner', 60, 'Relaxation',
 '["Lower Back","Hips","Abdomen"]', '["Period","Luteal"]',
 '["Relieves lower back pain","Massages digestive organs","Reduces bloating","Calms nervous system"]',
 '["Knee injury"]',
 '["Lie on your back","Exhale, draw both knees to chest","Wrap arms around shins","Tuck chin slightly","Rock gently side to side","Breathe deeply"]',
 'Exhale to draw knees in, inhale to release slightly', 'Add a gentle rocking motion to massage low back', 'Hold one knee at a time if both is too intense', TRUE, TRUE),

('pose_006', 'Legs Up The Wall', 'Viparita Karani', '🦵', 'Beginner', 300, 'Restorative',
 '["Legs","Lower Back","Hips"]', '["Period","Luteal"]',
 '["Reduces fatigue","Calms anxiety","Improves circulation","Relieves swollen legs"]',
 '["Glaucoma","Serious eye conditions"]',
 '["Sit beside wall sideways","Swing legs up as you lie back","Scoot hips close to wall","Arms rest by sides","Close eyes and breathe","Stay 5-15 minutes"]',
 'Natural relaxed breathing', 'Slide a folded blanket under hips for elevation', 'Move hips slightly away from wall if hamstrings are tight', TRUE, TRUE),

('pose_007', 'Savasana', 'Savasana', '💤', 'Beginner', 300, 'Restorative',
 '["Full Body"]', '["Period","Luteal","Follicular","Ovulation"]',
 '["Deep relaxation","Reduces stress","Integrates practice","Lowers blood pressure"]',
 '[]',
 '["Lie flat on back","Let feet fall open naturally","Arms rest beside body, palms up","Close eyes","Completely release all effort","Stay 5-10 minutes"]',
 'Natural, uncontrolled breathing', 'Cover with a blanket for warmth and comfort', 'Place pillow under knees if lower back is sensitive', TRUE, TRUE),

-- ── STANDING POSES ───────────────────────────────────────────────────────────
('pose_008', 'Mountain Pose', 'Tadasana', '🏔️', 'Beginner', 60, 'Standing',
 '["Full Body","Spine","Core"]', '["Follicular","Ovulation"]',
 '["Improves posture","Builds body awareness","Strengthens thighs and ankles","Grounds the mind"]',
 '[]',
 '["Stand with feet together or hip-width","Root all four corners of feet","Lengthen spine tall","Relax shoulders away from ears","Arms at sides, palms forward","Gaze soft ahead"]',
 'Steady, even breathing', 'Imagine a string pulling the crown of your head up', 'Stand with back against wall to check alignment', TRUE, TRUE),

('pose_009', 'Cat-Cow Stretch', 'Marjaryasana-Bitilasana', '🐱', 'Beginner', 90, 'Spine Mobilization',
 '["Spine","Core","Neck","Back"]', '["Period","Follicular","Ovulation","Luteal"]',
 '["Warms up spine","Relieves back tension","Massages organs","Improves posture"]',
 '["Wrist injury","Neck injury"]',
 '["Start on hands and knees (tabletop)","Stack wrists under shoulders, knees under hips","Inhale: drop belly, lift chest and tailbone (Cow)","Exhale: round spine to ceiling, tuck chin (Cat)","Flow between for 8-10 breaths"]',
 'Inhale for Cow, exhale for Cat', 'Move slowly and mindfully', 'Use fists or forearms if wrists are sensitive', TRUE, TRUE),

('pose_010', 'Cobra Pose', 'Bhujangasana', '🐍', 'Beginner', 30, 'Backbend',
 '["Chest","Spine","Upper Back","Abs"]', '["Follicular","Ovulation"]',
 '["Strengthens spine","Opens chest","Improves posture","Stimulates organs"]',
 '["Pregnancy","Back injury","Carpal tunnel"]',
 '["Lie face down, legs extended","Place hands under shoulders","Hug elbows to sides","Inhale, press up and lift chest","Keep pelvis grounded","Gaze forward or slightly up"]',
 'Inhale to rise, exhale to lower', 'Keep elbows slightly bent if back is sensitive', 'Sphinx Pose is a gentler alternative', FALSE, FALSE),

('pose_011', 'Downward Facing Dog', 'Adho Mukha Svanasana', '🐕', 'Beginner', 60, 'Standing',
 '["Hamstrings","Calves","Shoulders","Back","Core"]', '["Follicular","Ovulation"]',
 '["Full body stretch","Strengthens arms and legs","Calms the brain","Energizes the body"]',
 '["Carpal tunnel","High blood pressure","Late pregnancy"]',
 '["Start in tabletop","Tuck toes, lift hips up and back","Form an inverted V","Press hands firmly into mat","Lengthen spine, bend knees if needed","Pedal feet to stretch calves"]',
 'Exhale to deepen the pose', 'Bend knees generously if hamstrings are tight', 'Use yoga blocks under hands to reduce wrist pressure', FALSE, FALSE),

('pose_012', 'Triangle Pose', 'Trikonasana', '🔺', 'Beginner', 45, 'Standing',
 '["Hips","Hamstrings","Spine","Chest","Shoulders"]', '["Follicular","Ovulation"]',
 '["Stretches legs and torso","Opens chest","Improves balance","Relieves stress"]',
 '["Low blood pressure","Neck injury (don''t look up)","Diarrhea"]',
 '["Stand wide, front foot forward","Front foot at 90°, back foot at 45°","Extend arms wide at shoulder height","Hinge at hip over front leg","Reach front hand toward shin or block","Top arm reaches to ceiling"]',
 'Steady even breathing', 'Use a block under the lower hand for support', 'Gaze down if neck is sensitive', FALSE, TRUE),

('pose_013', 'High Lunge', 'Alanasana', '🏃', 'Beginner', 45, 'Standing',
 '["Hips","Quads","Core","Shoulders"]', '["Follicular","Ovulation"]',
 '["Strengthens legs","Stretches hip flexors","Builds stamina","Improves balance"]',
 '["Knee injury","High blood pressure"]',
 '["Step right foot forward from downward dog","Lower back knee hovering off floor","Stack front knee over ankle","Lift arms overhead, biceps by ears","Lengthen spine, draw in core","Hold and breathe, switch sides"]',
 'Inhale to lengthen, exhale to deepen', 'Keep front knee tracking over second toe', 'Lower back knee to the mat for support', FALSE, TRUE),

('pose_014', 'Bridge Pose', 'Setu Bandha Sarvangasana', '🌉', 'Beginner', 60, 'Backbend',
 '["Glutes","Lower Back","Hips","Chest","Spine"]', '["Follicular","Ovulation","Luteal"]',
 '["Strengthens glutes and legs","Opens chest","Reduces back pain","Calms nervous system"]',
 '["Neck injury","Pregnancy (later stages)"]',
 '["Lie on back, bend knees","Feet flat, hip-width apart","Arms alongside body, palms down","Inhale, press feet and lift hips","Clasp hands under back if desired","Hold and breathe, lower on exhale"]',
 'Inhale to lift, exhale to lower', 'Press down through all four corners of each foot', 'Use a block under sacrum for supported bridge', FALSE, TRUE),

('pose_015', 'Standing Forward Fold', 'Uttanasana', '🙇', 'Beginner', 60, 'Forward Fold',
 '["Hamstrings","Lower Back","Calves","Hips"]', '["Follicular","Luteal","Period"]',
 '["Calms the brain","Relieves stress","Stretches hamstrings","Eases headaches"]',
 '["Low blood pressure","Back injury"]',
 '["Stand in mountain pose","Exhale, hinge at hips","Fold torso over legs","Let head hang heavy","Bend knees generously if needed","Grab elbows or let arms dangle"]',
 'Exhale to deepen, inhale to rise', 'Bend knees to protect lower back', 'Place hands on blocks if floor is far', TRUE, TRUE),

-- ── WARRIOR SERIES ───────────────────────────────────────────────────────────
('pose_016', 'Warrior I', 'Virabhadrasana I', '⚔️', 'Beginner', 45, 'Standing',
 '["Legs","Hips","Core","Shoulders","Chest"]', '["Follicular","Ovulation"]',
 '["Builds strength","Stretches hip flexors","Improves focus","Energizes the body"]',
 '["High blood pressure","Shoulder injury","Hip issues"]',
 '["Stand in mountain, step right foot back","Front knee bent at 90°","Square hips toward front","Arms rise overhead","Biceps frame face, shoulders relax","Hold 5 breaths, switch sides"]',
 'Steady warrior breathing', 'Ensure front knee doesn''t pass ankle', 'Shorten stance if hips are tight', FALSE, FALSE),

('pose_017', 'Warrior II', 'Virabhadrasana II', '🗡️', 'Beginner', 45, 'Standing',
 '["Legs","Hips","Shoulders","Core"]', '["Follicular","Ovulation"]',
 '["Strengthens thighs","Stretches groin","Improves stamina","Builds confidence"]',
 '["Diarrhea","High blood pressure","Neck issues"]',
 '["Stand wide, front foot forward","Front knee at 90°, back foot parallel to mat edge","Arms extend wide like wings","Gaze over front fingertips","Spine upright, not leaning forward","Hold 5-8 breaths, switch sides"]',
 'Long steady breaths', 'Keep torso directly over hips, not leaning forward', 'Reduce stance width if hips or knees feel strained', FALSE, TRUE),

('pose_018', 'Warrior III', 'Virabhadrasana III', '🦅', 'Intermediate', 30, 'Balancing',
 '["Core","Glutes","Hamstrings","Shoulders"]', '["Ovulation","Follicular"]',
 '["Strengthens core and legs","Improves balance","Builds focus","Tones back body"]',
 '["High blood pressure"]',
 '["Stand in mountain pose","Shift weight onto left foot","Hinge forward, lifting right leg","Arms extend forward parallel to floor","Body forms a T-shape","Gaze down, hold 5 breaths"]',
 'Exhale to stabilize, inhale to lift slightly', 'Use a block or wall for balance support', 'Keep lifted leg active, flex that foot', FALSE, FALSE),

('pose_019', 'Reverse Warrior', 'Viparita Virabhadrasana', '🔄', 'Beginner', 45, 'Standing',
 '["Side Body","Hips","Legs","Chest"]', '["Follicular","Ovulation"]',
 '["Stretches side body","Strengthens legs","Opens chest","Energizes and uplifts"]',
 '["High blood pressure"]',
 '["From Warrior II, flip front palm up","Slide back hand down back leg","Arch torso back, reach front arm up and back","Keep front knee bent and stable","Side bend feel in front ribs","Hold and breathe"]',
 'Inhale to open, exhale to deepen', 'Keep the front knee bent and tracking over ankle', 'Rest back hand on thigh instead of sliding down shin', FALSE, TRUE),

-- ── BALANCE POSES ────────────────────────────────────────────────────────────
('pose_020', 'Tree Pose', 'Vrksasana', '🌳', 'Beginner', 60, 'Balancing',
 '["Ankles","Core","Hips","Inner Thighs"]', '["Follicular","Ovulation"]',
 '["Improves balance","Strengthens ankles","Builds focus","Calms the mind"]',
 '["High blood pressure (arms at chest)","Hip injury"]',
 '["Stand tall on right foot","Place left sole on inner right thigh or calf (never knee)","Press foot and thigh together","Bring hands to prayer or raise overhead","Find a focal point (drishti)","Hold 30-60 seconds, switch sides"]',
 'Steady even breathing', 'Start with foot on ankle or calf', 'Touch a wall for balance support', TRUE, TRUE),

('pose_021', 'Chair Pose', 'Utkatasana', '💺', 'Beginner', 45, 'Standing',
 '["Quads","Glutes","Core","Shoulders"]', '["Follicular","Ovulation"]',
 '["Strengthens thighs","Tones core","Builds heat","Improves posture"]',
 '["Low blood pressure","Knee injury","Insomnia"]',
 '["Stand in mountain pose","Exhale bend knees as if sitting in a chair","Weight in heels","Reach arms overhead or at chest","Spine long, chest proud","Hold for 5-10 breaths"]',
 'Hold breath steady through the burn', 'Ensure knees don''t go past toes', 'Rest hands on thighs for reduced intensity', FALSE, FALSE),

('pose_022', 'Eagle Pose', 'Garudasana', '🦅', 'Intermediate', 45, 'Balancing',
 '["Shoulders","Upper Back","Hips","Thighs"]', '["Follicular","Ovulation"]',
 '["Improves balance","Releases shoulder tension","Strengthens legs","Increases focus"]',
 '["Knee injury","Ankle injury"]',
 '["Stand on right foot","Cross left thigh over right","Try to hook left foot behind right calf","Cross right arm under left at elbows","Wrap forearms and press palms together","Lift elbows, sink hips low"]',
 'Breathe into the back body', 'Cross just the thighs if arms or feet are hard', 'Use a chair for balance support', FALSE, FALSE),

('pose_023', 'Half Moon Pose', 'Ardha Chandrasana', '🌙', 'Intermediate', 30, 'Balancing',
 '["Core","Hips","Hamstrings","Glutes","Shoulders"]', '["Ovulation"]',
 '["Improves balance","Strengthens core","Opens hips","Lengthens spine"]',
 '["Low blood pressure","Headache"]',
 '["From Triangle pose on right","Bend front knee slightly","Shift weight onto right foot","Right hand to block or floor","Lift left leg parallel to floor","Stack hips, reach left arm to ceiling"]',
 'Steady open breathing', 'Use a block under the bottom hand', 'Practice near a wall for support', FALSE, FALSE),

('pose_024', 'Dancer Pose', 'Natarajasana', '💃', 'Intermediate', 30, 'Balancing',
 '["Shoulders","Chest","Hips","Quads","Spine"]', '["Ovulation","Follicular"]',
 '["Opens chest","Stretches hip flexors","Improves balance","Builds grace and focus"]',
 '["Low blood pressure","Ankle injury"]',
 '["Stand on left foot","Bend right knee, hold inner right foot","Extend left arm forward","Hinge forward, kick foot back and up","Open chest as you lift","Gaze forward, hold 5 breaths"]',
 'Inhale to lift, exhale to open', 'Use a wall or strap around ankle for support', 'Keep the kicking leg bent and hip-width-level', FALSE, FALSE),

-- ── HIP OPENERS ──────────────────────────────────────────────────────────────
('pose_025', 'Pigeon Pose', 'Eka Pada Rajakapotasana', '🕊️', 'Intermediate', 90, 'Hip Opening',
 '["Hips","Hip Flexors","Glutes","Groin"]', '["Follicular","Luteal"]',
 '["Deep hip release","Stretches hip flexors","Reduces sciatic pain","Releases stored emotion"]',
 '["Knee injury","Ankle injury","Sacral issues"]',
 '["From downward dog, bring right knee to right wrist","Extend left leg back","Square hips toward front","Walk hands forward, fold over front shin","Hold 1-2 minutes each side"]',
 'Slow long exhales into the pose', 'Place a blanket or block under the front hip', 'Use Reclined Pigeon if this is too intense', FALSE, FALSE),

('pose_026', 'Lizard Pose', 'Utthan Pristhasana', '🦎', 'Intermediate', 60, 'Hip Opening',
 '["Hips","Hip Flexors","Groin","Hamstrings"]', '["Follicular","Ovulation"]',
 '["Deep hip flexor stretch","Opens inner groin","Prepares for advanced poses","Releases tension"]',
 '["Knee injury","Groin injury"]',
 '["From downward dog, step right foot to outside of right hand","Lower left knee to mat","Walk right foot further right if possible","Option to lower onto forearms","Press hips toward floor","Hold 1 min each side"]',
 'Exhale into the depth of the stretch', 'Keep back knee on mat to reduce intensity', 'Forearms on blocks if floor is too far', FALSE, FALSE),

('pose_027', 'Low Lunge', 'Anjaneyasana', '🧎', 'Beginner', 60, 'Hip Opening',
 '["Hip Flexors","Quads","Hamstrings","Spine"]', '["Follicular","Ovulation","Luteal"]',
 '["Stretches hip flexors","Strengthens legs","Opens chest","Relieves back pain"]',
 '["Knee injury"]',
 '["Step right foot forward between hands","Lower left knee to mat","Pad the knee if needed","Rise upright, hands on front thigh","Option: raise arms overhead","Sink hips forward and down","Hold and breathe, switch sides"]',
 'Inhale to lengthen, exhale to sink deeper', 'Keep front knee directly over ankle', 'Place a folded blanket under the back knee', TRUE, TRUE),

('pose_028', 'Garland Pose', 'Malasana', '💍', 'Beginner', 60, 'Hip Opening',
 '["Hips","Ankles","Inner Thighs","Lower Back"]', '["Period","Luteal","Follicular"]',
 '["Opens hips","Stretches ankles","Improves digestion","Reduces pelvic tension"]',
 '["Knee injury","Ankle injury"]',
 '["Stand with feet wider than hip-width","Turn toes out slightly","Bend knees and squat down","Bring elbows to inner knees","Press palms together in prayer","Lengthen spine tall"]',
 'Breathe into the hips and pelvic floor', 'Place a rolled blanket under heels if they lift', 'Use a chair for support in early stages', FALSE, TRUE),

('pose_029', 'Fire Log Pose', 'Agnistambhasana', '🪵', 'Intermediate', 90, 'Hip Opening',
 '["Hips","Outer Hips","Glutes","Groin"]', '["Period","Luteal"]',
 '["Deep outer hip release","Stretches glutes","Calms the mind","Releases sciatic tension"]',
 '["Knee injury","Ankle injury","Tight hips"]',
 '["Sit on floor, flex both feet strongly","Stack right shin on top of left","Both shins parallel, feet flexed","Inhale to lengthen spine","Exhale fold forward over legs","Hold 1-2 minutes each side"]',
 'Long slow exhales as you fold', 'Sit on a blanket to lift hips', 'Keep a bent knee if full pose is too intense', FALSE, FALSE),

('pose_030', 'Frog Pose', 'Mandukasana', '🐸', 'Intermediate', 90, 'Hip Opening',
 '["Inner Thighs","Hips","Groin"]', '["Follicular","Ovulation"]',
 '["Deep inner thigh stretch","Opens hips widely","Releases tension","Prepares for splits"]',
 '["Knee injury","Hip injury"]',
 '["Start on all fours","Walk knees out wide, keep them bent 90°","Flex feet, inner edges on floor","Lower to forearms if possible","Keep hips in line with knees","Hold 1-3 minutes"]',
 'Deep diaphragmatic breathing', 'Pad knees with a blanket', 'Keep hips higher by staying on hands if too intense', FALSE, FALSE),

-- ── CORE AND STRENGTHENING ────────────────────────────────────────────────────
('pose_031', 'Plank Pose', 'Kumbhakasana', '📐', 'Beginner', 30, 'Core',
 '["Core","Shoulders","Arms","Glutes"]', '["Follicular","Ovulation"]',
 '["Strengthens core","Tones arms","Improves posture","Builds total body strength"]',
 '["Carpal tunnel","Wrist injury","Pregnancy (later stages)"]',
 '["From downward dog, shift forward","Stack shoulders over wrists","Body forms one straight line","Engage core strongly","Press floor away with hands","Hold 30-60 seconds"]',
 'Hold breath steady', 'Keep hips in line with shoulders (not sagging or lifting)', 'Drop to knees for a modified plank', FALSE, FALSE),

('pose_032', 'Boat Pose', 'Navasana', '🚣', 'Intermediate', 30, 'Core',
 '["Abs","Hip Flexors","Spine"]', '["Follicular","Ovulation"]',
 '["Strengthens core deeply","Tones abs","Improves balance","Stimulates digestion"]',
 '["Pregnancy","Menstruation (intense)","Low blood pressure","Neck injury"]',
 '["Sit on floor, knees bent","Lean back slightly, lift feet","Shins parallel to floor (or straighten legs)","Extend arms forward parallel to floor","Core engaged, spine long","Hold 5-10 breaths"]',
 'Hold exhale at the peak', 'Keep knees bent if hamstrings are tight', 'Support behind thighs with hands if needed', FALSE, FALSE),

('pose_033', 'Side Plank', 'Vasisthasana', '⚖️', 'Intermediate', 30, 'Core',
 '["Obliques","Core","Shoulders","Wrists"]', '["Follicular","Ovulation"]',
 '["Strengthens obliques","Tones arms","Improves balance","Builds lateral stability"]',
 '["Wrist injury","Shoulder injury"]',
 '["From plank, shift weight to right hand","Stack feet or stagger them","Raise left arm to ceiling","Body in one diagonal line","Hold 20-30 seconds each side"]',
 'Steady holding breath', 'Drop the bottom knee to the floor', 'Place bottom hand on a block if wrists hurt', FALSE, FALSE),

('pose_034', 'Crow Pose', 'Bakasana', '🦅', 'Advanced', 20, 'Arm Balance',
 '["Core","Arms","Wrists","Inner Thighs"]', '["Ovulation"]',
 '["Builds arm strength","Improves balance","Boosts confidence","Develops focus"]',
 '["Wrist injury","Carpal tunnel","Pregnancy"]',
 '["Squat with feet together","Place hands shoulder-width on floor","Bend elbows","Lift hips, place knees onto back of upper arms","Lean forward, look ahead","Lift one foot, then both"]',
 'Hold breath to engage and balance', 'Practice with a block under forehead for safety', 'Master plank and high crescent before attempting', FALSE, FALSE),

-- ── BACKBENDS ────────────────────────────────────────────────────────────────
('pose_035', 'Upward Facing Dog', 'Urdhva Mukha Svanasana', '🐕', 'Beginner', 30, 'Backbend',
 '["Chest","Spine","Abs","Arms"]', '["Follicular","Ovulation"]',
 '["Opens chest","Strengthens spine","Energizes body","Improves posture"]',
 '["Back injury","Carpal tunnel","Pregnancy"]',
 '["Lie face down, hands by lower ribs","Press up, straightening arms fully","Lift thighs off floor, only hands and tops of feet touch","Roll shoulders back and down","Open chest to ceiling"]',
 'Inhale to rise', 'Keep shoulders away from ears', 'Cobra is a gentler alternative', FALSE, FALSE),

('pose_036', 'Camel Pose', 'Ustrasana', '🐪', 'Intermediate', 30, 'Backbend',
 '["Chest","Spine","Quads","Hip Flexors","Abs"]', '["Follicular","Ovulation"]',
 '["Deep chest opening","Stretches front body","Energizes nervous system","Improves posture"]',
 '["High blood pressure","Migraine","Low back injury","Neck injury"]',
 '["Kneel with knees hip-width","Press shins into floor","Inhale, reach hands to heels","Lift chest up and back","Let head follow naturally (don''t force it back)","Hold 5 breaths"]',
 'Inhale to open chest fully', 'Tuck toes under to make heels more accessible', 'Place hands on lower back instead of reaching to heels', FALSE, FALSE),

('pose_037', 'Bow Pose', 'Dhanurasana', '🏹', 'Intermediate', 30, 'Backbend',
 '["Spine","Chest","Abs","Hip Flexors","Quads"]', '["Follicular","Ovulation"]',
 '["Stretches entire front body","Strengthens back","Opens chest","Stimulates digestion"]',
 '["Pregnancy","Back injury","Neck injury","High blood pressure","Menstruation"]',
 '["Lie face down","Bend knees, bring heels toward glutes","Reach back and grasp ankles","Inhale, kick feet up and back","Lift chest and thighs off floor","Rock forward and back gently"]',
 'Inhale to deepen the backbend', 'Grab one leg at a time as a warm-up', 'Half Bow with one leg works as a prep', FALSE, FALSE),

('pose_038', 'Sphinx Pose', 'Salamba Bhujangasana', '🦁', 'Beginner', 60, 'Backbend',
 '["Lower Back","Spine","Chest","Abs"]', '["Follicular","Luteal"]',
 '["Gentle backbend","Strengthens lower back","Opens chest","Stimulates abdominal organs"]',
 '["Back injury","Pregnancy"]',
 '["Lie face down, legs extended","Bring elbows under shoulders","Forearms flat on floor","Press forearms down, lift chest","Gently engage lower back","Gaze softly ahead"]',
 'Inhale to lift, breathe in the pose', 'This is a gentler alternative to Cobra', 'Let the belly be soft and breathe into it', FALSE, TRUE),

-- ── SEATED POSES ─────────────────────────────────────────────────────────────
('pose_039', 'Seated Forward Fold', 'Paschimottanasana', '🙇', 'Beginner', 60, 'Forward Fold',
 '["Hamstrings","Lower Back","Spine","Calves"]', '["Period","Luteal","Follicular"]',
 '["Stretches hamstrings","Calms nervous system","Improves digestion","Reduces anxiety"]',
 '["Back injury","Asthma","Diarrhea"]',
 '["Sit with legs extended","Flex feet, sit tall","Inhale, lengthen spine","Exhale, hinge at hips and fold forward","Reach for shins, ankles or feet","Hold and breathe deeply"]',
 'Exhale to deepen the fold', 'Bend knees generously to protect back', 'Use a strap around feet if you can''t reach', TRUE, TRUE),

('pose_040', 'Seated Twist', 'Ardha Matsyendrasana', '🌀', 'Beginner', 60, 'Twist',
 '["Spine","Lower Back","Hips","Shoulders"]', '["Follicular","Ovulation","Luteal"]',
 '["Detoxifies organs","Improves spinal mobility","Relieves back pain","Stimulates digestion"]',
 '["Pregnancy","Back injury","Disc issues"]',
 '["Sit with legs extended","Bend right knee, place right foot outside left thigh","Left leg extended or bent","Inhale, lengthen spine","Exhale, twist right, left elbow outside right knee","Gaze over right shoulder"]',
 'Inhale to grow tall, exhale to twist deeper', 'Sit on a blanket to help tilt pelvis forward', 'Keep the long leg straight for less intensity', FALSE, TRUE),

('pose_041', 'Easy Pose', 'Sukhasana', '😌', 'Beginner', 120, 'Seated',
 '["Hips","Spine","Core"]', '["Period","Luteal","Follicular","Ovulation"]',
 '["Grounds the mind","Opens hips","Good for meditation","Calms nervous system"]',
 '["Knee injury"]',
 '["Sit cross-legged comfortably","Sit on edge of folded blanket","Lengthen spine upright","Rest hands on knees","Close eyes or soften gaze","Breathe naturally"]',
 'Natural, easy breathing', 'Sit on a folded blanket to tilt pelvis forward', 'Use a cushion or meditation bench for comfort', TRUE, TRUE),

('pose_042', 'Staff Pose', 'Dandasana', '📏', 'Beginner', 60, 'Seated',
 '["Spine","Core","Hamstrings","Shoulders"]', '["Follicular","Ovulation"]',
 '["Improves posture","Strengthens back","Stretches hamstrings","Builds body awareness"]',
 '["Lower back injury"]',
 '["Sit with legs extended straight","Press thighs into floor","Flex feet, draw toes back","Sit tall on sitting bones","Place hands beside hips","Lengthen spine upward"]',
 'Steady even breathing', 'Sit on a blanket to help tilt pelvis forward', 'Slightly bend knees if hamstrings are very tight', TRUE, TRUE),

('pose_043', 'Wide-Seated Forward Fold', 'Upavistha Konasana', '📐', 'Intermediate', 90, 'Forward Fold',
 '["Inner Thighs","Hamstrings","Spine","Groin"]', '["Period","Follicular","Luteal"]',
 '["Deep inner thigh stretch","Calms nervous system","Stimulates ovaries","Relieves fatigue"]',
 '["Groin injury","Hamstring injury"]',
 '["Sit with legs spread wide","Flex both feet","Inhale, lengthen spine","Exhale, walk hands forward between legs","Keep spine long as you fold","Hold 1-2 minutes"]',
 'Exhale to fold deeper', 'Sit on a blanket for better hip alignment', 'Bend knees slightly if hamstrings are tight', FALSE, TRUE),

('pose_044', 'Reclined Butterfly', 'Supta Baddha Konasana', '🦋', 'Beginner', 180, 'Restorative',
 '["Hips","Groin","Inner Thighs","Lower Back"]', '["Period","Luteal"]',
 '["Deeply restorative","Opens hips","Relaxes nervous system","Reduces menstrual discomfort"]',
 '["Groin injury"]',
 '["Lie on back","Bring soles of feet together","Let knees fall open","Arms rest beside body","Close eyes","Stay for 3-5 minutes"]',
 'Natural, slow breathing', 'Place bolster or folded blanket under back and head', 'Place blocks or pillows under knees for support', TRUE, TRUE),

-- ── INVERSIONS (gentle) ───────────────────────────────────────────────────────
('pose_045', 'Supported Fish', 'Matsyasana', '🐟', 'Beginner', 60, 'Restorative',
 '["Chest","Throat","Spine","Upper Back"]', '["Period","Luteal","Follicular"]',
 '["Opens chest and lungs","Stretches throat","Counteracts forward posture","Calms anxiety"]',
 '["Neck injury","Migraine","Low blood pressure","Pregnancy"]',
 '["Place a block or bolster between shoulder blades","Lie back over it","Head rests back or on another support","Arms rest beside body","Allow chest to open fully","Close eyes and breathe"]',
 'Let the chest rise naturally with each inhale', 'Use a bolster for a more restorative version', 'If the throat feels compressed, lower the support', FALSE, TRUE),

('pose_046', 'Puppy Pose', 'Uttana Shishosana', '🐶', 'Beginner', 60, 'Shoulder Opener',
 '["Shoulders","Upper Back","Spine","Arms"]', '["Period","Luteal","Follicular"]',
 '["Melts shoulder tension","Stretches upper back","Calms the mind","Opens chest"]',
 '["Knee injury","Shoulder injury"]',
 '["Start in tabletop position","Walk hands forward, hips stay over knees","Let chest melt toward floor","Forehead rests on mat","Arms extended long","Breathe into upper back"]',
 'Let breath guide the chest lower', 'Place a folded blanket under chest or forehead', 'Keep hands active to protect shoulders', TRUE, TRUE),

('pose_047', 'Thread the Needle', 'Parsva Balasana', '🧵', 'Beginner', 60, 'Twist',
 '["Shoulders","Upper Back","Neck","Spine"]', '["Period","Luteal","Follicular"]',
 '["Releases shoulder tension","Gentle spinal twist","Relieves neck stiffness","Calms nervous system"]',
 '["Shoulder injury","Neck injury"]',
 '["Start in tabletop","Inhale, raise right arm to ceiling","Exhale, slide right arm under body, palm up","Rest right shoulder and ear on floor","Left arm extends forward or holds support","Hold 1 min each side"]',
 'Exhale to deepen the twist', 'Place a blanket under the shoulder for cushioning', 'Keep bottom arm active if shoulder is sensitive', TRUE, TRUE),

-- ── PRANAYAMA / BREATHWORK ───────────────────────────────────────────────────
('pose_048', 'Alternate Nostril Breathing', 'Nadi Shodhana', '👃', 'Beginner', 300, 'Breathwork',
 '["Full Body"]', '["Period","Luteal","Follicular","Ovulation"]',
 '["Balances nervous system","Reduces anxiety","Improves focus","Harmonizes hormones"]',
 '["Nasal congestion (use Samasvritti instead)"]',
 '["Sit comfortably upright","Fold index and middle finger of right hand","Inhale through left nostril (close right with thumb)","Close both nostrils briefly","Exhale through right nostril (close left with ring finger)","Inhale through right","Close both, exhale through left","This completes one cycle, repeat 5-10 rounds"]',
 'Even breath in and out through each nostril', 'Keep the pace slow and steady', 'Skip breath retention if you''re new to pranayama', TRUE, TRUE),

('pose_049', 'Box Breathing', 'Samasvritti', '📦', 'Beginner', 240, 'Breathwork',
 '["Full Body"]', '["Period","Luteal","Follicular","Ovulation"]',
 '["Regulates nervous system","Reduces stress","Improves focus","Lowers cortisol"]',
 '[]',
 '["Sit or lie comfortably","Exhale fully through mouth","Inhale through nose for 4 counts","Hold breath for 4 counts","Exhale through mouth for 4 counts","Hold empty for 4 counts","Repeat 4-8 rounds"]',
 'Even count in all four phases', 'Visualize a box as you breathe', 'Reduce count to 3 if 4 feels too long', TRUE, TRUE),

('pose_050', '4-7-8 Breathing', 'Relaxing Breath', '😮‍💨', 'Beginner', 180, 'Breathwork',
 '["Full Body"]', '["Luteal","Period"]',
 '["Induces relaxation","Helps with sleep","Reduces anxiety","Activates parasympathetic nervous system"]',
 '[]',
 '["Sit with tongue touching roof of mouth behind front teeth","Exhale fully","Inhale quietly through nose for 4 counts","Hold for 7 counts","Exhale forcefully through mouth for 8 counts","Repeat 4 times total"]',
 'Tongue on roof of mouth throughout', 'Best done before bed for sleep support', 'Reduce counts to 4-4-6 if starting out', TRUE, TRUE),

-- ── MORE POSES (continuing to 70+) ───────────────────────────────────────────
('pose_051', 'Wide-Legged Forward Fold', 'Prasarita Padottanasana', '🦋', 'Beginner', 60, 'Standing',
 '["Inner Thighs","Hamstrings","Spine","Shoulders"]', '["Period","Follicular"]',
 '["Calms the brain","Relieves headaches","Tones inner thighs","Reduces fatigue"]',
 '["Low blood pressure"]',
 '["Stand with feet 3-4 feet wide","Hands on hips","Inhale, lengthen spine","Exhale, fold forward, hands to floor","Crown of head points to floor","Hold and breathe"]',
 'Exhale to fold deeper', 'Place hands on blocks if the floor is far', 'Turn toes in slightly to protect knees', TRUE, TRUE),

('pose_052', 'Gate Pose', 'Parighasana', '🚪', 'Beginner', 60, 'Standing',
 '["Side Body","Obliques","Hamstrings","Inner Thighs"]', '["Follicular","Luteal"]',
 '["Stretches side body","Opens rib cage","Stimulates lungs","Improves digestion"]',
 '["Knee injury"]',
 '["Kneel upright","Extend right leg to right side, foot flat","Inhale, arms wide","Exhale, reach right hand down right leg","Left arm arcs overhead","Look up or forward","Hold, switch sides"]',
 'Inhale into the top rib cage', 'Place a blanket under the kneeling knee', 'Keep the hips stacked over the kneeling knee', FALSE, TRUE),

('pose_053', 'Reclined Hero Pose', 'Supta Virasana', '🦸', 'Intermediate', 90, 'Hip Opening',
 '["Quads","Hip Flexors","Ankles","Knees","Spine"]', '["Follicular","Ovulation"]',
 '["Deep quad stretch","Opens hip flexors","Energizes legs","Improves posture"]',
 '["Knee injury","Ankle injury","Sacrum issues"]',
 '["Kneel with shins on floor, feet wider than hips","Sit between heels","Lean back on hands, then forearms","Slowly lower to back if possible","Arms rest overhead or by sides"]',
 'Breathe into the front body', 'Sit on a block between feet if sitting is difficult', 'Stay upright if lying back is too intense', FALSE, FALSE),

('pose_054', 'Cow Face Pose', 'Gomukhasana', '🐄', 'Intermediate', 90, 'Hip Opening',
 '["Hips","Outer Hips","Shoulders","Chest"]', '["Luteal","Period"]',
 '["Deep hip external rotation","Shoulder stretch","Calms the mind","Reduces stress"]',
 '["Knee injury","Shoulder injury","Hip injury"]',
 '["Sit with right knee stacked on top of left","Both feet flex outside hips","Raise right arm overhead, bend at elbow","Bring left arm behind back, clasp fingers or use strap","Keep spine tall","Hold 1-2 min each side"]',
 'Breathe into the hips and the upper shoulder', 'Use a strap between hands if they don''t clasp', 'Sit on a blanket for hip comfort', FALSE, FALSE),

('pose_055', 'Legs Wide Reclined Twist', 'Custom', '🌀', 'Beginner', 60, 'Restorative',
 '["Lower Back","Spine","Hips","Abs"]', '["Period","Luteal"]',
 '["Gentle spinal release","Relieves back pain","Massages abdominal organs","Deeply relaxing"]',
 '["Pregnancy","Disc issues"]',
 '["Lie on back, arms wide","Bend both knees, feet flat","Let both knees drop to right","Turn head left if comfortable","Hold, return to center, switch sides"]',
 'Breathe deeply into the belly', 'Place a pillow between or under knees', 'Keep shoulders grounded on the mat', FALSE, TRUE),

('pose_056', 'Reverse Table Top', 'Ardha Purvottanasana', '🏓', 'Beginner', 30, 'Backbend',
 '["Wrists","Core","Glutes","Shoulders","Chest"]', '["Follicular","Ovulation"]',
 '["Strengthens wrists","Opens chest","Counteracts forward posture","Tones glutes"]',
 '["Wrist injury"]',
 '["Sit with knees bent, feet flat, hands behind you","Fingers point toward feet","Inhale, lift hips to tabletop height","Thighs and torso parallel to floor","Hold 5 breaths, lower on exhale"]',
 'Inhale to lift, exhale to lower', 'Point fingers to side if forward feels uncomfortable', 'Add hip extensions by lifting one leg at a time', FALSE, TRUE),

('pose_057', 'Standing Side Bend', 'Parsva Urdhva Hastasana', '🌊', 'Beginner', 30, 'Standing',
 '["Side Body","Obliques","Shoulders","Spine"]', '["Period","Follicular","Luteal"]',
 '["Stretches rib cage","Opens side body","Improves lung capacity","Energizes torso"]',
 '[]',
 '["Stand in mountain pose","Raise right arm overhead","Lean whole upper body to left","Keep both feet rooted","Other hand slides down left leg","Hold 30 seconds each side"]',
 'Inhale to rise, exhale to deepen side bend', 'Keep hips square and feet grounded', 'Hold a chair arm for balance support', TRUE, TRUE),

('pose_058', 'Reclining Hand to Big Toe', 'Supta Padangusthasana', '🦵', 'Beginner', 60, 'Restorative',
 '["Hamstrings","Calves","Hips","Lower Back"]', '["Period","Luteal","Follicular"]',
 '["Hamstring stretch lying down","Relieves back pain","Calms nervous system","Reduces sciatica"]',
 '["Hamstring tear"]',
 '["Lie on back, legs extended","Bend right knee, hug to chest","Loop a strap around right foot","Straighten right leg toward ceiling","Hold strap with both hands","Other leg stays active on floor","Hold 1 min, switch sides"]',
 'Exhale to deepen the stretch', 'Bend the knee if hamstrings are very tight', 'Use a strap around the foot if you can''t hold toes', TRUE, TRUE),

('pose_059', 'Extended Side Angle', 'Utthita Parsvakonasana', '📐', 'Beginner', 45, 'Standing',
 '["Hips","Legs","Waist","Chest","Shoulders"]', '["Follicular","Ovulation"]',
 '["Strengthens and stretches legs","Tones waist","Opens chest","Builds stamina"]',
 '["Headache","High blood pressure","Insomnia"]',
 '["Stand wide, front foot forward","Bend front knee to 90°","Exhale, bring front elbow to front thigh","Reach top arm over head","Look up toward top arm","Side of body stretches long"]',
 'Inhale to lengthen, exhale to deepen', 'Keep front knee from caving inward', 'Place bottom hand on a block instead of the floor', FALSE, TRUE),

('pose_060', 'Standing Split', 'Urdhva Prasarita Eka Padasana', '🌟', 'Intermediate', 30, 'Balancing',
 '["Hamstrings","Glutes","Core","Hip Flexors"]', '["Ovulation","Follicular"]',
 '["Stretches hamstrings deeply","Improves balance","Builds focus","Energizes"]',
 '["Hamstring injury","Low blood pressure"]',
 '["From forward fold, shift weight to left foot","Raise right leg as high as possible","Hands on floor or blocks","Square hips toward floor","Hold 30 seconds, switch sides"]',
 'Exhale to deepen the fold and lift', 'Bend the standing knee slightly', 'Use blocks under hands for support', FALSE, FALSE),

('pose_061', 'Seated Cat-Cow', 'Custom Seated', '🐱', 'Beginner', 60, 'Seated',
 '["Spine","Lower Back","Core","Neck"]', '["Period","Luteal","Follicular"]',
 '["Gentle spinal mobilization","Relieves back tension","Can be done in chair","Warms up spine"]',
 '[]',
 '["Sit on chair or floor cross-legged","Place hands on knees","Inhale: arch back, roll shoulders back (Cow)","Exhale: round spine, tuck chin (Cat)","Continue for 8-10 breaths"]',
 'Inhale for arch, exhale for round', 'Perfect for office yoga or chair yoga practice', 'Also works sitting at the edge of a chair', TRUE, TRUE),

('pose_062', 'Diaphragmatic Breathing', 'Custom Breath', '🌬️', 'Beginner', 180, 'Breathwork',
 '["Core","Diaphragm"]', '["Period","Luteal","Follicular","Ovulation"]',
 '["Activates parasympathetic nervous system","Reduces anxiety","Improves oxygen exchange","Reduces cortisol"]',
 '[]',
 '["Lie on back or sit comfortably","Place one hand on chest, one on belly","Inhale through nose, let belly rise first","Chest should move minimally","Exhale slowly through nose","Belly falls, core gently draws in"]',
 'Belly expands on inhale, contracts on exhale', 'Practice for 5-10 minutes daily for best results', 'This is the foundation of all pranayama practices', TRUE, TRUE),

('pose_063', 'Locust Pose', 'Salabhasana', '🦗', 'Beginner', 30, 'Backbend',
 '["Lower Back","Glutes","Upper Back","Hamstrings"]', '["Follicular","Ovulation"]',
 '["Strengthens entire back body","Improves posture","Tones glutes","Stimulates abdominal organs"]',
 '["Pregnancy","Neck injury","Headache"]',
 '["Lie face down, arms alongside body","Palms facing up","Inhale, lift head, chest, arms, and legs","Hold 5-10 seconds","Exhale, lower slowly","Repeat 3-5 times"]',
 'Inhale to lift, exhale to lower', 'Lift only upper OR lower body if both is too much', 'Place a folded blanket under hip bones for padding', FALSE, FALSE),

('pose_064', 'Hero Pose', 'Virasana', '🏆', 'Beginner', 120, 'Seated',
 '["Quads","Ankles","Knees","Hips"]', '["Period","Follicular","Luteal"]',
 '["Stretches quads","Opens ankles","Good for meditation","Improves posture"]',
 '["Knee injury","Ankle injury"]',
 '["Kneel with knees together","Place feet slightly wider than hips","Sit down between feet","Place hands on thighs","Sit tall and breathe","Stay 1-5 minutes"]',
 'Natural easy breathing', 'Place a block between feet to sit on', 'Recline back only if quads are very open', FALSE, TRUE),

('pose_065', 'Crescent Lunge', 'Ashta Chandrasana', '🌙', 'Beginner', 45, 'Standing',
 '["Hip Flexors","Quads","Core","Shoulders"]', '["Follicular","Ovulation"]',
 '["Hip flexor stretch","Builds leg strength","Opens chest","Improves balance"]',
 '["Knee injury"]',
 '["From downward dog, step right foot between hands","Back knee stays lifted","Arms rise overhead, biceps by ears","Sink hips low, front knee at 90°","Gaze forward or slightly up"]',
 'Inhale to rise and open, exhale to sink', 'Lower back knee to mat for stability', 'Keep front knee tracking over the second toe', FALSE, TRUE),

('pose_066', 'Reclined Pigeon', 'Supta Kapotasana', '🕊️', 'Beginner', 90, 'Hip Opening',
 '["Outer Hips","Glutes","Hip Flexors","Lower Back"]', '["Period","Luteal","Follicular"]',
 '["Hip release without knee strain","Relieves sciatic pain","Accessible for all levels","Reduces lower back tension"]',
 '["Knee injury (use caution)"]',
 '["Lie on back, bend both knees, feet flat","Cross right ankle over left thigh","Flex right foot strongly","Pull left leg toward chest","Thread right hand through the gap","Clasp hands behind left thigh","Hold 1-2 min, switch sides"]',
 'Exhale to draw leg closer to chest', 'Keep flexed foot active to protect the knee', 'This is the supine version of Pigeon Pose', TRUE, TRUE),

('pose_067', 'Crouching Squat', 'Malasana Variation', '🏋️', 'Beginner', 60, 'Hip Opening',
 '["Hips","Ankles","Inner Thighs","Lower Back","Pelvic Floor"]', '["Period","Luteal","Follicular"]',
 '["Strengthens pelvic floor","Opens hips widely","Tones inner thighs","Supports reproductive health"]',
 '["Knee injury","Ankle injury"]',
 '["Stand feet wider than hips, toes turned out","Bend knees and lower into deep squat","Bring elbows inside knees, hands in prayer","Press elbows gently against knees","Lengthen spine tall","Hold and breathe"]',
 'Breathe deeply into the pelvic floor', 'Place a rolled blanket or block under heels', 'Come up slowly to avoid dizziness', TRUE, TRUE),

('pose_068', 'Shoelace Pose', 'Gomukhasana Legs', '👟', 'Intermediate', 90, 'Hip Opening',
 '["Outer Hips","Glutes","IT Band","Lower Back"]', '["Luteal","Period"]',
 '["Deep outer hip release","Tones glutes","Calms nervous system","Relieves hip tightness"]',
 '["Knee injury","Hip injury"]',
 '["Sit with knees stacked, right on top","Both feet flex to outside respective hips","Sit evenly on sitting bones","Fold forward if hip is open enough","Hold 2-3 minutes each side"]',
 'Exhale to fold forward', 'Sit on a blanket to reduce hip tightness', 'Slide top knee to side if stacking is too intense', FALSE, FALSE),

('pose_069', 'Cooling Breath', 'Sitali Pranayama', '❄️', 'Beginner', 180, 'Breathwork',
 '["Full Body"]', '["Ovulation","Period"]',
 '["Cools the body","Reduces inflammation","Calms the mind","Reduces anger and anxiety"]',
 '["Low blood pressure","Respiratory issues"]',
 '["Sit comfortably","Roll tongue into a tube (or purse lips if you can''t)","Inhale slowly through rolled tongue","Close mouth, exhale through nose","Feel the cooling effect on the breath","Repeat 8-12 times"]',
 'Cool inhale through tongue, warm exhale through nose', 'Purse lips in a circle if you can''t roll tongue', 'Best practiced on warm days or when feeling heated', TRUE, TRUE),

('pose_070', 'Walking Meditation', 'Kinhin', '🚶', 'Beginner', 600, 'Mindfulness',
 '["Full Body","Feet","Ankles"]', '["Period","Follicular","Ovulation","Luteal"]',
 '["Grounds the mind","Mindful movement","Improves proprioception","Accessible for everyone"]',
 '[]',
 '["Walk very slowly in a small circle or straight line","Focus completely on the sensation of each foot lifting and landing","Hands clasped in front or behind","Eyes soft, gaze at floor a few feet ahead","Breathe naturally","Continue for 10-20 minutes"]',
 'Natural breathing, coordinated with steps', 'Try this indoors or in a quiet outdoor space', 'Can be modified for very short distances', TRUE, TRUE),

('pose_071', 'Butterfly with Forward Fold', 'Baddha Konasana Variation', '🦋', 'Beginner', 90, 'Hip Opening',
 '["Hips","Pelvis","Groin","Lower Back"]', '["Period","Luteal"]',
 '["Deep pelvic floor release","Relieves menstrual cramps","Calms anxiety","Stretches inner thighs"]',
 '["Groin injury"]',
 '["Sit in butterfly pose","Inhale, lengthen spine","Exhale, walk hands forward","Let head hang, chin toward chest","Breathe into the hips and pelvis","Stay for 2-3 minutes"]',
 'Slow exhales to deepen the forward fold', 'Place a bolster under the torso for support', 'Stay upright if folding is uncomfortable', TRUE, TRUE),

('pose_072', 'Pelvic Tilts', 'Custom', '🔵', 'Beginner', 60, 'Core',
 '["Lower Back","Pelvis","Core","Abs"]', '["Period","Luteal","Follicular"]',
 '["Relieves lower back pain","Strengthens pelvic floor","Reduces menstrual cramps","Gentle core activation"]',
 '[]',
 '["Lie on back, knees bent, feet flat","Natural arch in lower back","Exhale, gently flatten back by tilting pelvis","Hold 3 seconds","Inhale, release to natural curve","Repeat 10-15 times"]',
 'Exhale to tilt pelvis, inhale to release', 'This is the foundation for many core exercises', 'Very gentle, safe during menstruation and pregnancy', TRUE, TRUE)

ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- YOGA ROUTINES (40+ routines)
-- ============================================================================
INSERT INTO public.yoga_routines (id, title, description, emoji, duration_minutes, difficulty, best_phase, goal, category, is_pregnancy_safe, is_period_safe, is_featured) VALUES

-- MORNING
('r_morning_energy',   'Morning Energy Flow',    'Wake up your body with this energizing morning sequence',  '☀️', 10, 'Beginner',     '["Follicular","Ovulation"]', 'Morning Energy',      'Morning Flow',    FALSE, FALSE, TRUE),
('r_morning_gentle',   'Gentle Morning Wake-Up', 'Soft and slow morning movement to ease into the day',      '🌅', 8,  'Beginner',     '["Period","Luteal"]',        'Calm Mind',           'Morning Flow',    TRUE,  TRUE,  FALSE),
('r_morning_power',    'Power Morning Vinyasa',  'An invigorating sequence to build heat and momentum',      '🔥', 20, 'Intermediate', '["Ovulation","Follicular"]', 'Strength',            'Morning Flow',    FALSE, FALSE, FALSE),
('r_sun_salutation',   'Sun Salutation A',       'The classic Surya Namaskar to salute the new day',         '🌞', 15, 'Beginner',     '["Follicular","Ovulation"]', 'Morning Energy',      'Morning Flow',    FALSE, FALSE, FALSE),

-- EVENING
('r_evening_unwind',   'Evening Unwind',         'Release the tension of the day with gentle stretches',     '🌙', 15, 'Beginner',     '["Luteal","Period","Follicular","Ovulation"]', 'Reduce Stress', 'Evening Flow', TRUE, TRUE, TRUE),
('r_evening_yin',      'Evening Yin Flow',       'Long-held poses to deeply release muscle and connective tissue', '🌌', 30, 'Beginner', '["Luteal","Period"]',       'Sleep Better',        'Evening Flow',    TRUE,  TRUE,  FALSE),
('r_desk_stretch',     'Desk Worker Stretch',    'Undo hours of sitting with this targeted relief sequence', '💻', 10, 'Beginner',     '["Follicular","Ovulation","Luteal"]', 'Improve Posture', 'Evening Flow', TRUE, TRUE, FALSE),

-- BED YOGA
('r_bed_morning',      'Bed Morning Yoga',       'Start your day without even getting out of bed',           '🛏️', 8,  'Beginner',     '["Period","Luteal","Follicular"]', 'Morning Energy',   'Bed Yoga',        TRUE,  TRUE,  FALSE),
('r_bed_sleep',        'Yoga Before Sleep',      'Wind down your mind and body for deep restful sleep',      '💤', 12, 'Beginner',     '["Luteal","Period","Follicular","Ovulation"]', 'Sleep Better', 'Bed Yoga', TRUE, TRUE, TRUE),

-- PERIOD RELIEF
('r_period_cramps',    'Period Cramp Relief',    'Gentle poses specifically chosen to soothe cramping',      '🩸', 15, 'Beginner',     '["Period"]',                 'Reduce Cramps',       'Period Relief',   TRUE,  TRUE,  TRUE),
('r_period_back',      'Period Back Pain Flow',  'Relieve lower back ache that often accompanies menstruation','💗',12,'Beginner',    '["Period"]',                 'Reduce Cramps',       'Period Relief',   TRUE,  TRUE,  FALSE),
('r_period_fatigue',   'Period Fatigue Reset',   'Restore energy levels without over-exertion',              '🌸', 10, 'Beginner',     '["Period"]',                 'Morning Energy',      'Period Relief',   TRUE,  TRUE,  FALSE),

-- PMS RELIEF
('r_pms_relief',       'PMS Comfort Flow',       'Ease irritability, bloating and mood swings before your period', '💊', 15, 'Beginner', '["Luteal"]',              'Reduce PMS',          'PMS Relief',      TRUE,  TRUE,  TRUE),
('r_pms_mood',         'PMS Mood Lifter',        'Uplifting sequence to combat premenstrual mood dips',      '🌈', 12, 'Beginner',     '["Luteal"]',                 'Boost Mood',          'PMS Relief',      FALSE, TRUE,  FALSE),

-- STRENGTH & FITNESS
('r_core_power',       'Core Power Flow',        'Targeted core strengthening sequence',                     '⚡', 15, 'Intermediate', '["Follicular","Ovulation"]', 'Core',                'Core Strength',   FALSE, FALSE, FALSE),
('r_lower_body',       'Lower Body Strength',    'Leg and glute strengthening flow',                         '🦵', 20, 'Intermediate', '["Follicular","Ovulation"]', 'Strength',            'Lower Body',      FALSE, FALSE, FALSE),
('r_upper_body',       'Upper Body Strength',    'Arm, shoulder and chest strengthening yoga',               '💪', 20, 'Intermediate', '["Ovulation"]',              'Strength',            'Upper Body',      FALSE, FALSE, FALSE),
('r_full_body_burn',   'Full Body Burn',         'Total body workout combining strength and flexibility',    '🔥', 30, 'Intermediate', '["Ovulation","Follicular"]', 'Burn Calories',       'Full Body',       FALSE, FALSE, FALSE),

-- FLEXIBILITY
('r_flexibility',      'Flexibility Deep Dive',  'Extended stretching session for whole body suppleness',   '🤸', 25, 'Beginner',     '["Follicular","Luteal"]',    'Improve Flexibility', 'Flexibility',     FALSE, TRUE,  FALSE),
('r_hip_opening',      'Deep Hip Opening',       'Release hip tension and improve range of motion',          '🌀', 20, 'Beginner',     '["Period","Luteal","Follicular"]', 'Improve Flexibility','Hip Opening', TRUE, TRUE, FALSE),
('r_hamstring_love',   'Hamstring Release',      'Long holds for hamstring flexibility and lower back relief','🦵', 15, 'Beginner',    '["Period","Follicular","Luteal"]','Improve Flexibility','Lower Body',    TRUE,  TRUE,  FALSE),
('r_spine_health',     'Healthy Spine Flow',     'Mobilize and strengthen the spine',                        '🦴', 15, 'Beginner',     '["Follicular","Ovulation","Luteal"]', 'Improve Posture', 'Back Pain',    TRUE,  TRUE,  FALSE),

-- MINDFULNESS
('r_meditation_10',    '10 Min Meditation',      'Guided seated mindfulness meditation',                     '🧘', 10, 'Beginner',     '["Period","Luteal","Follicular","Ovulation"]', 'Calm Mind', 'Meditation',  TRUE,  TRUE,  FALSE),
('r_breathwork',       'Breathwork Session',     'Pranayama and breathing exercises for calm and focus',     '🌬️', 15, 'Beginner',    '["Period","Luteal","Follicular","Ovulation"]', 'Reduce Anxiety', 'Breathwork', TRUE, TRUE, FALSE),
('r_stress_relief',    'Stress Relief Flow',     'Therapeutic sequence to melt stress and anxiety',          '😌', 20, 'Beginner',     '["Luteal","Period","Follicular","Ovulation"]', 'Reduce Stress', 'Stress Relief', TRUE, TRUE, TRUE),

-- TIMED FLOWS
('r_5min_reset',       '5 Minute Reset',         'Quick reset for busy moments — anywhere, anytime',         '⏱️', 5,  'Beginner',     '["Follicular","Ovulation","Luteal","Period"]', 'Reduce Stress', 'Quick 5 Minute', TRUE, TRUE, TRUE),
('r_10min_morning',    '10 Min Morning Flow',    'Quick but effective morning energizer',                    '⚡', 10, 'Beginner',     '["Follicular","Ovulation"]', 'Morning Energy',      '10 Minute',       FALSE, FALSE, FALSE),
('r_20min_balance',    '20 Min Balance Flow',    'A balanced sequence covering all muscle groups',           '⚖️', 20, 'Beginner',     '["Follicular","Ovulation","Luteal"]', 'Balance',    '20 Minute',       FALSE, TRUE,  FALSE),
('r_30min_complete',   '30 Min Complete Flow',   'A full practice with warmup, flow, and cool down',         '🌟', 30, 'Beginner',     '["Follicular","Ovulation"]', 'Improve Flexibility', '30 Minute',       FALSE, FALSE, FALSE),

-- SPECIALTY
('r_fertility',        'Fertility Support Flow', 'Gentle poses to support reproductive health',              '🌱', 20, 'Beginner',     '["Follicular","Ovulation"]', 'Boost Fertility',     'Fertility',       FALSE, FALSE, FALSE),
('r_digestion',        'Happy Digestion Flow',   'Twists and folds to support healthy gut',                  '🍃', 15, 'Beginner',     '["Follicular","Luteal","Ovulation"]', 'Better Digestion', 'Digestion', FALSE, TRUE, FALSE),
('r_hormone_balance',  'Hormone Balance Flow',   'Poses that support endocrine health',                      '🌸', 20, 'Beginner',     '["Follicular","Ovulation","Luteal"]', 'Hormone Balance', 'Fertility',   FALSE, TRUE,  FALSE),
('r_pelvic_floor',     'Pelvic Floor Restore',   'Strengthen and connect with your pelvic floor',            '💗', 15, 'Beginner',     '["Period","Luteal","Follicular","Ovulation"]','Pelvic Floor','Full Body',  TRUE,  TRUE,  FALSE),

-- NECK & SHOULDER
('r_neck_shoulder',    'Neck & Shoulder Release','Target the most common tension zones',                     '🫁', 12, 'Beginner',     '["Follicular","Luteal","Ovulation","Period"]','Reduce Stress','Neck & Shoulder',TRUE, TRUE, FALSE),
('r_office_yoga',      'Office Yoga',            'Desk-friendly movement you can do at work',                '🏢', 10, 'Beginner',     '["Follicular","Ovulation","Luteal"]', 'Improve Posture', '10 Minute',   TRUE,  TRUE,  FALSE),

-- RECOVERY
('r_weekend_recovery', 'Weekend Recovery',       'Restore and rejuvenate after a week of activity',          '🔄', 30, 'Beginner',     '["Luteal","Follicular"]',    'Improve Flexibility', 'Full Body',       TRUE,  TRUE,  FALSE),
('r_travel_yoga',      'Travel Yoga',            'Maintain your practice anywhere on the road',              '✈️', 10, 'Beginner',     '["Follicular","Ovulation","Luteal","Period"]','Reduce Stress','10 Minute', TRUE, TRUE, FALSE)

ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- YOGA ROUTINE POSES (linking poses to routines)
-- ============================================================================
-- Morning Energy Flow
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_morning_energy', 'pose_008', 1, 60),  -- Mountain
('r_morning_energy', 'pose_009', 2, 90),  -- Cat-Cow
('r_morning_energy', 'pose_011', 3, 60),  -- Downward Dog
('r_morning_energy', 'pose_013', 4, 45),  -- High Lunge
('r_morning_energy', 'pose_010', 5, 30),  -- Cobra
('r_morning_energy', 'pose_015', 6, 60)   -- Standing Forward Fold
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Period Cramp Relief
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_period_cramps', 'pose_001', 1, 90),   -- Child's Pose
('r_period_cramps', 'pose_002', 2, 90),   -- Butterfly
('r_period_cramps', 'pose_003', 3, 60),   -- Happy Baby
('r_period_cramps', 'pose_005', 4, 60),   -- Knees to Chest
('r_period_cramps', 'pose_006', 5, 300),  -- Legs Up Wall
('r_period_cramps', 'pose_044', 6, 180),  -- Reclined Butterfly
('r_period_cramps', 'pose_007', 7, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- PMS Comfort Flow
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_pms_relief', 'pose_001', 1, 90),   -- Child's Pose
('r_pms_relief', 'pose_002', 2, 90),   -- Butterfly
('r_pms_relief', 'pose_015', 3, 60),   -- Forward Fold
('r_pms_relief', 'pose_006', 4, 300),  -- Legs Up Wall
('r_pms_relief', 'pose_004', 5, 60),   -- Supine Twist
('r_pms_relief', 'pose_049', 6, 240),  -- Box Breathing
('r_pms_relief', 'pose_007', 7, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Evening Unwind
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_evening_unwind', 'pose_047', 1, 60),   -- Thread the Needle
('r_evening_unwind', 'pose_046', 2, 60),   -- Puppy Pose
('r_evening_unwind', 'pose_027', 3, 60),   -- Low Lunge
('r_evening_unwind', 'pose_025', 4, 90),   -- Pigeon
('r_evening_unwind', 'pose_004', 5, 60),   -- Supine Twist
('r_evening_unwind', 'pose_044', 6, 180),  -- Reclined Butterfly
('r_evening_unwind', 'pose_007', 7, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Yoga Before Sleep
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_bed_sleep', 'pose_001', 1, 90),   -- Child's Pose
('r_bed_sleep', 'pose_003', 2, 90),   -- Happy Baby
('r_bed_sleep', 'pose_066', 3, 90),   -- Reclined Pigeon
('r_bed_sleep', 'pose_004', 4, 60),   -- Supine Twist
('r_bed_sleep', 'pose_050', 5, 180),  -- 4-7-8 Breathing
('r_bed_sleep', 'pose_007', 6, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- 5 Minute Reset
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_5min_reset', 'pose_009', 1, 60),  -- Cat-Cow
('r_5min_reset', 'pose_057', 2, 30),  -- Standing Side Bend
('r_5min_reset', 'pose_001', 3, 60),  -- Child's Pose
('r_5min_reset', 'pose_049', 4, 120), -- Box Breathing
('r_5min_reset', 'pose_007', 5, 60)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Deep Hip Opening
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_hip_opening', 'pose_027', 1, 60),   -- Low Lunge
('r_hip_opening', 'pose_026', 2, 60),   -- Lizard
('r_hip_opening', 'pose_028', 3, 90),   -- Garland
('r_hip_opening', 'pose_025', 4, 90),   -- Pigeon
('r_hip_opening', 'pose_002', 5, 90),   -- Butterfly
('r_hip_opening', 'pose_029', 6, 90),   -- Fire Log
('r_hip_opening', 'pose_004', 7, 60),   -- Supine Twist
('r_hip_opening', 'pose_007', 8, 180)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Stress Relief Flow
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_stress_relief', 'pose_048', 1, 300),  -- Alternate Nostril Breathing
('r_stress_relief', 'pose_001', 2, 90),   -- Child's Pose
('r_stress_relief', 'pose_047', 3, 60),   -- Thread the Needle
('r_stress_relief', 'pose_039', 4, 90),   -- Seated Forward Fold
('r_stress_relief', 'pose_006', 5, 300),  -- Legs Up Wall
('r_stress_relief', 'pose_044', 6, 180),  -- Reclined Butterfly
('r_stress_relief', 'pose_062', 7, 180),  -- Diaphragmatic Breathing
('r_stress_relief', 'pose_007', 8, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Core Power Flow
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_core_power', 'pose_008', 1, 60),   -- Mountain
('r_core_power', 'pose_031', 2, 30),   -- Plank
('r_core_power', 'pose_033', 3, 30),   -- Side Plank
('r_core_power', 'pose_032', 4, 30),   -- Boat
('r_core_power', 'pose_072', 5, 60),   -- Pelvic Tilts
('r_core_power', 'pose_014', 6, 60),   -- Bridge
('r_core_power', 'pose_007', 7, 120)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- Breathwork Session
INSERT INTO public.yoga_routine_poses (routine_id, pose_id, sort_order, duration_seconds) VALUES
('r_breathwork', 'pose_062', 1, 180),  -- Diaphragmatic Breathing
('r_breathwork', 'pose_049', 2, 240),  -- Box Breathing
('r_breathwork', 'pose_048', 3, 300),  -- Alternate Nostril Breathing
('r_breathwork', 'pose_050', 4, 180),  -- 4-7-8 Breathing
('r_breathwork', 'pose_069', 5, 180),  -- Cooling Breath
('r_breathwork', 'pose_007', 6, 300)   -- Savasana
ON CONFLICT (routine_id, pose_id) DO NOTHING;

-- ============================================================================
-- YOGA SYMPTOMS
-- ============================================================================
INSERT INTO public.yoga_symptoms (id, name, description, emoji, recommended_pose_ids, cycle_phases, sort_order) VALUES
('sym_cramps',      'Cramps',            'Menstrual or pelvic cramping',             '🩸', '["pose_001","pose_002","pose_003","pose_006","pose_044","pose_072"]', '["Period"]', 1),
('sym_back_pain',   'Back Pain',         'Lower or upper back ache',                 '🔙', '["pose_001","pose_009","pose_014","pose_038","pose_004","pose_063"]', '["Period","Luteal"]', 2),
('sym_headache',    'Headache',          'Tension or hormonal headache',             '🤕', '["pose_001","pose_015","pose_047","pose_051","pose_007"]', '["Luteal","Period"]', 3),
('sym_bloating',    'Bloating',          'Abdominal bloating or gas',                '🎈', '["pose_004","pose_040","pose_005","pose_028","pose_009"]', '["Luteal","Period"]', 4),
('sym_mood_swings', 'Mood Swings',       'Emotional fluctuations and irritability',  '🎭', '["pose_001","pose_048","pose_049","pose_020","pose_007"]', '["Luteal"]', 5),
('sym_acne',        'Acne',             'Hormonal breakouts',                        '🔴', '["pose_011","pose_037","pose_014","pose_048"]', '["Luteal","Period"]', 6),
('sym_low_energy',  'Low Energy',        'Fatigue and sluggishness',                 '😴', '["pose_014","pose_009","pose_038","pose_056","pose_065"]', '["Period","Luteal"]', 7),
('sym_anxiety',     'Anxiety',           'Worry, nervousness, racing thoughts',      '😰', '["pose_048","pose_049","pose_001","pose_006","pose_007","pose_062"]', '["Luteal","Period"]', 8),
('sym_stress',      'Stress',            'General stress and tension',               '😤', '["pose_001","pose_047","pose_006","pose_048","pose_049","pose_007"]', '["Luteal","Follicular","Ovulation","Period"]', 9),
('sym_poor_sleep',  'Poor Sleep',        'Difficulty falling or staying asleep',     '🌙', '["pose_050","pose_006","pose_044","pose_007","pose_001"]', '["Luteal","Period"]', 10),
('sym_constipation','Constipation',      'Slow or difficult bowel movements',        '💩', '["pose_004","pose_028","pose_040","pose_005","pose_009"]', '["Luteal","Period"]', 11),
('sym_breast_tender','Breast Tenderness','Breast soreness or heaviness',             '💔', '["pose_001","pose_006","pose_044","pose_062","pose_007"]', '["Luteal"]', 12),
('sym_pelvic_pain', 'Pelvic Pain',       'Pelvic pressure or discomfort',            '💗', '["pose_001","pose_002","pose_006","pose_067","pose_072","pose_003"]', '["Period"]', 13),
('sym_neck_pain',   'Neck Pain',         'Neck stiffness or tension',               '😤', '["pose_047","pose_009","pose_046","pose_057","pose_007"]', '["Luteal","Period","Follicular","Ovulation"]', 14),
('sym_shoulder',    'Shoulder Tension',  'Tightness or pain in shoulders',           '😩', '["pose_047","pose_046","pose_009","pose_044","pose_041"]', '["Luteal","Period","Follicular","Ovulation"]', 15),
('sym_hip_tight',   'Hip Tightness',     'Tightness or restriction in hips',        '🌀', '["pose_025","pose_002","pose_026","pose_028","pose_066","pose_029"]', '["Period","Luteal","Follicular"]', 16)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- YOGA PHASE COLLECTIONS
-- ============================================================================
INSERT INTO public.yoga_phase_collections (id, phase_name, title, subtitle, description, emoji, color_hex, goals, recommended_pose_ids, routine_ids, sort_order) VALUES
('phase_menstrual', 'Period', 'Menstrual Phase', 'Days 1-5 · Rest & Restore',
 'Your body is shedding and renewing. Honor this time with gentle, restorative movement. Focus on poses that relieve cramps and reduce fatigue.',
 '🩸', '#FF6B8A',
 '["Reduce cramps","Reduce fatigue","Improve circulation","Relax nervous system"]',
 '["pose_001","pose_002","pose_003","pose_005","pose_006","pose_044","pose_007","pose_072"]',
 '["r_period_cramps","r_period_back","r_period_fatigue","r_bed_sleep","r_breathwork"]',
 1),

('phase_follicular', 'Follicular', 'Follicular Phase', 'Days 6-13 · Rise & Shine',
 'Energy is rising as estrogen builds. This is the perfect time to challenge yourself, build strength, and explore new poses.',
 '🌸', '#FF9F43',
 '["Build strength","Increase energy","Improve flexibility"]',
 '["pose_008","pose_009","pose_010","pose_011","pose_012","pose_013","pose_014","pose_015"]',
 '["r_morning_energy","r_flexibility","r_hip_opening","r_lower_body","r_sun_salutation"]',
 2),

('phase_ovulation', 'Ovulation', 'Ovulation Phase', 'Days 14-16 · Peak Power',
 'You are at your energetic peak. Testosterone and estrogen are surging — embrace power, balance, and strength in your practice.',
 '✨', '#FECA57',
 '["Peak Performance","Strength","Balance","Power"]',
 '["pose_016","pose_017","pose_019","pose_031","pose_032","pose_020","pose_021","pose_034"]',
 '["r_morning_power","r_full_body_burn","r_upper_body","r_core_power","r_lower_body"]',
 3),

('phase_luteal', 'Luteal', 'Luteal Phase', 'Days 17-28 · Slow Down',
 'Progesterone rises, signalling your body to slow down. Focus on calming, grounding practices that reduce PMS and prepare you for menstruation.',
 '🌙', '#A29BFE',
 '["Reduce PMS","Calm anxiety","Reduce bloating"]',
 '["pose_001","pose_002","pose_015","pose_006","pose_004","pose_048","pose_007","pose_040"]',
 '["r_pms_relief","r_pms_mood","r_stress_relief","r_evening_unwind","r_meditation_10"]',
 4)

ON CONFLICT (phase_name) DO NOTHING;

-- ============================================================================
-- YOGA FEATURED COLLECTIONS
-- ============================================================================
INSERT INTO public.yoga_featured_collections (id, title, subtitle, emoji, color_hex, routine_ids, pose_ids, sort_order) VALUES
('feat_morning',    'Morning Wake Up',      'Start your day right',             '☀️', '#FF9F43', '["r_morning_energy","r_sun_salutation","r_10min_morning","r_bed_morning"]', '[]', 1),
('feat_evening',    'Evening Wind Down',    'Release and restore',              '🌙', '#A29BFE', '["r_evening_unwind","r_evening_yin","r_bed_sleep"]', '[]', 2),
('feat_period',     'Yoga for Period Pain', 'Soothe cramps naturally',          '🩸', '#FF6B8A', '["r_period_cramps","r_period_back","r_period_fatigue"]', '[]', 3),
('feat_desk',       'Desk Stretch',         'Undo your day at the desk',        '💻', '#54A0FF', '["r_desk_stretch","r_office_yoga","r_neck_shoulder"]', '[]', 4),
('feat_5min',       '5 Minute Reset',       'Quick relief anywhere',            '⏱️', '#5F27CD', '["r_5min_reset","r_travel_yoga"]', '[]', 5),
('feat_sunday',     'Sunday Recovery',      'Rejuvenate for the week ahead',    '🔄', '#00D2D3', '["r_weekend_recovery","r_evening_yin","r_spine_health"]', '[]', 6),
('feat_sleep',      'Better Sleep',         'Wind down for deep rest',          '💤', '#341F97', '["r_bed_sleep","r_evening_yin","r_breathwork"]', '[]', 7),
('feat_stress',     'Stress Relief',        'Calm your nervous system',         '🌊', '#1DD1A1', '["r_stress_relief","r_meditation_10","r_breathwork"]', '[]', 8),
('feat_pms',        'PMS Comfort',          'Ease premenstrual tension',        '💊', '#FF6B6B', '["r_pms_relief","r_pms_mood","r_evening_unwind"]', '[]', 9),
('feat_beginner',   'Beginner Challenge',   '7-day gentle intro to yoga',      '🌱', '#26de81', '["r_morning_gentle","r_5min_reset","r_meditation_10","r_bed_sleep"]', '[]', 10),
('feat_flex',       'Flexibility Challenge', 'Get bendy in 14 days',            '🤸', '#fd79a8', '["r_flexibility","r_hip_opening","r_hamstring_love","r_spine_health"]', '[]', 11),
('feat_hormones',   'Hormone Balance',      'Support your cycle naturally',     '🌸', '#FDCB6E', '["r_hormone_balance","r_fertility","r_pelvic_floor"]', '[]', 12),
('feat_back',       'Back Pain Relief',     'Goodbye back ache',                '🔙', '#6C5CE7', '["r_period_back","r_neck_shoulder","r_spine_health","r_desk_stretch"]', '[]', 13),
('feat_spine',      'Healthy Spine',        'Mobilize and strengthen',          '🦴', '#74B9FF', '["r_spine_health","r_office_yoga","r_desk_stretch"]', '[]', 14),
('feat_mindful',    'Mindfulness Collection','Find your inner stillness',       '🧘', '#DFE6E9', '["r_meditation_10","r_breathwork","r_stress_relief"]', '[]', 15)

ON CONFLICT (id) DO NOTHING;
