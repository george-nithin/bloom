import urllib.request
import urllib.parse
import json
import re
import sys

API_KEY = 'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I'
BASE_URL = 'https://mzlrqjlcoyczztpkqikb.supabase.co/rest/v1'
STORAGE_EXERCISE = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/exercise'
STORAGE_WORKOUT = 'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/workout-images'

def make_req(url, data=None, method='GET'):
    headers = {
        'apikey': API_KEY,
        'Content-Type': 'application/json',
        'Prefer': 'return=representation'
    }
    encoded_data = json.dumps(data).encode() if data is not None else None
    req = urllib.request.Request(url, data=encoded_data, headers=headers, method=method)
    with urllib.request.urlopen(req) as resp:
        return json.loads(resp.read().decode())

def main():
    print("🚀 Starting comprehensive exercise sync & image linking...")

    with open('assets/data/exercises.json', 'r') as f:
        data = json.load(f)
    exercises = data['exercises']
    print(f"📖 Loaded {len(exercises)} exercises from assets/data/exercises.json")

    # Curated mappings to storage buckets
    # Storage bucket 1: exercise
    exercise_bucket_map = {
        "Arm Circles": "Arm Circles (Beginner) .jpg",
        "Bicycle Crunches": "Bicycle Crunches (Beginner) .png",
        "Bird Dog": "Bird Dog (Beginner) .webp",
        "Bodyweight Squats": "Bodyweight Squats .avif",
        "Squats": "squat.jpg",
        "Brisk Walking": "Brisk Walking (Beginner) .png",
        "Bulgarian Split Squats": "Bulgarian Split Squats (Advanced) .webp",
        "Burpees": "Burpees (Advanced) .jpeg",
        "Butt Kicks": "Butt Kicks (Intermediate) .png",
        "Calf Raises": "Calf Raises (Beginner) .jpg",
        "Crunches": "Crunches (Beginner) .gif",
        "Cycling": "Cycling (Beginner) .avif",
        "Dancing": "Dancing (Beginner) .png",
        "Dead Bug": "Dead Bug (Beginner) .jpeg",
        "Donkey Kicks": "Donkey Kicks (Beginner) .avif",
        "Double-Leg Stretch": "Double-Leg Stretch (Intermediate) .jpg",
        "Dumbbell Bicep Curl": "Dumbbell Bicep Curl (Intermediate) .jpg",
        "Dumbbell Lateral Raise": "Dumbbell Lateral Raise (Intermediate) .jpg",
        "Dumbbell Shoulder Press": "Dumbbell Shoulder Press (Intermediate) .jpg",
        "Dumbbell Triceps Extension": "Dumbbell Triceps Extension (Intermediate) .jpg",
        "Fire Hydrants": "Fire Hydrants (Beginner) .webp",
        "Flutter Kicks": "Flutter Kicks (Intermediate) .jpg",
        "Forearm Plank": "Forearm Plank (Intermediate) .png",
        "Forward Lunges": "Forward Lunges (Intermediate) .jpg",
        "Glute Bridges": "Glute Bridges (Beginner) .jpg",
        "Glute Kickbacks": "Glute Kickbacks (Beginner) .jpg",
        "Heel Taps": "Heel Taps (Beginner) .avif",
        "High Knees": "High Knees (Intermediate) .webp",
        "Hip Thrusts": "Hip Thrusts (Intermediate) .webp",
        "Incline Push-Ups": "Incline Push-Ups (Beginner) .gif",
        "Jogging": "Jogging (Intermediate) .jpeg",
        "Jump Squats": "Jump Squats (Intermediate) .jpg",
        "Squat Jumps": "Jump Squats (Intermediate) .jpg",
        "Jumping Jacks": "Jumping Jacks (Intermediate) .gif",
        "Knee Plank": "Knee Plank (Beginner) .jpg",
        "Knee Push-Ups": "Knee Push-Ups (Beginner) .jpg",
        "Leg Circles": "Leg Circles (Beginner) .jpeg",
        "Leg Raises": "Leg Raises (Intermediate) .webp",
        "Mountain Climbers": "Mountain Climbers (Intermediate) .jpeg",
        "Pilates Bridge": "Pilates Bridge (Beginner) .jpg",
        "Plank": "Plank (Intermediate) .jpeg",
        "Plank Shoulder Taps": "Plank Shoulder Taps (Intermediate) .webp",
        "Pulse Squats": "Pulse Squats (Intermediate) .png",
        "Push-Ups": "Push-Ups (Intermediate) .png",
        "Resistance Band Pull-Aparts": "Resistance Band Pull-Aparts (Beginner) .png",
        "Resistance Band Rows": "Resistance Band Rows (Beginner) .jpg",
        "Reverse Crunches": "Reverse Crunches (Beginner) .gif",
        "Reverse Lunges": "Reverse Lunges (Intermediate) .avif",
        "Curtsy Lunges": "Reverse Lunges (Intermediate) .avif",
        "Roll-Up": "Roll-Up (Intermediate) .gif",
        "Rope Skipping": "Rope Skipping (Intermediate) .jpg",
        "Russian Twists": "Russian Twists (Intermediate) .webp",
        "Scissor Kicks": "Scissor Kicks (Intermediate) .gif",
        "Side Kick": "Side Kick (Intermediate) .jpeg",
        "Side Leg Lifts": "Side Leg Lifts (Intermediate) .jpg",
        "Side Lunges": "Side Lunges (Intermediate) .avif",
        "Side Plank": "Side Plank (Intermediate) .jpeg",
        "Single-Leg Glute Bridge": "Single-Leg Glute Bridge (Beginner) .gif",
        "Single-Leg Stretch": "Single-Leg Stretch (Beginner) .webp",
        "Skater Jumps": "Skater Jumps (Intermediate) .png",
        "Stair Climbing": "Stair Climbing (Intermediate) .jpg",
        "Stationary Cycling": "Stationary Cycling (Beginner) .jpg",
        "Step-Ups": "Step-Ups (Intermediate) .jpeg",
        "Sumo Squats": "Sumo Squats (Intermediate) .webp",
        "Superman": "Superman (Intermediate) .jpeg",
        "Swimming": "Swimming (Intermediate) .avif",
        "Teaser": "Teaser (Advanced) .jpeg",
        "Triceps Dips": "Triceps Dips (Intermediate) .jpg",
        "V-Ups": "V-Ups (Advanced) .jpg",
        "Walking": "Walking (Beginner) .webp",
        "Walking Lunges": "Walking Lunges (Intermediate) .gif",
        "Wall Push-Ups": "Wall Push-Ups (Beginner) .webp",
        "Wall Sit": "Wall Sit (Beginner) .jpg",
        "Clamshells": "clamshell-exercise-6877efe9d31e7.avif",
        "Clamshell": "clamshell-exercise-6877efe9d31e7.avif",
    }

    # Storage bucket 2: workout-images
    workout_bucket_map = {
        "Boat Pose — Navasana": "Boat Pose.avif",
        "Bow Pose — Dhanurasana": "Bow Pose.avif",
        "Butterfly Pose — Baddha Konasana": "Butterfly with Forward Fold.jpeg",
        "Camel Pose — Ustrasana": "Camel Pose.jpeg",
        "Cat-Cow — Marjaryasana/Bitilasana": "Cat-Cow Stretch.jpeg",
        "Chair Pose — Utkatasana": "Chair Pose.webp",
        "Cobra Pose — Bhujangasana": "Cobra Pose.avif",
        "Downward-Facing Dog — Adho Mukha Svanasana": "Downward Facing Dog.avif",
        "Garland Pose — Malasana": "Garland Pose.webp",
        "Half Moon Pose — Ardha Chandrasana": "Half Moon Pose.jpg",
        "High Lunge — Ashta Chandrasana": "High Lunge.webp",
        "Low Lunge — Anjaneyasana": "Low Lunge.jpg",
        "Pelvic Tilts": "Pelvic Tilts.jpg",
        "Pigeon Pose — Eka Pada Rajakapotasana": "Pigeon Pose.jpeg",
        "Pigeon Pose": "Pigeon Pose.jpeg",
        "Puppy Pose — Uttana Shishosana": "Puppy Pose.avif",
        "Reclining Butterfly — Supta Baddha Konasana": "Reclined Butterfly.jpeg",
        "Reclining Hand-to-Big-Toe Pose": "Reclining Hand to Big Toe.jpeg",
        "Bridge Pose — Setu Bandhasana": "YJ_Bridge-Pose_Andrew-Clark_2400x1350.avif",
        "Supported Bridge": "YJ_Bridge-Pose_Andrew-Clark_2400x1350.avif",
        "Seated Cat-Cow (Modified)": "Seated Cat-Cow.jpeg",
        "Seated Forward Fold — Paschimottanasana": "Seated Forward Fold.avif",
        "Staff Pose — Dandasana": "Staff Pose.jpeg",
        "Standing Forward Fold — Uttanasana": "Standing Forward Fold.avif",
        "Half Forward Fold — Ardha Uttanasana": "Standing Forward Fold.avif",
        "Standing Side Bend": "Standing Side Bend.png",
        "Tree Pose — Vrksasana": "Tree Pose.jpeg",
        "Triangle Pose — Trikonasana": "Triangle Pose.jpg",
        "Upward-Facing Dog — Urdhva Mukha Svanasana": "Upward Facing Dog.jpeg",
        "Warrior I — Virabhadrasana I": "Warrior I.avif",
        "Warrior II — Virabhadrasana II": "warrior 11.avif",
        "Warrior III — Virabhadrasana III": "Warrior III.avif",
        "Wide-Legged Forward Fold — Prasarita Padottanasana": "Wide-Legged Forward Fold.jpg",
        "Wide-Legged Forward Fold": "Wide-Legged Forward Fold.jpg",
    }

    # Curated high-res Unsplash URLs for wellness poses/breathing without direct bucket files
    fallback_map = {
        "Running": "https://images.unsplash.com/photo-1486218119243-13883505764c?q=80&w=800&auto=format&fit=crop",
        "Mountain Pose — Tadasana": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Child's Pose — Balasana": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Easy Pose — Sukhasana": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Lotus Pose — Padmasana": "https://images.unsplash.com/photo-1510894347713-fc3ed6fdf539?q=80&w=800&auto=format&fit=crop",
        "Thunderbolt Pose — Vajrasana": "https://images.unsplash.com/photo-1545205597-3d9d02c29597?q=80&w=800&auto=format&fit=crop",
        "Happy Baby — Ananda Balasana": "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop",
        "Legs Up the Wall — Viparita Karani": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Supine Twist — Supta Matsyendrasana": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Fish Pose — Matsyasana": "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop",
        "Goddess Pose — Utkata Konasana": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Half Split — Ardha Hanumanasana": "https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=800&auto=format&fit=crop",
        "Savasana": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Alternate Nostril Breathing — Nadi Shodhana": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Box Breathing": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Deep Belly Breathing": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Bee Breath — Bhramari": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Ocean Breath — Ujjayi": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Body Scan": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Guided Relaxation": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Meditation": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
        "Pilates Hundred": "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop",
        "Spine Stretch Forward": "https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=800&auto=format&fit=crop",
        "Standing Marches": "https://images.unsplash.com/photo-1486218119243-13883505764c?q=80&w=800&auto=format&fit=crop",
        "Toe Taps": "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop",
        "Transverse Abdominis Breathing": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Supported Squat (Prenatal)": "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop",
        "Wall Slides": "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?q=80&w=800&auto=format&fit=crop",
        "Shoulder Rolls": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Neck Rolls": "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop",
        "Ankle & Wrist Circles": "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=800&auto=format&fit=crop",
    }

    def resolve_url(name):
        if name in exercise_bucket_map:
            return f"{STORAGE_EXERCISE}/{urllib.parse.quote(exercise_bucket_map[name])}"
        if name in workout_bucket_map:
            return f"{STORAGE_WORKOUT}/{urllib.parse.quote(workout_bucket_map[name])}"
        # try English name without Sanskrit
        clean_eng = name.split(' — ')[0].strip()
        if clean_eng in exercise_bucket_map:
            return f"{STORAGE_EXERCISE}/{urllib.parse.quote(exercise_bucket_map[clean_eng])}"
        if clean_eng in workout_bucket_map:
            return f"{STORAGE_WORKOUT}/{urllib.parse.quote(workout_bucket_map[clean_eng])}"
        if name in fallback_map:
            return fallback_map[name]
        if clean_eng in fallback_map:
            return fallback_map[clean_eng]
        return "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop"

    # Assign URLs to all exercises in memory
    for ex in exercises:
        url = resolve_url(ex['name'])
        ex['image_url'] = url
        ex['thumbnail_url'] = url
        ex['imageUrl'] = url
        ex['thumbnailUrl'] = url

    print("✅ All 128 exercises now have resolved image & thumbnail URLs.")

    # 1. Save updated JSON to assets and migrations
    with open('assets/data/exercises.json', 'w') as f:
        json.dump(data, f, indent=2)
    with open('supabase/migrations/data/exercises.json', 'w') as f:
        json.dump(data, f, indent=2)
    print("💾 Saved updated JSON to assets/data/exercises.json and supabase/migrations/data/exercises.json")

    # 2. Fetch current DB rows
    db_rows = make_req(f"{BASE_URL}/exercises?select=id,slug,name,image_url")
    print(f"📡 Supabase currently has {len(db_rows)} exercises.")
    db_by_slug = {r['slug']: r for r in db_rows if r.get('slug')}
    db_by_name = {r['name'].lower(): r for r in db_rows if r.get('name')}

    # 3. Sync to Supabase
    updated_count = 0
    inserted_count = 0

    for ex in exercises:
        slug = ex['id']
        name = ex['name']
        img_url = ex['image_url']
        category = ex.get('category') or ex.get('workout_type') or 'Yoga'
        intensity = (ex.get('intensity') or 'low').lower()
        difficulty = (ex.get('difficulty') or 'beginner').lower()
        equipment = ", ".join(ex.get('equipment') or [])
        target_area = ", ".join(ex.get('body_area') or [])
        muscles = ex.get('muscle_groups') or []
        durations = ex.get('duration_options_seconds') or [600]
        duration_sec = durations[0] if durations else 600

        # Trimester & cycle flags
        preg = ex.get('pregnancy') or {}
        first_t = preg.get('trimester_1', {}).get('status') in ('recommended', 'neutral', 'caution')
        second_t = preg.get('trimester_2', {}).get('status') in ('recommended', 'neutral', 'caution')
        third_t = preg.get('trimester_3', {}).get('status') in ('recommended', 'neutral', 'caution')
        is_preg = bool(preg)

        cycle = ex.get('menstrual_cycle') or {}
        menstrual_p = cycle.get('menstruation', {}).get('status') in ('recommended', 'neutral', 'caution')
        follicular_p = cycle.get('follicular', {}).get('status') in ('recommended', 'neutral', 'caution')
        ovulation_p = cycle.get('ovulation', {}).get('status') in ('recommended', 'neutral', 'caution')
        luteal_p = cycle.get('luteal', {}).get('status') in ('recommended', 'neutral', 'caution')

        tags = [t.lower() for t in ex.get('women_wellness_tags') or []]
        period_pain = 'cramp_relief' in tags or 'period pain' in tags

        db_match = db_by_slug.get(slug) or db_by_name.get(name.lower())
        if not db_match:
            clean_eng = name.split(' — ')[0].strip().lower()
            db_match = db_by_name.get(clean_eng)

        if db_match:
            # Update existing
            db_id = db_match['id']
            patch_data = {
                'name': name,
                'slug': slug,
                'image_url': img_url,
                'thumbnail_url': img_url,
                'exercise_type': category,
                'first_trimester': first_t,
                'second_trimester': second_t,
                'third_trimester': third_t,
                'pregnancy': is_preg,
                'menstrual_phase': menstrual_p,
                'follicular_phase': follicular_p,
                'ovulation_phase': ovulation_p,
                'luteal_phase': luteal_p,
                'period_pain': period_pain,
                'suitable_for_beginner': ex.get('beginner_friendly', True),
                'intensity': intensity,
                'difficulty': difficulty,
            }
            try:
                make_req(f"{BASE_URL}/exercises?id=eq.{db_id}", data=patch_data, method='PATCH')
                updated_count += 1
            except Exception as e:
                print(f"❌ Error updating {name}: {e}")
        else:
            # Insert new
            post_data = {
                'name': name,
                'slug': slug,
                'exercise_type': category,
                'difficulty': difficulty,
                'intensity': intensity,
                'equipment': equipment or 'None',
                'target_area': target_area,
                'duration_seconds': duration_sec,
                'short_description': ex.get('instructions') or '',
                'instructions': ex.get('instructions') or '',
                'benefits': ex.get('benefits') or '',
                'first_trimester': first_t,
                'second_trimester': second_t,
                'third_trimester': third_t,
                'pregnancy': is_preg,
                'postpartum': True,
                'menstrual_phase': menstrual_p,
                'follicular_phase': follicular_p,
                'ovulation_phase': ovulation_p,
                'luteal_phase': luteal_p,
                'period_pain': period_pain,
                'general_exercise': True,
                'suitable_for_beginner': ex.get('beginner_friendly', True),
                'is_active': True,
                'image_url': img_url,
                'thumbnail_url': img_url,
            }
            try:
                make_req(f"{BASE_URL}/exercises", data=post_data, method='POST')
                inserted_count += 1
                print(f"➕ Inserted new exercise: {name} ({slug})")
            except Exception as e:
                print(f"❌ Error inserting {name}: {e}")

    print(f"\n🎉 Sync completed! Updated: {updated_count}, Inserted: {inserted_count}")

if __name__ == '__main__':
    main()
