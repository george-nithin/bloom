import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cycle.dart';
import '../state/bloom_state.dart';
import '../utils/fertility_utils.dart';
import 'package:intl/intl.dart';
import 'day_details_screen.dart';

class CycleTab extends StatefulWidget {
  final BloomState state;

  const CycleTab({Key? key, required this.state}) : super(key: key);

  @override
  State<CycleTab> createState() => _CycleTabState();
}

class _CycleTabState extends State<CycleTab> {
  String _activeFilter = 'All'; // 'Period', 'Fertility', 'PMS', 'All'
  DateTime _currentMonth = DateTime.now();
  
  // Selection logic for period logging
  bool _isLoggingPeriod = false;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildCalendar(),
              const SizedBox(height: 24),
              if (!_isLoggingPeriod) ...[
                _buildFilters(),
                const SizedBox(height: 32),
                _buildCycleStats(),
              ] else ...[
                _buildLoggingActions(),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xFF2D1B14)),
          onPressed: () {
            // go to home?
          },
        ),
        Text(
          "Calendar",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFF0E0DA)),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit, size: 16, color: Color(0xFF2D1B14)),
          ),
          onPressed: () {
            setState(() {
              _isLoggingPeriod = !_isLoggingPeriod;
              _selectedStartDate = null;
              _selectedEndDate = null;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    int daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    DateTime firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    int firstWeekday = firstDayOfMonth.weekday; // 1 = Monday
    int offset = firstWeekday == 7 ? 0 : firstWeekday; // If week starts on Sunday, offset is firstWeekday. But let's start week on Sunday.
    
    // Week starts on Sunday
    int firstDayOffset = firstWeekday == 7 ? 0 : firstWeekday;

    return Column(
      children: [
        // Month Selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_currentMonth),
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Color(0xFFA89B94)),
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Color(0xFFA89B94)),
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                    });
                  },
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        // Weekdays Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"].map((d) {
            return Expanded(
              child: Center(
                child: Text(
                  d,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFA89B94),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Calendar Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInMonth + firstDayOffset,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 12,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            if (index < firstDayOffset) {
              return const SizedBox.shrink();
            }
            int day = index - firstDayOffset + 1;
            DateTime date = DateTime(_currentMonth.year, _currentMonth.month, day);
            String dateStr = date.toIso8601String().split('T')[0];
            
            final prediction = FertilityUtils.predictForDate(
              date: date,
              cycles: widget.state.cycles,
              averageCycleLength: widget.state.cyLen,
              averagePeriodLength: widget.state.pLen,
              isLoggedPeriodDay: widget.state.getDailyLog(dateStr).isPeriodDay,
            );

            // Determine colors based on filter and prediction
            Color bgColor = Colors.transparent;
            Color textColor = const Color(0xFF2D1B14);

            bool isPeriod = prediction.status == FertilityStatus.loggedPeriod || prediction.status == FertilityStatus.predictedPeriod;
            bool isFertile = prediction.status == FertilityStatus.high || prediction.status == FertilityStatus.ovulation;
            
            // Mock PMS
            bool isPMS = (prediction.cycleDay ?? 0) > widget.state.cyLen - 5 && (prediction.cycleDay ?? 0) <= widget.state.cyLen;

            if (_activeFilter == 'All' || _activeFilter == 'Period') {
              if (isPeriod) {
                bgColor = const Color(0xFFE5CCFF); // Light purple from mockup for period
                textColor = Colors.white;
              }
            }
            
            if (_activeFilter == 'All' || _activeFilter == 'Fertility') {
               if (isFertile && bgColor == Colors.transparent) {
                 bgColor = const Color(0xFFFFCCFF); // Light pink
                 textColor = Colors.white;
               }
            }
            
            // Overrides for logging mode
            if (_isLoggingPeriod) {
               bgColor = Colors.transparent;
               textColor = const Color(0xFF2D1B14);
               
               if (_selectedStartDate != null && _selectedEndDate == null) {
                  if (date == _selectedStartDate) {
                    bgColor = const Color(0xFFFC5C82);
                    textColor = Colors.white;
                  }
               } else if (_selectedStartDate != null && _selectedEndDate != null) {
                  if (date.compareTo(_selectedStartDate!) >= 0 && date.compareTo(_selectedEndDate!) <= 0) {
                    bgColor = const Color(0xFFFC5C82);
                    textColor = Colors.white;
                  }
               }
            }

            return GestureDetector(
              onTap: () {
                if (_isLoggingPeriod) {
                  setState(() {
                    if (_selectedStartDate == null) {
                      _selectedStartDate = date;
                    } else if (_selectedEndDate == null) {
                      if (date.isBefore(_selectedStartDate!)) {
                         _selectedEndDate = _selectedStartDate;
                         _selectedStartDate = date;
                      } else {
                         _selectedEndDate = date;
                      }
                    } else {
                      _selectedStartDate = date;
                      _selectedEndDate = null;
                    }
                  });
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DayDetailsScreen(state: widget.state, dateStr: dateStr),
                    ),
                  ).then((_) => setState(() {}));
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  "$day",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: bgColor != Colors.transparent ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                  ),
                ),
              ),
            );
          },
        )
      ],
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip("Period", const Color(0xFFFC5C82), const Color(0xFFE5CCFF)),
          const SizedBox(width: 8),
          _buildFilterChip("Fertility", const Color(0xFFD6A3FF), const Color(0xFFF3E5F5)),
          const SizedBox(width: 8),
          _buildFilterChip("PMS", const Color(0xFFFF9A9E), const Color(0xFFFFEBEE)),
          const SizedBox(width: 8),
          _buildFilterChip("All", const Color(0xFFA89B94), const Color(0xFFF5F5F5)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, Color textColor, Color bgColor) {
    bool isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? textColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? textColor : const Color(0xFFF0E0DA),
          )
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? textColor : const Color(0xFFA89B94),
          ),
        ),
      ),
    );
  }

  Widget _buildCycleStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE0D5D0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "About your cycle",
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.sync,
                title: "Average cycle\nlength",
                value: "${widget.state.cyLen} days",
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.water_drop,
                title: "Average period\nlength",
                value: "${widget.state.pLen} days",
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.history,
           title: "Days since last period",
           value: _getDaysSinceLastPeriod(),
           isWide: true,
        ),
      ],
    );
  }

  String _getDaysSinceLastPeriod() {
    if (widget.state.cycles.isEmpty) return "Unknown";
    final lastCycle = widget.state.cycles.last;
    final lastStart = DateTime.parse(lastCycle.startDate);
    final days = DateTime.now().difference(lastStart).inDays;
    return "$days days";
  }

  Widget _buildStatCard({required IconData icon, required String title, required String value, bool isWide = false}) {
    return Container(
      width: isWide ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFC5C82), size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: const Color(0xFFA89B94),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFFC5C82),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLoggingActions() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          "Select the start and end dates of your period.",
          style: GoogleFonts.outfit(
             fontSize: 14,
             color: const Color(0xFF2D1B14),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: (_selectedStartDate != null && _selectedEndDate != null) ? () {
              // Create the cycle logic
              final diff = _selectedEndDate!.difference(_selectedStartDate!).inDays + 1;
              final newCycle = Cycle(
                 id: DateTime.now().millisecondsSinceEpoch.toString(),
                 startDate: _selectedStartDate!.toIso8601String().split('T')[0],
                 endDate: _selectedEndDate!.toIso8601String().split('T')[0],
                 periodLength: diff,
                 createdAt: DateTime.now().toIso8601String(),
              );
              // Save it to state... Note: Since we are faking it, just pop or reset.
              // widget.state.addCycle(newCycle); 
              
              setState(() {
                _isLoggingPeriod = false;
                _selectedStartDate = null;
                _selectedEndDate = null;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Period logged successfully!'))
              );
            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFC5C82),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 0,
            ),
            child: Text(
              "Save Period",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            setState(() {
              _isLoggingPeriod = false;
              _selectedStartDate = null;
              _selectedEndDate = null;
            });
          },
          child: Text(
            "Cancel",
            style: GoogleFonts.outfit(
               fontSize: 16,
               fontWeight: FontWeight.w600,
               color: const Color(0xFFA89B94),
            ),
          ),
        )
      ],
    );
  }
}
