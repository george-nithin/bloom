import re
import json

def parse_data(text):
    weeks_data = []
    
    # Split text into weeks based on "Bloom Pregnancy Knowledge Base" and "Week X"
    week_blocks = re.split(r'Bloom Pregnancy Knowledge Base\s*\n\s*Week \d+', text)
    
    # week_blocks[0] is usually empty or intro
    for i, block in enumerate(week_blocks[1:], start=1):
        week = i
        
        # We need to extract the fields
        def extract(pattern, default=""):
            m = re.search(pattern, block, re.IGNORECASE | re.DOTALL)
            if m:
                return m.group(1).strip()
            return default
            
        def extract_list(start_pattern, next_pattern):
            # Extract bullet points between start_pattern and next_pattern
            # This is a simple regex that captures everything between start_pattern and next_pattern
            # and then finds lines starting with '●'
            full_pattern = start_pattern + r'\s*(.*?)\s*' + next_pattern
            m = re.search(full_pattern, block, re.IGNORECASE | re.DOTALL)
            if m:
                content = m.group(1)
                items = re.findall(r'●\s*(.*?)(?=\n|$)', content)
                return [item.strip() for item in items]
            return []

        fruit_size = extract(r'Baby Size:\s*(.*?)\n')
        # Simple fruit emoji mapping or just leave it empty and fix manually if needed.
        # Length and weight
        length = extract(r'Estimated Length:\s*(.*?)\n')
        weight = extract(r'Estimated Weight:\s*(.*?)\n')
        
        # Clean length and weight (just taking the string is fine, the table says decimal but text might be "41-42 cm" etc.)
        # Oh wait, the table says:
        # baby_length_cm    decimal(5,2),
        # baby_weight_g     decimal(7,2),
        # So we need to parse out the numbers.
        l_match = re.search(r'([\d.]+)', length)
        w_match = re.search(r'([\d.]+)', weight)
        l_val = l_match.group(1) if l_match else "0"
        
        w_val = w_match.group(1) if w_match else "0"
        if "kg" in weight.lower() or "kilogram" in weight.lower():
            try:
                w_val = str(float(w_val) * 1000)
            except:
                pass

        # Text Sections
        overview = extract(r'1\.\s*Overview\s*\n\s*Heading\s*\n(.*?)\n\s*Description\s*\n(.*?)\n\s*2\.', " ")
        overview_text = ""
        m_overview = re.search(r'1\.\s*Overview\s*Heading\s*(.*?)\s*Description\s*(.*?)\s*2\.', block, re.IGNORECASE | re.DOTALL)
        if m_overview:
            overview_text = m_overview.group(1).strip() + "\n\n" + m_overview.group(2).strip()
            
        baby_dev = ""
        m_baby_dev = re.search(r'2\.\s*Baby Development.*?\s*Heading\s*(.*?)\s*Description\s*(.*?)\s*(?:Key Milestones|3\.)', block, re.IGNORECASE | re.DOTALL)
        if m_baby_dev:
             baby_dev = m_baby_dev.group(1).strip() + "\n\n" + m_baby_dev.group(2).strip()
             
        mothers_body = ""
        m_mothers = re.search(r'3\.\s*Mother\'s Body.*?\s*Heading\s*(.*?)\s*Description\s*(.*?)\s*(?:What\'s Normal|4\.)', block, re.IGNORECASE | re.DOTALL)
        if m_mothers:
             mothers_body = m_mothers.group(1).strip() + "\n\n" + m_mothers.group(2).strip()

        hormones = ""
        m_hormones = re.search(r'4\.\s*Hormonal Changes.*?\s*Heading\s*(.*?)\s*Description\s*(.*?)\s*(?:5\.|$)', block, re.IGNORECASE | re.DOTALL)
        if m_hormones:
            hormones = m_hormones.group(1).strip() + "\n\n" + m_hormones.group(2).strip()
            
        symptoms = extract_list(r'5\.\s*Common Symptoms.*?\n\s*(?:Common Symptoms|Common symptoms include:)\s*\n', r'(?:Why It Happens|Relief Tips|6\.)')
        
        nutrition = ""
        m_nut = re.search(r'6\.\s*Nutrition.*?\s*Heading\s*(.*?)\s*(?:Best Foods|7\.)', block, re.IGNORECASE | re.DOTALL)
        if m_nut:
            nutrition = m_nut.group(1).strip()
            
        exercise = ""
        m_ex = re.search(r'7\.\s*Exercise.*?\s*Heading\s*(.*?)\s*(?:Recommended Activities|Duration|8\.)', block, re.IGNORECASE | re.DOTALL)
        if m_ex:
            exercise = m_ex.group(1).strip()
            
        sleep = ""
        m_sleep = re.search(r'8\.\s*Sleep.*?\s*Heading\s*(.*?)\s*(?:Best Sleeping Position|Sleep Tips|9\.)', block, re.IGNORECASE | re.DOTALL)
        if m_sleep:
            sleep = m_sleep.group(1).strip()
            
        mental_health = ""
        m_mh = re.search(r'9\.\s*Mental Health.*?\s*Heading\s*(.*?)\s*(?:Mood Changes|Stress Management|10\.)', block, re.IGNORECASE | re.DOTALL)
        if m_mh:
            mental_health = m_mh.group(1).strip()
            
        sex_and_intimacy = ""
        m_sex = re.search(r'10\.\s*Sex & Intimacy.*?\s*(?:Is Sex Safe\?)\s*(.*?)\s*(?:Is Masturbation Safe\?|When to Avoid Intimacy|Partner Advice|11\.)', block, re.IGNORECASE | re.DOTALL)
        if m_sex:
            sex_and_intimacy = m_sex.group(1).strip()

        lifestyle = ""
        m_life = re.search(r'11\.\s*Lifestyle\s*(.*?)\s*12\.', block, re.IGNORECASE | re.DOTALL)
        if m_life:
            lifestyle = m_life.group(1).strip()
            
        medical_care = ""
        m_med = re.search(r'12\.\s*Medical Care.*?\s*(.*?)\s*13\.', block, re.IGNORECASE | re.DOTALL)
        if m_med:
            medical_care = m_med.group(1).strip()
            
        special_conditions = ""
        m_spec = re.search(r'13\.\s*Special Conditions\s*(.*?)\s*14\.', block, re.IGNORECASE | re.DOTALL)
        if m_spec:
            special_conditions = m_spec.group(1).strip()
            
        checklist = extract_list(r'14\.\s*Daily Checklist.*?\n', r'15\.')
        shopping = extract_list(r'15\.\s*Shopping Suggestions.*?\n', r'16\.')
        
        partner_tips = ""
        m_partner = re.search(r'16\.\s*Partner Tips.*?\n(.*?)17\.', block, re.IGNORECASE | re.DOTALL)
        if m_partner:
            partner_tips = m_partner.group(1).strip()
            
        # faqs
        faq_text = extract(r'17\.\s*FAQs\s*(.*?)\s*18\.')
        faqs = []
        if faq_text:
            qs = re.findall(r'Q:\s*(.*?)\n(?:A:\s*)?(.*?)(?=Q:|$)', faq_text, re.IGNORECASE | re.DOTALL)
            for q, a in qs:
                faqs.append({"q": q.strip(), "a": a.strip()})
                
        # myths
        myth_text = extract(r'18\.\s*Myth vs Fact\s*(.*?)\s*19\.')
        myths = []
        if myth_text:
            ms = re.findall(r'Myth:\s*(.*?)\nFact:\s*(.*?)(?=Myth:|$)', myth_text, re.IGNORECASE | re.DOTALL)
            for m, f in ms:
                myths.append({"myth": m.strip(), "fact": f.strip()})
                
        red_flags = extract_list(r'19\.\s*Red Flags.*?\n(?:Seek immediate medical attention if you experience:\s*)?\n', r'20\.')
        
        # Clean text
        def clean_sql(t):
            if not t: return "NULL"
            return "'" + str(t).replace("'", "''") + "'"
            
        def clean_json(j):
            return "'" + json.dumps(j).replace("'", "''") + "'::jsonb"

        weeks_data.append(f"""INSERT INTO pregnancy_week_details (
    week_number, fruit_size_name, fruit_emoji, baby_length_cm, baby_weight_g,
    overview, baby_development, mothers_body, hormones,
    nutrition, exercise, sleep, mental_health, sex_and_intimacy,
    lifestyle, medical_care, special_conditions, partner_tips,
    symptoms, checklist, shopping, red_flags, faq, myth_vs_fact
) VALUES (
    {week}, {clean_sql(fruit_size)}, '🍎', {l_val}, {w_val},
    {clean_sql(overview_text)}, {clean_sql(baby_dev)}, {clean_sql(mothers_body)}, {clean_sql(hormones)},
    {clean_sql(nutrition)}, {clean_sql(exercise)}, {clean_sql(sleep)}, {clean_sql(mental_health)}, {clean_sql(sex_and_intimacy)},
    {clean_sql(lifestyle)}, {clean_sql(medical_care)}, {clean_sql(special_conditions)}, {clean_sql(partner_tips)},
    {clean_json(symptoms)}, {clean_json(checklist)}, {clean_json(shopping)}, {clean_json(red_flags)}, {clean_json(faqs)}, {clean_json(myths)}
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
""")

    return weeks_data

if __name__ == '__main__':
    with open('pregnancy_data_full.txt', 'r') as f:
        text = f.read()
    
    statements = parse_data(text)
    
    with open('seed_pregnancy_weeks.sql', 'w') as f:
        f.write("-- Seed file generated from PDF\n\n")
        f.write("\n".join(statements))
        f.write("\n")
        
    print(f"Generated {len(statements)} insert statements.")
