import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/yoga_session.dart';

class YogaPhaseDetailScreen extends StatelessWidget {
  final String phaseTitle;
  final Color color;
  final List<YogaSession> allSessions;

  const YogaPhaseDetailScreen({Key? key, required this.phaseTitle, required this.color, required this.allSessions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Map phase titles to phase strings in the database
    String searchPhase = phaseTitle;
    if (phaseTitle.contains('Menstrual')) searchPhase = 'Menstruation';
    else if (phaseTitle.contains('Follicular')) searchPhase = 'Follicular';
    else if (phaseTitle.contains('Ovulation')) searchPhase = 'Ovulation';
    else if (phaseTitle.contains('Luteal')) searchPhase = 'Luteal';

    final sessions = allSessions.where((s) => s.phases.contains(searchPhase)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: color,
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(phaseTitle, style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold)),
              background: Container(
                color: color,
                child: Center(
                  child: Text("🌸", style: TextStyle(fontSize: 80)),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Phase Focus", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Listen to your body during this phase. Engage in gentle movements that promote circulation without draining energy.", style: GoogleFonts.outfit(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 24),
                  Text("Recommended Sessions", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (sessions.isEmpty)
                    Text("No sessions found for this phase.", style: GoogleFonts.outfit(color: Colors.grey)),
                  ...sessions.map((s) => _buildSessionCard(context, s)).toList(),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, YogaSession session) {
    return GestureDetector(
      onTap: () {
        // Navigate to player (could pass the session here)
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: color.withOpacity(0.5), 
                borderRadius: BorderRadius.circular(16),
                image: session.mediaUrl != null && session.mediaUrl!.isNotEmpty
                    ? DecorationImage(image: NetworkImage(session.mediaUrl!), fit: BoxFit.cover)
                    : null
              ),
              child: session.mediaUrl == null || session.mediaUrl!.isEmpty 
                ? const Center(child: Text('🧘‍♀️', style: TextStyle(fontSize: 40)))
                : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("${session.timer} min", style: GoogleFonts.outfit(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB07FD4), borderRadius: BorderRadius.circular(12)),
                    child: Text("Start", style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
