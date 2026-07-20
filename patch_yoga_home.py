import re

with open('lib/features/yoga/act_yoga_home.dart', 'r') as f:
    content = f.read()

# Insert the analytics section call into the build method
build_pattern = r'            _buildHeader\(\),\n            _buildDailyChallenge\(\),\n'
replacement = r'            _buildHeader(),\n            _buildAnalyticsSection(),\n            _buildDailyChallenge(),\n'
content = content.replace('            _buildHeader(),\n            _buildDailyChallenge(),\n', replacement)

# Insert the actual widget methods before the end of the class
methods = '''
  Widget _buildAnalyticsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Your Activity", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.timer_outlined, color: Color(0xFF9059C3)),
                          Icon(Icons.tune, color: Colors.grey.withValues(alpha: 0.5), size: 16),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text("${MockYogaData.totalYogaMinutes}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text("Total minutes", style: TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.local_fire_department_outlined, color: Color(0xFF9059C3)),
                          Icon(Icons.tune, color: Colors.grey.withValues(alpha: 0.5), size: 16),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text("12", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text("Sessions done", style: TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
              ]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMonthHeatmap(DateTime.now().subtract(const Duration(days: 60))),
                    _buildMonthHeatmap(DateTime.now().subtract(const Duration(days: 30))),
                    _buildMonthHeatmap(DateTime.now()),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF9059C3), width: 3),
                      ),
                      child: const Center(child: Text("3", style: TextStyle(fontWeight: FontWeight.bold))),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text("Current Streak", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text("Keep it up!", style: TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    Icon(Icons.tune, color: Colors.grey.withValues(alpha: 0.5)),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthHeatmap(DateTime monthDate) {
    final firstDay = DateTime(monthDate.year, monthDate.month, 1);
    final startOffset = firstDay.weekday - 1; 
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _monthName(monthDate.month),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Column(
                children: List.generate(7, (dayIndex) {
                  final dayNumber = (weekIndex * 7) + dayIndex - startOffset + 1;
                  bool isDone = false;
                  bool isValidDay = dayNumber > 0 && dayNumber <= daysInMonth;
                  
                  if (isValidDay) {
                    final date = DateTime(monthDate.year, monthDate.month, dayNumber);
                    isDone = MockYogaData.mockCompletedDates.any((d) => 
                      d.year == date.year && d.month == date.month && d.day == date.day);
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 6.0),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: !isValidDay 
                          ? Colors.transparent 
                          : (isDone ? const Color(0xFF9059C3) : const Color(0xFFF0F0F0)),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
'''

content = content.replace('  Widget _buildSection({required String title, required Widget child}) {', methods + '\n  Widget _buildSection({required String title, required Widget child}) {')

with open('lib/features/yoga/act_yoga_home.dart', 'w') as f:
    f.write(content)
print("done")
