import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/pregnancy_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

class PostpartumDailyLogScreen extends StatefulWidget {
  const PostpartumDailyLogScreen({Key? key}) : super(key: key);

  @override
  State<PostpartumDailyLogScreen> createState() =>
      _PostpartumDailyLogScreenState();
}

class _PostpartumDailyLogScreenState extends State<PostpartumDailyLogScreen> {
  // Simple form state for postpartum logging
  double _painLevel = 0.0;
  String _bleeding = "Light";
  String _mood = "Okay";
  bool _isSaving = false;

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
          "Recovery Log",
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
              "Pain Level",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _painLevel,
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: BloomColors.primary,
              label: _painLevel.round().toString(),
              onChanged: (val) => setState(() => _painLevel = val),
            ),
            const SizedBox(height: 24),
            Text(
              "Bleeding",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["None", "Light", "Medium", "Heavy"].map((b) {
                return ChoiceChip(
                  label: Text(b),
                  selected: _bleeding == b,
                  onSelected: (selected) {
                    if (selected) setState(() => _bleeding = b);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              "Mood",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    "Happy",
                    "Okay",
                    "Tired",
                    "Anxious",
                    "Sad",
                    "Overwhelmed",
                  ].map((m) {
                    return ChoiceChip(
                      label: Text(m),
                      selected: _mood == m,
                      onSelected: (selected) {
                        if (selected) setState(() => _mood = m);
                      },
                    );
                  }).toList(),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final saved = await context
                            .read<BloomState>()
                            .savePostpartumDailyLog(
                              painLevel: _painLevel.round(),
                              bleeding: _bleeding,
                              mood: _mood,
                            );
                        if (!mounted || !context.mounted) return;
                        setState(() => _isSaving = false);
                        if (saved) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Recovery log saved!"),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Could not save recovery log. Please try again.",
                              ),
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  "Save Log",
                  style: TextStyle(
                    fontSize: 16,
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
