import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/pregnancy_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

class PostpartumMoodScreen extends StatefulWidget {
  const PostpartumMoodScreen({Key? key}) : super(key: key);

  @override
  State<PostpartumMoodScreen> createState() => _PostpartumMoodScreenState();
}

class _PostpartumMoodScreenState extends State<PostpartumMoodScreen> {
  String? _selectedMood;
  bool _isSaving = false;

  final List<Map<String, String>> _moods = [
    {"label": "Joyful", "emoji": "😊"},
    {"label": "Overwhelmed", "emoji": "🤯"},
    {"label": "Baby Blues", "emoji": "😢"},
    {"label": "Exhausted", "emoji": "🥱"},
    {"label": "Anxious", "emoji": "😰"},
    {"label": "Supported", "emoji": "🫂"},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PregnancyState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Mental Health Check-in",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "How are you feeling today?",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "The postpartum period brings a wave of new emotions. It's okay not to be okay.",
              style: TextStyle(fontSize: 16, color: BloomColors.textMuted),
            ),
            const SizedBox(height: 32),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: _moods.length,
              itemBuilder: (context, index) {
                final mood = _moods[index];
                final isSelected = _selectedMood == mood["label"];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMood = mood["label"];
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? BloomColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? BloomColors.primary
                            : Colors.transparent,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.primary.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          mood["emoji"]!,
                          style: const TextStyle(fontSize: 40),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          mood["label"]!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : BloomColors.textDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            if (_selectedMood != null)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: _isSaving
                      ? null
                      : () async {
                          setState(() => _isSaving = true);
                          final saved = await context
                              .read<BloomState>()
                              .logMood(
                                mood: _selectedMood!,
                                energy: 3,
                                stress: 3,
                                sleep: 3,
                                notes: 'Postpartum mental health check-in',
                              );
                          if (!mounted || !context.mounted) return;
                          setState(() => _isSaving = false);
                          if (saved) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  "Mood logged successfully. Take care of yourself ❤️",
                                ),
                                backgroundColor: BloomColors.primary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            );
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Could not save your check-in. Please try again.",
                                ),
                              ),
                            );
                          }
                        },
                  child: Text(
                    "Save Check-in",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
