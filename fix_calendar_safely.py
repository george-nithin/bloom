import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

# Make it completely safe
safe_grid_replacement = """  Widget _buildMonthGrid(DateTime monthToRender) {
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
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        if (index < firstDayOffset) {
          return const SizedBox.shrink();
        }
        int day = index - firstDayOffset + 1;
        DateTime date = DateTime(monthToRender.year, monthToRender.month, day);
        String dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        
        try {
            bool isDateInLoggedCycle = false;
            for (var c in widget.state.cycles) {
              DateTime start = DateTime.parse(c.startDate);
              DateTime end = c.endDate != null ? DateTime.parse(c.endDate!) : start.add(Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4));
              
              start = DateTime(start.year, start.month, start.day);
              end = DateTime(end.year, end.month, end.day);
              DateTime normalizedDate = DateTime(date.year, date.month, date.day);
              
              if (normalizedDate.compareTo(start) >= 0 && normalizedDate.compareTo(end) <= 0) {
                isDateInLoggedCycle = true;
                break;
              }
            }
            
            final dailyLog = widget.state.getDailyLog(dateStr);
            bool isLoggedPeriodDayFinal = dailyLog.isPeriodDay || isDateInLoggedCycle;

            final prediction = FertilityUtils.predictForDate(
              date: date,
              cycles: widget.state.cycles,
              averageCycleLength: widget.state.cyLen > 0 ? widget.state.cyLen : 28,
              averagePeriodLength: widget.state.pLen > 0 ? widget.state.pLen : 5,
              isLoggedPeriodDay: isLoggedPeriodDayFinal,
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
                DateTime cStart = DateTime.parse(c.startDate);
                DateTime cEnd = DateTime.parse(c.endDate!);
                if (date.compareTo(cStart) >= 0 && date.compareTo(cEnd) <= 0) {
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

            String indicators = "";
            if (dailyLog.medicines.isNotEmpty) indicators += "💊";
            if (dailyLog.waterIntake != null && dailyLog.waterIntake! > 0) indicators += "💧";
            if (dailyLog.mood != null) indicators += "😊";
            if (dailyLog.symptoms.isNotEmpty) indicators += "⚠️";
            if (dailyLog.notes.isNotEmpty) indicators += "📖";

            String fertilityIcon = "";
            if (!isPregnancyMode && !_isLoggingPeriod) {
                if (isLoggedPeriod) fertilityIcon = isIrregularPeriod ? "⚠️" : "🩸";
                else if (isOvulation) fertilityIcon = "🥚";
                else if (isFertile) fertilityIcon = "💗";
                else if (isPMS) fertilityIcon = "⚠";
            } else if (isPregnancyMode && !_isLoggingPeriod) {
                if (prediction.pregnancyWeek != null && prediction.pregnancyWeek! >= 0) {
                    if (widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0) fertilityIcon = "👶";
                    else if (date.day % 14 == 0) fertilityIcon = "🩺";
                    else if (date.day % 5 == 0) fertilityIcon = "❤️";
                }
            }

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
                if (fertilityIcon.isNotEmpty || indicators.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (fertilityIcon.isNotEmpty && !_isLoggingPeriod)
                          Text(fertilityIcon, style: const TextStyle(fontSize: 12)),
                        if (indicators.isNotEmpty && !_isLoggingPeriod)
                          Text(indicators, style: const TextStyle(fontSize: 10, letterSpacing: -1)),
                      ],
                    ),
                  ),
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
        } catch (e) {
            return Center(child: Text("Err", style: TextStyle(color: Colors.red)));
        }
      },
    );
  }"""
content = re.sub(r"  Widget _buildMonthGrid\(DateTime monthToRender\) \{.*?(?=  Widget _buildCalendarLegend\(\) \{)", safe_grid_replacement + "\n\n", content, flags=re.DOTALL)

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
