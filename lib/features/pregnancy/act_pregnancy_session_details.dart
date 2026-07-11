import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_models.dart';

class PregnancySessionDetailsScreen extends StatelessWidget {
  final BloomState state;
  final PregnancySession session;

  const PregnancySessionDetailsScreen({
    Key? key,
    required this.state,
    required this.session,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chapters = state.pregnancyChapters.where((c) => c.sessionId == session.id).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          session.title,
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (session.description != null) ...[
              Text(
                session.description!,
                style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700], height: 1.5),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              "Chapters",
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (chapters.isEmpty)
              Text("No chapters available.", style: GoogleFonts.outfit(color: Colors.grey)),
            ...chapters.map((chap) => _buildChapterCard(context, chap)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildChapterCard(BuildContext context, PregnancyChapter chapter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            chapter.title,
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                chapter.content ?? "No content provided.",
                style: GoogleFonts.outfit(fontSize: 15, color: Colors.black87, height: 1.5),
              ),
            )
          ],
        ),
      ),
    );
  }
}
