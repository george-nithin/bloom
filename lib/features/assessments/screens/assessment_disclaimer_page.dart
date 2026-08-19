// lib/features/assessments/screens/assessment_disclaimer_page.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../models/assessment_config.dart';
import 'assessment_chat_page.dart';

import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class AssessmentDisclaimerPage extends StatefulWidget {
  final AssessmentConfig config;

  const AssessmentDisclaimerPage({Key? key, required this.config}) : super(key: key);

  @override
  State<AssessmentDisclaimerPage> createState() => _AssessmentDisclaimerPageState();
}

class _AssessmentDisclaimerPageState extends State<AssessmentDisclaimerPage> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BloomColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.medical_information_rounded,
                    size: 48,
                    color: BloomColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Medical Disclaimer',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 24),
              
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? const Color(0xFF3A3A5A) : const Color(0xFFEDE8F5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DisclaimerBullet(
                      text: 'This assessment is intended for educational purposes only.',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    _DisclaimerBullet(
                      text: 'It is NOT a medical diagnosis.',
                      isDark: isDark,
                      isBold: true,
                    ),
                    const SizedBox(height: 16),
                    _DisclaimerBullet(
                      text: widget.config.disclaimerText ?? 'Only a qualified healthcare professional can diagnose conditions through clinical evaluation.',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    _DisclaimerBullet(
                      text: 'If you experience severe pain, heavy bleeding, dizziness, or other emergency symptoms, seek immediate medical care.',
                      isDark: isDark,
                      isWarning: true,
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              GestureDetector(
                onTap: () {
                  setState(() {
                    _agreed = !_agreed;
                  });
                },
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _agreed ? BloomColors.primary : Colors.transparent,
                        border: Border.all(
                          color: _agreed 
                              ? BloomColors.primary 
                              : (isDark ? Colors.white54 : Colors.black38),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: _agreed
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'I understand this is not a medical diagnosis.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : BloomColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              Opacity(
                opacity: _agreed ? 1.0 : 0.5,
                child: BloomDarkButton(
                  label: 'Continue',
                  onPressed: _agreed
                      ? () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AssessmentChatPage(config: widget.config, ),
                            ),
                          );
                        }
                      : null,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisclaimerBullet extends StatelessWidget {
  final String text;
  final bool isDark;
  final bool isBold;
  final bool isWarning;

  const _DisclaimerBullet({
    required this.text,
    required this.isDark,
    this.isBold = false,
    this.isWarning = false});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    Color textColor = isDark ? Colors.white70 : BloomColors.textDark;
    if (isWarning) textColor = const Color(0xFFE57373);
    if (isBold && !isWarning) textColor = isDark ? Colors.white : Colors.black;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isWarning ? const Color(0xFFE57373) : BloomColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
              color: textColor,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
