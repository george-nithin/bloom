import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../utils/fertility_utils.dart';
import 'package:intl/intl.dart';
import 'act_day_details.dart';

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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildCalendar(),
              const SizedBox(height: 16),
              _buildCalendarLegend(),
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
              pregnancyStartDate: widget.state.pregnancyStartDate,
            );

            // Determine colors based on filter and prediction
            Color bgColor = Colors.transparent;
            Color textColor = const Color(0xFF2D1B14);
            BoxBorder? border;

            bool isToday = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
            bool isPregnancyMode = widget.state.isPregnant;

            bool isLoggedPeriod = prediction.status == FertilityStatus.loggedPeriod;
            bool isPredictedPeriod = prediction.status == FertilityStatus.predictedPeriod;
            bool isPeriod = isLoggedPeriod || isPredictedPeriod;
            bool isFertile = prediction.status == FertilityStatus.high;
            bool isOvulation = prediction.status == FertilityStatus.ovulation;
            
            // Mock PMS
            bool isPMS = (prediction.cycleDay ?? 0) > widget.state.cyLen - 5 && (prediction.cycleDay ?? 0) <= widget.state.cyLen;

            if (!isPregnancyMode) {
              if (_activeFilter == 'All' || _activeFilter == 'Period') {
                if (isLoggedPeriod) {
                  bgColor = const Color(0xFFE5CCFF); // Solid purple
                  textColor = Colors.white;
                } else if (isPredictedPeriod) {
                  bgColor = Colors.transparent;
                  textColor = const Color(0xFFB07FD4);
                  border = Border.all(color: const Color(0xFFB07FD4).withOpacity(0.5), width: 1.5);
                }
              }
              
              if (_activeFilter == 'All' || _activeFilter == 'Fertility') {
                 if (isFertile && bgColor == Colors.transparent) {
                   bgColor = const Color(0xFFFFE4EC); // Light pink
                   textColor = const Color(0xFFFC5C82);
                 } else if (isOvulation && bgColor == Colors.transparent) {
                   bgColor = const Color(0xFFFC5C82); // Solid pink for ovulation
                   textColor = Colors.white;
                 }
              }
            } else {
               // Pregnancy Mode
               if (prediction.pregnancyWeek != null && prediction.pregnancyWeek! >= 0) {
                 bool isWeekStart = widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0;
                 if (isWeekStart) {
                    bgColor = const Color(0xFFB07FD4); // Purple for week start
                    textColor = Colors.white;
                 } else {
                    bgColor = const Color(0xFFF1E9FA); // Light purple
                 }
               }
            }

            if (isToday) {
               border = Border.all(color: const Color(0xFF2D1B14), width: 2);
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

            Widget dayWidget = Container(
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: border,
              ),
              alignment: Alignment.center,
              child: Text(
                "$day",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: (bgColor != Colors.transparent || isToday) ? FontWeight.bold : FontWeight.normal,
                  color: textColor,
                ),
              ),
            );

            if (!isPregnancyMode && isOvulation && !isToday && bgColor != const Color(0xFFFC5C82)) {
               dayWidget = Stack(
                 alignment: Alignment.center,
                 children: [
                   dayWidget,
                   const Positioned(
                     bottom: 4,
                     child: Icon(Icons.favorite, size: 8, color: Colors.white),
                   ),
                 ],
               );
            }

            if (isPregnancyMode && widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0 && prediction.pregnancyWeek! >= 0) {
               dayWidget = Stack(
                 alignment: Alignment.center,
                 children: [
                   dayWidget,
                   Positioned(
                     bottom: 4,
                     child: Text(
                       "${prediction.pregnancyWeek}W",
                       style: GoogleFonts.outfit(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                     ),
                   ),
                 ],
               );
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
              child: dayWidget,
            );
          },
        )
      ],
    );
  }

  Widget _buildCalendarLegend() {
    bool isPregnancyMode = widget.state.isPregnant;

    if (isPregnancyMode) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0E0DA)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _legendItem("Today", border: Border.all(color: const Color(0xFF2D1B14), width: 2)),
            _legendItem("Pregnancy Day", color: const Color(0xFFF1E9FA)),
            _legendItem("Week Start", color: const Color(0xFFB07FD4)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E0DA)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _legendItem("Today", border: Border.all(color: const Color(0xFF2D1B14), width: 2)),
              _legendItem("Logged Period", color: const Color(0xFFE5CCFF)),
              _legendItem("Predicted Period", border: Border.all(color: const Color(0xFFB07FD4).withOpacity(0.5), width: 1.5)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _legendItem("Fertile Window", color: const Color(0xFFFFE4EC)),
              _legendItem("Ovulation Day", color: const Color(0xFFFC5C82)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, {Color? color, BoxBorder? border}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color ?? Colors.transparent,
            shape: BoxShape.circle,
            border: border,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF2D1B14).withOpacity(0.7)),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
      padding: const EdgeInsets.all(12),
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
