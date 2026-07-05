import re

with open("home_tab_reconstructed.dart", "r") as f:
    content = f.read()

# We know the content up to `child: Row(` at ~line 475 is good.
# So we'll slice it there.
start_idx = content.find('                              Text(\n                                "Check in",')
good_top = content[:start_idx]

# Let's finish the Daily Check-in card.
daily_checkin = """                              Text(
                                "Check in",
                                style: GoogleFonts.outfit(
                                  color: const Color(0xFF7B5EA7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 30),
          
"""

# Let's add the Action Cards grid.
action_grid = """          // Action Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: [
                _ActionCard(
                  title: "Log Period",
                  icon: "🩸",
                  color: const Color(0xFFFFF0F0),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => PeriodLogDialog(state: state),
                    );
                  },
                ),
                _ActionCard(
                  title: "Journal",
                  icon: "📝",
                  color: const Color(0xFFF0E6FF),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => JournalDialog(state: state),
                    );
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
"""

# Let's add Reminders section
reminders_sec = """          // Reminders section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Upcoming Reminders",
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.reminders.length,
            itemBuilder: (context, index) {
              final reminder = state.reminders[index];
              final timeLabel = "${reminder.time.hour}:${reminder.time.minute.toString().padLeft(2, '0')}";
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: ListTile(
                  title: Text(
                    reminder.title,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  trailing: Text(
                    timeLabel,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
"""

# The extracted _CycleCard
cycle_card = """
class _CycleCard extends StatelessWidget {
  final String title;
  final String date;
  final String desc;
  final Color bgColor;
  final Color titleColor;
  final String emoji;
  
  const _CycleCard({
    required this.title,
    required this.date,
    required this.desc,
    required this.bgColor,
    required this.titleColor,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: GoogleFonts.outfit(
              fontSize: 10,
              color: const Color(0xFF2D1B14).withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
"""

# The extracted _ActionCard
action_card = """
class _ActionCard extends StatelessWidget {
  final String title;
  final String icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF0E0DA)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
"""

final_code = good_top + daily_checkin + action_grid + reminders_sec + cycle_card + action_card

with open("lib/screens/home_tab.dart", "w") as f:
    f.write(final_code)
