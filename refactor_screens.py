import os
import shutil

# mapping of old path relative to lib/ to new path relative to lib/
mapping = {
    'screens/login_screen.dart': 'features/auth/act_login.dart',
    'screens/onboarding_screen.dart': 'features/auth/act_onboarding.dart',
    'screens/shell_screen.dart': 'features/home/act_shell.dart',
    'screens/home_tab.dart': 'features/home/frag_home.dart',
    'screens/daily_activities_screen.dart': 'features/home/act_daily_activities.dart',
    'screens/routine_detail_screen.dart': 'features/home/act_routine_detail.dart',
    'screens/profile_screen.dart': 'features/profile/act_profile.dart',
    'screens/my_details_screen.dart': 'features/profile/act_my_details.dart',
    'screens/cycle_tab.dart': 'features/cycle/frag_cycle.dart',
    'screens/cycle_insights_screen.dart': 'features/cycle/act_cycle_insights.dart',
    'screens/day_details_screen.dart': 'features/cycle/act_day_details.dart',
    'screens/daily_health_log_screen.dart': 'features/cycle/act_daily_health_log.dart',
    'screens/mood_checkin_screen.dart': 'features/cycle/act_mood_checkin.dart',
    'screens/pregnancy_hub_screen.dart': 'features/pregnancy/act_pregnancy_hub.dart',
    'screens/pregnancy_info_screen.dart': 'features/pregnancy/act_pregnancy_info.dart',
    'screens/all_pregnancy_sessions_screen.dart': 'features/pregnancy/act_all_pregnancy_sessions.dart',
    'screens/pregnancy_session_details_screen.dart': 'features/pregnancy/act_pregnancy_session_details.dart',
    'screens/journal_tab.dart': 'features/journal/frag_journal.dart',
    'screens/analysis_tab.dart': 'features/analysis/frag_analysis.dart',
    'screens/weight_analytics_screen.dart': 'features/analysis/act_weight_analytics.dart',
    'screens/self_care_tab.dart': 'features/self_care/frag_self_care.dart',
    'screens/habits_screen.dart': 'features/self_care/act_habits.dart',
    'screens/shop_tab.dart': 'features/shop/frag_shop.dart',
    'screens/saved_products_screen.dart': 'features/shop/act_saved_products.dart',
    'screens/squad_tab.dart': 'features/squad/frag_squad.dart',
    'screens/reminders_screen.dart': 'features/reminders/act_reminders.dart',
    'screens/add_reminder_screen.dart': 'features/reminders/act_add_reminder.dart',
    'screens/doctor_list_screen.dart': 'features/doctors/act_doctor_list.dart',
    'screens/doctor_details_screen.dart': 'features/doctors/act_doctor_details.dart',
    'screens/yoga/yoga_home_screen.dart': 'features/yoga/act_yoga_home.dart',
    'screens/yoga/pregnancy_yoga_program_screen.dart': 'features/yoga/act_pregnancy_yoga_program.dart',
    'screens/yoga/pregnancy_yoga_week_screen.dart': 'features/yoga/act_pregnancy_yoga_week.dart',
    'screens/yoga/workout_player_screen.dart': 'features/yoga/act_workout_player.dart',
    'screens/yoga/workout_summary_screen.dart': 'features/yoga/act_workout_summary.dart',
    'screens/yoga/yoga_category_detail_screen.dart': 'features/yoga/act_yoga_category_detail.dart',
    'screens/yoga/yoga_phase_detail_screen.dart': 'features/yoga/act_yoga_phase_detail.dart',
}

base_dir = 'lib'

# Create target directories
for new_path in mapping.values():
    os.makedirs(os.path.join(base_dir, os.path.dirname(new_path)), exist_ok=True)

# Move files
for old_path, new_path in mapping.items():
    old_full_path = os.path.join(base_dir, old_path)
    new_full_path = os.path.join(base_dir, new_path)
    if os.path.exists(old_full_path):
        shutil.move(old_full_path, new_full_path)
        print(f'Moved: {old_path} -> {new_path}')
    else:
        print(f'Warning: Not found {old_path}')

# Now we need to update all dart files in the lib directory
def process_imports(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    new_content = content
    # First handle package imports: package:bloom/screens/xyz.dart -> package:bloom/features/...
    for old_p, new_p in mapping.items():
        old_pkg_import = f"package:bloom/{old_p}"
        new_pkg_import = f"package:bloom/{new_p}"
        new_content = new_content.replace(old_pkg_import, new_pkg_import)
    
    # Then handle relative imports.
    import re
    
    def replacer(match):
        import_stmt = match.group(0)
        import_path = match.group(1)
        
        if import_path.startswith('package:'):
            return import_stmt
            
        file_dir = os.path.dirname(file_path)
        abs_import_path = os.path.normpath(os.path.join(file_dir, import_path))
        
        for old_p, new_p in mapping.items():
            old_abs = os.path.normpath(os.path.join(base_dir, old_p))
            if abs_import_path == old_abs:
                new_abs_target = os.path.normpath(os.path.join(base_dir, new_p))
                new_rel_import = os.path.relpath(new_abs_target, os.path.dirname(file_path))
                new_rel_import = new_rel_import.replace(os.sep, '/')
                if not new_rel_import.startswith('.'):
                    new_rel_import = './' + new_rel_import
                    
                if new_rel_import.startswith('./') and '/' not in new_rel_import[2:]:
                    new_rel_import = new_rel_import[2:]
                    
                return import_stmt.replace(import_path, new_rel_import)
                
        return import_stmt

    new_content = re.sub(r"import\s+['\"]([^'\"]+)['\"]", replacer, new_content)

    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f'Updated imports in {file_path}')

for root, _, files in os.walk(base_dir):
    for f in files:
        if f.endswith('.dart'):
            process_imports(os.path.join(root, f))

print("Done refactoring!")
