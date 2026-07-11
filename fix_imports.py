import os
import re

mapping = {
    'login_screen.dart': 'features/auth/act_login.dart',
    'onboarding_screen.dart': 'features/auth/act_onboarding.dart',
    'shell_screen.dart': 'features/home/act_shell.dart',
    'home_tab.dart': 'features/home/frag_home.dart',
    'daily_activities_screen.dart': 'features/home/act_daily_activities.dart',
    'routine_detail_screen.dart': 'features/home/act_routine_detail.dart',
    'profile_screen.dart': 'features/profile/act_profile.dart',
    'my_details_screen.dart': 'features/profile/act_my_details.dart',
    'cycle_tab.dart': 'features/cycle/frag_cycle.dart',
    'cycle_insights_screen.dart': 'features/cycle/act_cycle_insights.dart',
    'day_details_screen.dart': 'features/cycle/act_day_details.dart',
    'daily_health_log_screen.dart': 'features/cycle/act_daily_health_log.dart',
    'mood_checkin_screen.dart': 'features/cycle/act_mood_checkin.dart',
    'pregnancy_hub_screen.dart': 'features/pregnancy/act_pregnancy_hub.dart',
    'pregnancy_info_screen.dart': 'features/pregnancy/act_pregnancy_info.dart',
    'all_pregnancy_sessions_screen.dart': 'features/pregnancy/act_all_pregnancy_sessions.dart',
    'pregnancy_session_details_screen.dart': 'features/pregnancy/act_pregnancy_session_details.dart',
    'journal_tab.dart': 'features/journal/frag_journal.dart',
    'analysis_tab.dart': 'features/analysis/frag_analysis.dart',
    'weight_analytics_screen.dart': 'features/analysis/act_weight_analytics.dart',
    'self_care_tab.dart': 'features/self_care/frag_self_care.dart',
    'habits_screen.dart': 'features/self_care/act_habits.dart',
    'shop_tab.dart': 'features/shop/frag_shop.dart',
    'saved_products_screen.dart': 'features/shop/act_saved_products.dart',
    'squad_tab.dart': 'features/squad/frag_squad.dart',
    'reminders_screen.dart': 'features/reminders/act_reminders.dart',
    'add_reminder_screen.dart': 'features/reminders/act_add_reminder.dart',
    'doctor_list_screen.dart': 'features/doctors/act_doctor_list.dart',
    'doctor_details_screen.dart': 'features/doctors/act_doctor_details.dart',
    'yoga_home_screen.dart': 'features/yoga/act_yoga_home.dart',
    'pregnancy_yoga_program_screen.dart': 'features/yoga/act_pregnancy_yoga_program.dart',
    'pregnancy_yoga_week_screen.dart': 'features/yoga/act_pregnancy_yoga_week.dart',
    'workout_player_screen.dart': 'features/yoga/act_workout_player.dart',
    'workout_summary_screen.dart': 'features/yoga/act_workout_summary.dart',
    'yoga_category_detail_screen.dart': 'features/yoga/act_yoga_category_detail.dart',
    'yoga_phase_detail_screen.dart': 'features/yoga/act_yoga_phase_detail.dart',
}

base_dir = 'lib'

def process_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    def replacer(match):
        stmt = match.group(0)
        path = match.group(1)
        
        if path.startswith('package:'):
            return stmt
            
        filename = os.path.basename(path)
        if filename in mapping:
            # We found an import that needs to be updated
            target_rel_to_lib = mapping[filename]
            target_abs = os.path.join(base_dir, target_rel_to_lib)
            file_dir = os.path.dirname(file_path)
            new_rel = os.path.relpath(target_abs, file_dir).replace(os.sep, '/')
            if not new_rel.startswith('.'):
                new_rel = './' + new_rel
            if new_rel.startswith('./') and '/' not in new_rel[2:]:
                new_rel = new_rel[2:]
            return f"import '{new_rel}';"
        return stmt

    new_content = re.sub(r"import\s+['\"]([^'\"]+)['\"];", replacer, content)
    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Updated imports in {file_path}")

for root, _, files in os.walk(base_dir):
    for f in files:
        if f.endswith('.dart'):
            process_file(os.path.join(root, f))
