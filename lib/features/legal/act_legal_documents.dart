import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/bloom_theme.dart';

class _LegalSection {
  final String title;
  final String body;

  const _LegalSection({required this.title, required this.body});
}

class _LegalDocumentScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final String updatedDate;
  final IconData headerIcon;
  final List<_LegalSection> sections;

  const _LegalDocumentScaffold({
    required this.title,
    required this.subtitle,
    required this.updatedDate,
    required this.headerIcon,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: BloomColors.textDark,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: BloomColors.textDark,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFD1E2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(headerIcon, color: BloomColors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subtitle,
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Last updated: $updatedDate',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: const Color(0xFF6B5B64),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...sections.map(
            (s) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF3E4EE)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.025),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.body,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      color: const Color(0xFF5D4F5A),
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalDocumentScaffold(
      title: 'Terms of Use',
      subtitle: 'Bloom Wellness Terms & Guidelines',
      updatedDate: 'December 2026',
      headerIcon: Icons.description_outlined,
      sections: [
        _LegalSection(
          title: '1. Acceptance of Terms',
          body:
              'By creating an account or using Bloom, you agree to these Terms of Use and our Privacy Policy. If you do not agree, please do not use the application.',
        ),
        _LegalSection(
          title: '2. Medical Disclaimer (Important)',
          body:
              'Bloom is a personal wellness, cycle-tracking, and educational companion. Bloom is NOT a medical device, diagnostic tool, or method of contraception. Predictions for periods, ovulation, fertility windows, pregnancy milestones, and self-assessment results are estimates only and must never replace professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider for medical concerns.',
        ),
        _LegalSection(
          title: '3. Account & Eligibility',
          body:
              'You are responsible for maintaining the confidentiality of your login credentials and for the accuracy of the information you log. You may sign out or request account deletion at any time.',
        ),
        _LegalSection(
          title: '4. Partner Mode & Shared Access',
          body:
              'Partner Mode is strictly opt-in. Individual accounts may only pair with Partner accounts using a unique pairing code. You control which health categories are shared and may pause sharing or disconnect your partner at any moment.',
        ),
        _LegalSection(
          title: '5. Subscriptions & Features',
          body:
              'Certain premium wellness features may require an active subscription. Subscription terms, renewal schedules, and cancellation options are managed transparently through your app store account settings.',
        ),
        _LegalSection(
          title: '6. Acceptable Use & Intellectual Property',
          body:
              'Bloom’s original designs, guides, software, and other proprietary content '
              'are owned by Bloom or licensed to Bloom. Third-party illustrations '
              'remain owned by their respective rights holders and are available '
              'under the individual licenses identified in Illustration Credits '
              '(Profile > Other > Illustration Credits). Where a standalone cover '
              'has been adapted under a Creative Commons Attribution-ShareAlike '
              'license, the adapted artwork is offered under that same applicable '
              'license via its public artwork link in Illustration Credits. '
              'Bloom imposes no additional restrictions on the rights granted '
              'by that license for that artwork. This does not grant rights in '
              'Bloom’s software, article text, branding, trademarks, other '
              'proprietary content, or user data. You agree not to misuse, '
              'reverse-engineer, or attempt unauthorized access to other users’ '
              'accounts or data.',
        ),
        _LegalSection(
          title: '7. Contact Us',
          body:
              'For questions about these Terms of Use, please reach out to support@bloomwellness.app.',
        ),
      ],
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalDocumentScaffold(
      title: 'Privacy Policy',
      subtitle: 'Your Body. Your Data. Always Protected.',
      updatedDate: 'December 2026',
      headerIcon: Icons.shield_outlined,
      sections: [
        _LegalSection(
          title: '1. Our Privacy Promise',
          body:
              'We believe reproductive and personal health data is deeply private. Bloom NEVER sells, rents, or trades your personal health logs, cycle history, pregnancy details, or diary entries to advertisers or third-party data brokers.',
        ),
        _LegalSection(
          title: '2. Data You Choose to Log',
          body:
              'Depending on the features you use, Bloom stores the information you voluntarily enter: account profile details (name, email, date of birth, height, weight), menstrual cycle dates, daily symptoms, moods, hydration, pregnancy/postpartum milestones, reminders, diary reflections, and optional lab report uploads.',
        ),
        _LegalSection(
          title: '3. How We Use Your Data',
          body:
              'Your health data is used solely to calculate personalized cycle and fertility predictions, surface relevant wellness insights, sync your logs across your own devices when signed in, and power optional features you explicitly enable (such as Partner Mode or local reminders).',
        ),
        _LegalSection(
          title: '4. Security & Isolation',
          body:
              'All cloud traffic is encrypted in transit (HTTPS/TLS). Cloud records are protected by strict Row-Level Security (RLS) policies so only your authenticated account can read or modify your personal records. Uploaded lab PDFs are stored privately and accessed only via short-lived signed links.',
        ),
        _LegalSection(
          title: '5. Partner Sharing Controls',
          body:
              'No data is shared with anyone unless you explicitly connect a partner. Even when connected, you have granular per-category switches (cycle phase, mood, symptoms, cravings, saved products, hydration, appointments, diary snippets) and can disconnect immediately.',
        ),
        _LegalSection(
          title: '6. Your Rights & Data Deletion',
          body:
              'You can sign out at any time (which wipes all local cached data from your device), update or delete individual logs, revoke health-data consent, or request permanent deletion of your account and cloud records via privacy@bloomwellness.app.',
        ),
      ],
    );
  }
}
