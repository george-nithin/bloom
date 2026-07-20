import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

# Add import
if "import 'act_log_history.dart';" not in content:
    content = content.replace("import 'act_day_details.dart';", "import 'act_day_details.dart';\nimport 'act_log_history.dart';")

# Fix Header
header_replacement = """  Widget _buildHeader() {
    String title = widget.state.isPregnant ? "Pregnancy" : "Period Cycle";
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LogHistoryScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF6E5), Color(0xFFFFE4CC)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFFFD194)),
                ),
                child: const Icon(Icons.history, color: Color(0xFFE08D5B)),
              ),
            ),
          ],
        )
      ],
    );
  }"""
content = re.sub(r"  Widget _buildHeader\(\) \{.*?(?=  Widget _buildCalendar\(\) \{)", header_replacement + "\n\n", content, flags=re.DOTALL)

# Fix Calendar and Month Grid
calendar_replacement = """  Widget _buildCalendar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_currentMonth),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D1B14),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"].map((d) {
            return Expanded(
              child: Center(
                child: Text(
                  d,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA89B94),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildMonthGrid(_currentMonth),
      ],
    );
  }

  Widget _buildMonthGrid(DateTime monthToRender) {
    int daysInMonth = DateUtils.getDaysInMonth(monthToRender.year, monthToRender.month);
    DateTime firstDayOfMonth = DateTime(monthToRender.year, monthToRender.month, 1);
    int firstWeekday = firstDayOfMonth.weekday; // 1 = Monday
    int firstDayOffset = firstWeekday == 7 ? 0 : firstWeekday;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: daysInMonth + firstDayOffset,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 12,
        crossAxisSpacing: 4,
        childAspectRatio: 0.65,
      ),
      itemBuilder: (context, index) {
        if (index < firstDayOffset) {
          return const SizedBox.shrink();
        }
        int day = index - firstDayOffset + 1;
        DateTime date = DateTime(monthToRender.year, monthToRender.month, day);
        String dateStr = date.toIso8601String().split('T')[0];
        
        final prediction = FertilityUtils.predictForDate(
          date: date,
          cycles: widget.state.cycles,
          averageCycleLength: widget.state.cyLen,
          averagePeriodLength: widget.state.pLen,
          isLoggedPeriodDay: widget.state.getDailyLog(dateStr).isPeriodDay,
          pregnancyStartDate: widget.state.pregnancyStartDate,
        );

        Color bgColor = Colors.transparent;
        Color textColor = const Color(0xFF2D1B14);
        BoxBorder? border;

        bool isToday = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
        bool isPregnancyMode = widget.state.isPregnant;

        bool isLoggedPeriod = prediction.status == FertilityStatus.loggedPeriod;
        bool isPredictedPeriod = prediction.status == FertilityStatus.predictedPeriod;
        bool isIrregularPeriod = false; 
        
        for (var c in widget.state.cycles) {
          if (c.isIrregular == true && c.endDate != null) {
            if (date.compareTo(DateTime.parse(c.startDate)) >= 0 && date.compareTo(DateTime.parse(c.endDate!)) <= 0) {
              isIrregularPeriod = true;
            }
          }
        }

        bool isFertile = prediction.status == FertilityStatus.high;
        bool isOvulation = prediction.status == FertilityStatus.ovulation;
        bool isPMS = (prediction.cycleDay ?? 0) > widget.state.cyLen - 5 && (prediction.cycleDay ?? 0) <= widget.state.cyLen;

        if (!isPregnancyMode) {
          if (_activeFilter == 'All' || _activeFilter == 'Period') {
            if (isLoggedPeriod) {
              if (isIrregularPeriod) {
                bgColor = const Color(0xFFFFB067); 
                textColor = Colors.white;
              } else {
                bgColor = const Color(0xFFE5CCFF); 
                textColor = Colors.white;
              }
            } else if (isPredictedPeriod) {
              bgColor = Colors.transparent;
              textColor = const Color(0xFFB07FD4);
              border = Border.all(color: const Color(0xFFB07FD4).withValues(alpha: 0.5), width: 1.5);
            }
          }
          
          if (_activeFilter == 'All' || _activeFilter == 'Fertility') {
             if (isFertile && bgColor == Colors.transparent) {
               bgColor = const Color(0xFFFFE4EC); 
               textColor = const Color(0xFFFC5C82);
             } else if (isOvulation && bgColor == Colors.transparent) {
               bgColor = const Color(0xFFFC5C82); 
               textColor = Colors.white;
             }
          }
        } else {
           if (prediction.pregnancyWeek != null && prediction.pregnancyWeek! >= 0) {
             bool isWeekStart = widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0;
             if (isWeekStart) {
                bgColor = const Color(0xFFB07FD4); 
                textColor = Colors.white;
             } else {
                bgColor = const Color(0xFFF1E9FA); 
             }
           }
        }

        if (isToday) {
           border = Border.all(color: const Color(0xFF2D1B14), width: 2);
        }
        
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

        // Daily logs indicator string
        final dailyLog = widget.state.getDailyLog(dateStr);
        String indicators = "";
        if (dailyLog.medicines.isNotEmpty) indicators += "💊";
        if (dailyLog.waterIntake != null && dailyLog.waterIntake! > 0) indicators += "💧";
        if (dailyLog.mood != null) indicators += "😊";
        if (dailyLog.symptoms.isNotEmpty) indicators += "⚠️";
        if (dailyLog.notes.isNotEmpty) indicators += "📖";

        Widget dayWidget = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: border,
              ),
              alignment: Alignment.center,
              child: Text(
                "$day",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: (bgColor != Colors.transparent || isToday) ? FontWeight.bold : FontWeight.normal,
                  color: textColor,
                ),
              ),
            ),
            if (indicators.isNotEmpty && !_isLoggingPeriod)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  indicators,
                  style: const TextStyle(fontSize: 8, letterSpacing: -1),
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                ),
              ),
            if (!isPregnancyMode && indicators.isEmpty && !_isLoggingPeriod)
               if (isLoggedPeriod) 
                  Padding(padding: const EdgeInsets.only(top:2), child: Text(isIrregularPeriod ? "⚠️" : "🩸", style: const TextStyle(fontSize: 10)))
               else if (isOvulation) 
                  const Padding(padding: EdgeInsets.only(top:2), child: Text("🥚", style: TextStyle(fontSize: 10)))
               else if (isFertile) 
                  const Padding(padding: EdgeInsets.only(top:2), child: Text("💗", style: TextStyle(fontSize: 10)))
               else if (isPMS) 
                  const Padding(padding: EdgeInsets.only(top:2), child: Text("⚠", style: TextStyle(fontSize: 10)))
            else if (isPregnancyMode && indicators.isEmpty && !_isLoggingPeriod)
               if (prediction.pregnancyWeek != null && prediction.pregnancyWeek! >= 0)
                 if (widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0)
                   const Padding(padding: EdgeInsets.only(top:2), child: Text("👶", style: TextStyle(fontSize: 10)))
                 else if (date.day % 14 == 0) 
                   const Padding(padding: EdgeInsets.only(top:2), child: Text("🩺", style: TextStyle(fontSize: 10)))
                 else if (date.day % 5 == 0) 
                   const Padding(padding: EdgeInsets.only(top:2), child: Text("❤️", style: TextStyle(fontSize: 10)))
          ],
        );

        bool hasSharedEvent = widget.state.events.any((e) => e.event_date == dateStr);
        if (hasSharedEvent && !_isLoggingPeriod) {
           dayWidget = Stack(
             alignment: Alignment.center,
             children: [
               dayWidget,
               Positioned(
                 top: 0,
                 right: 0,
                 child: Container(
                   width: 6,
                   height: 6,
                   decoration: const BoxDecoration(
                     color: Color(0xFFF09E54),
                     shape: BoxShape.circle,
                   ),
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
    );
  }"""

content = re.sub(r"  Widget _buildCalendar\(\) \{.*?(?=  Widget _buildCalendarLegend\(\) \{)", calendar_replacement + "\n\n", content, flags=re.DOTALL)

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
