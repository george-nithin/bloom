import '../../theme/bloom_theme.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../state/journal_state.dart';
import '../../state/bloom_state.dart';
import '../../widgets/journal_dialog.dart';
import '../../widgets/generic_modals.dart';
import '../../widgets/bloom_paper_schedule_card.dart';
import '../subscription/premium_gate.dart';
import '../../services/analytics_service.dart';
import 'package:provider/provider.dart';

class JournalTab extends StatefulWidget {

  const JournalTab({Key? key}) : super(key: key);

  @override
  State<JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends State<JournalTab> {
  String _searchQuery = "";
  String _selectedTag = "";

  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  String _getEmoji(String emotion) {
    switch (emotion) {
      case 'happy': return "🤩";
      case 'sad': return "🥺";
      case 'anxious': return "🤯";
      case 'calm': return "😌";
      case 'angry': return "😡";
      case 'tired': return "🥱";
      case 'love': return "😍";
      case 'confident': return "💅";
      default: return "😌";
    }
  }

  String _getWeatherEmoji(String weather) {
    switch (weather) {
      case 'Sunny': return "☀️";
      case 'Rainy': return "🌧️";
      case 'Cloudy': return "☁️";
      case 'Windy': return "💨";
      case 'Snowy': return "❄️";
      default: return "☀️";
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final activeTheme = state.themesDb.firstWhere(
      (t) => t.id == state.journalThemeId,
      orElse: () => state.themesDb.first,
    );

    final coverColor = _parseHexColor(activeTheme.coverColor);
    final pageColor = _parseHexColor(activeTheme.pageColor);
    final textColor = _parseHexColor(activeTheme.textColor);
    final accentColor = _parseHexColor(activeTheme.accentColor);
    final isCaveat = activeTheme.fontStyle == 'caveat';
    
    final bgImage = state.journalBgImage ?? activeTheme.defaultBgImage;

    // Gather unique tags
    final uniqueTags = <String>{};
    for (var j in state.journal) {
      for (var t in j.tags) {
        uniqueTags.add(t.toLowerCase());
      }
    }
    final List<String> tagFilters = ["All", ...uniqueTags];

    // Filtered entries
    final filteredEntries = state.journal.where((j) {
      final matchesSearch = j.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          j.desc.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesTag = _selectedTag.isEmpty || _selectedTag == "All" ||
          j.tags.map((t) => t.toLowerCase()).contains(_selectedTag.toLowerCase());
      return matchesSearch && matchesTag;
    }).toList();

    return Stack(
      children: [
        // Wallpaper Background
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.network(
              bgImage,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [BloomColors.scaffoldBg, Color(0xFFF0E0DA)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Glassmorphism Frosted Glass Overlay
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                color: activeTheme.id == 'midnight'
                    ? const Color(0xFF1D1B26).withOpacity(0.65)
                    : Colors.white.withOpacity(0.45),
              ),
            ),
          ),
        ),

        // Main content
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lock, size: 14, color: BloomColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          "Private Diary",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: activeTheme.id == 'midnight' ? Colors.white : const Color(0xFF2D1B14),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.palette_outlined,
                            color: activeTheme.id == 'midnight' ? const Color(0xFFB09FFF) : BloomColors.primary,
                            size: 20,
                          ),
                          tooltip: "Diary Theme",
                          onPressed: () {
                            if (!PremiumGate.requirePremium(
                              context,
                              featureName: 'Premium Diary Themes',
                              description:
                                  'Personalize your private diary with custom themes, backgrounds, and typography.',
                              icon: Icons.palette_rounded,
                            )) {
                              return;
                            }
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => JournalThemeDialog(),
                            );
                          },
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            AnalyticsService.logEvent(eventType: 'open_new_journal_entry');
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => JournalDialog(),
                            );
                          },
                          icon: const Icon(Icons.edit, size: 13),
                          label: const Text("New Entry"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Search field
                TextField(
                  style: TextStyle(
                    fontSize: 13,
                    color: activeTheme.id == 'midnight' ? Colors.white : const Color(0xFF2D1B14),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, size: 16, color: activeTheme.id == 'midnight' ? Colors.white70 : const Color(0xFFA89B94)),
                    filled: true,
                    fillColor: activeTheme.id == 'midnight' ? Colors.white10 : Colors.white.withOpacity(0.7),
                    hintText: "Search your entries...",
                    hintStyle: TextStyle(fontSize: 12, color: activeTheme.id == 'midnight' ? Colors.white30 : const Color(0xFFE0D0C8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: activeTheme.id == 'midnight' ? Colors.white24 : const Color(0xFFF0E0DA)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: activeTheme.id == 'midnight' ? Colors.white24 : const Color(0xFFF0E0DA)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: accentColor),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Tag filters row
                if (uniqueTags.isNotEmpty) ...[
                  SizedBox(
                    height: 32,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: tagFilters.length,
                      itemBuilder: (context, index) {
                        final tag = tagFilters[index];
                        final isSelected = (_selectedTag.isEmpty && tag == "All") || _selectedTag == tag;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTag = tag == "All" ? "" : tag;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? accentColor : (activeTheme.id == 'midnight' ? Colors.white10 : Colors.white70),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? accentColor : (activeTheme.id == 'midnight' ? Colors.white24 : const Color(0xFFF0E0DA)),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tag == "All" ? "All Entries" : "#$tag",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : (activeTheme.id == 'midnight' ? Colors.white70 : const Color(0xFF2D1B14)),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Journal Entries List
                Expanded(
                  child: filteredEntries.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.book_outlined,
                                size: 54,
                                color: activeTheme.id == 'midnight' ? Colors.white54 : const Color(0xFFF0E0DA),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                "No entries found.\nSpill your thoughts, bestie.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.6,
                                  color: activeTheme.id == 'midnight' ? Colors.white70 : const Color(0xFFA89B94),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredEntries.length,
                          itemBuilder: (context, idx) {
                            final entry = filteredEntries[idx];
                            final emoji = _getEmoji(entry.mood);
                            
                            String dateLabel = entry.date;
                            try {
                              final d = DateTime.parse(entry.date);
                              final weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
                              final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
                              dateLabel = "${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}";
                            } catch (_) {}

                            return BloomPaperScheduleCard(
                              headerLeft: entry.weather != null
                                  ? '${_getWeatherEmoji(entry.weather!)} NOTE'
                                  : 'NOTE',
                              headerRight: dateLabel,
                              title: entry.title,
                              subtitle: entry.desc,
                              accentColor: accentColor,
                              tintColor: accentColor.withValues(alpha: 0.10),
                              headerTrailing: GestureDetector(
                                onTap: () => context
                                    .read<JournalState>()
                                    .deleteJournalEntryV2(entry.id),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: textColor.withValues(alpha: 0.45),
                                  size: 16,
                                ),
                              ),
                              trailingBadge: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              footer: entry.tags.isNotEmpty
                                  ? Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: entry.tags.map((tag) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accentColor.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '#$tag',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                              color: accentColor,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    )
                                  : null,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PaperPainter extends CustomPainter {
  final bool showLines;
  final bool showGrid;
  final Color lineColor;

  PaperPainter({
    required this.lineColor,
    this.showLines = false,
    this.showGrid = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withOpacity(0.08)
      ..strokeWidth = 0.8;

    if (showGrid) {
      const double spacing = 18.0;
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else if (showLines) {
      const double spacing = 22.0;
      
      final marginPaint = Paint()
        ..color = BloomColors.primary.withOpacity(0.18)
        ..strokeWidth = 1.0;
      canvas.drawLine(const Offset(34, 0), Offset(34, size.height), marginPaint);

      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PaperPainter oldDelegate) {
    return oldDelegate.showLines != showLines ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.lineColor != lineColor;
  }
}
