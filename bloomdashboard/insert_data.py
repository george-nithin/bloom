import requests
import json
import os

url = "https://mzlrqjlcoyczztpkqikb.supabase.co/rest/v1/educational_guides"
key = "sb_secret_DkTv506OEr2cpCS-vv1S_w_NEm28EyB"

headers = {
    "apikey": key,
    "Authorization": f"Bearer {key}",
    "Content-Type": "application/json",
    "Prefer": "return=minimal"
}

markdown_content = """# Understanding Your Body Rhythm
### A Complete Guide to the Menstrual Cycle and Its Four Phases

*This guide is written to help you get to know your own natural rhythm — what's happening in your body, your mood, your energy, and your needs across the month — so you can work with your cycle instead of against it.*

> **How to use this guide:** Your cycle is personal. The ranges and patterns below are common, well-documented tendencies — not fixed rules. Use this as a starting map, then adjust it based on what you actually notice in your own body over 2–3 months of paying attention. If anything ever feels severely painful, disruptive to daily life, or "not right" for you, talk to a doctor or gynecologist — this guide is educational, not a medical diagnosis.

---

## Part 1: The Basics

A menstrual cycle is counted from **Day 1** (the first day of bleeding) up to the day before your next period starts.

- **Average cycle length:** ~28 days, with a normal healthy range of **21–35 days** (21–45 days in teens).
- **The Engine:** Your cycle is driven by the rise and fall of key hormones — primarily **Estrogen** (which builds things up), **Progesterone** (which stabilizes and calms), **FSH** (Follicle-Stimulating Hormone), and **LH** (Luteinizing Hormone).
- **The Goal:** Every cycle, your body prepares to potentially grow a human. When that doesn’t happen, it resets. 

---

## Part 2: The Four Phases

Think of your cycle like the four seasons of the year. Each has its own distinct environment, energy, and needs.

### 1. The Menstrual Phase (The "Winter")
**When it happens:** Days 1–5 (roughly) 
**What’s happening inside:** All your hormone levels (estrogen and progesterone) drop to their lowest point. This sudden drop signals the uterus to shed its lining. 

**How you might feel:**
- **Energy:** Low. You might feel tired, withdrawn, or crave extra sleep. 
- **Mood:** Reflective, quiet, intuitive. Some people feel relief as PMS symptoms fade.
- **Physical:** Cramping, lower back ache, pelvic heaviness, breast tenderness. 

**How to support yourself:**
- **Rest:** This is not the time to push through exhaustion. Go to bed early.
- **Movement:** Keep it gentle. Stretching, walking, restorative yoga. Avoid high-intensity workouts on heavy flow days.
- **Food:** Warm, comforting, nutrient-dense foods. Think soups, stews, root vegetables. Replenish iron with dark leafy greens, beans, or red meat. 

### 2. The Follicular Phase (The "Spring")
**When it happens:** Days 6–13 (roughly)
**What’s happening inside:** Your pituitary gland releases FSH to stimulate the ovaries to grow follicles (sacs containing eggs). As follicles grow, they produce **Estrogen**, which starts thickening the uterine lining again.

**How you might feel:**
- **Energy:** Rising. You feel lighter, more refreshed, and ready to take on new things.
- **Mood:** Optimistic, creative, outgoing, focused. Brain fog lifts.
- **Physical:** Skin might clear up and look glowing. You feel stronger and more resilient.

**How to support yourself:**
- **Work/Life:** Great time for brainstorming, starting new projects, and socializing. 
- **Movement:** Capitalize on rising energy. Running, hiking, strength training, dancing.
- **Food:** Lighter, vibrant, fresh foods. Salads, fermented foods, lean proteins, and complex carbs to fuel your activity.

### 3. The Ovulation Phase (The "Summer")
**When it happens:** Around Day 14 (but can vary widely!)
**What’s happening inside:** Estrogen peaks, triggering a surge in **LH**, which causes the dominant follicle to burst and release a mature egg. This is your fertile window. The egg lives for 12–24 hours, but sperm can survive in the reproductive tract for up to 5 days beforehand.

**How you might feel:**
- **Energy:** Peak! You might feel electric, confident, and highly social.
- **Mood:** Magnetic, communicative, outwardly focused. (Some people feel a slight pinch of pain on one side of their pelvis, called *mittelschmerz*). 
- **Physical:** Heightened libido. Cervical fluid becomes wet, slippery, and clear (like raw egg white) to help sperm travel.

**How to support yourself:**
- **Work/Life:** Schedule important meetings, dates, presentations, or difficult conversations. Your communication skills are sharpest here.
- **Movement:** High-intensity workouts, group fitness classes, anything that lets you burn off extra energy.
- **Food:** Raw veggies, fiber-rich foods (to help clear excess estrogen), seeds, and lighter meals. 

### 4. The Luteal Phase (The "Autumn")
**When it happens:** Days 15–28 (the longest phase, lasting 10–14 days)
**What’s happening inside:** The ruptured follicle transforms into the *corpus luteum*, which pumps out **Progesterone**. Progesterone is the "calming" hormone; it stabilizes the uterine lining and acts like a natural sedative in the brain. If you don't get pregnant, the corpus luteum breaks down, progesterone drops sharply, and PMS begins. 

**How you might feel (Early Luteal):**
- Still feeling okay, but energy starts to level out and shift inward. You feel more inclined to wrap things up rather than start new things.

**How you might feel (Late Luteal / PMS):**
- **Energy:** Declining. You may feel sluggish or unmotivated. 
- **Mood:** Sensitive, irritable, anxious, or critical. (This is when your "inner critic" gets loud). 
- **Physical:** Bloating, breast swelling/tenderness, headaches, changes in digestion, acne breakouts, food cravings (especially carbs and sugar). 

**How to support yourself:**
- **Work/Life:** Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.
- **Movement:** Transition from intense cardio to Pilates, strength training, and eventually yoga or walking as your period approaches.
- **Food:** Complex carbohydrates (sweet potatoes, brown rice) to support serotonin levels and stabilize mood. Magnesium-rich foods (dark chocolate, spinach, nuts) to help with cramping and anxiety. Reduce caffeine and salt if you are prone to anxiety or breast tenderness.

---

## A Note on Tracking 
Your cycle is your body's fifth vital sign. When you track it, you aren't just predicting your period; you are learning your own personal baseline. Pay attention to how you feel, and over time, you’ll see the patterns emerge."""

data = {
    "title": "Understanding Your Body Rhythm",
    "category": "Cycle Health",
    "content": markdown_content
}

response = requests.post(url, headers=headers, json=data)

if response.status_code in [200, 201]:
    print("Successfully inserted educational guide.")
else:
    print(f"Failed to insert: {response.status_code} {response.text}")
