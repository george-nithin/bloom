import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

# Fix aspect ratio
content = content.replace("childAspectRatio: 0.60,", "childAspectRatio: 0.85,")

# Fix isLoggedPeriodDay logic
old_predict = """        final prediction = FertilityUtils.predictForDate(
          date: date,
          cycles: widget.state.cycles,
          averageCycleLength: widget.state.cyLen,
          averagePeriodLength: widget.state.pLen,
          isLoggedPeriodDay: widget.state.getDailyLog(dateStr).isPeriodDay,
          pregnancyStartDate: widget.state.pregnancyStartDate,
        );"""

new_predict = """        bool isDateInLoggedCycle = false;
        for (var c in widget.state.cycles) {
          DateTime start = DateTime.parse(c.startDate);
          DateTime end = c.endDate != null ? DateTime.parse(c.endDate!) : start.add(Duration(days: widget.state.pLen - 1));
          
          // Normalize to midnight
          start = DateTime(start.year, start.month, start.day);
          end = DateTime(end.year, end.month, end.day);
          DateTime normalizedDate = DateTime(date.year, date.month, date.day);
          
          if (normalizedDate.compareTo(start) >= 0 && normalizedDate.compareTo(end) <= 0) {
            isDateInLoggedCycle = true;
            break;
          }
        }
        
        bool isLoggedPeriodDayFinal = widget.state.getDailyLog(dateStr).isPeriodDay || isDateInLoggedCycle;

        final prediction = FertilityUtils.predictForDate(
          date: date,
          cycles: widget.state.cycles,
          averageCycleLength: widget.state.cyLen,
          averagePeriodLength: widget.state.pLen,
          isLoggedPeriodDay: isLoggedPeriodDayFinal,
          pregnancyStartDate: widget.state.pregnancyStartDate,
        );"""

content = content.replace(old_predict, new_predict)

# Fix fertilityIcon string logic to make them bolder/larger
old_icon_logic = """            if (fertilityIcon.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(fertilityIcon, style: const TextStyle(fontSize: 11)),
              ),
            if (indicators.isNotEmpty && !_isLoggingPeriod)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  indicators,
                  style: const TextStyle(fontSize: 9, letterSpacing: -1),
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                ),
              ),"""

new_icon_logic = """            if (fertilityIcon.isNotEmpty || indicators.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (fertilityIcon.isNotEmpty && !_isLoggingPeriod)
                      Text(fertilityIcon, style: const TextStyle(fontSize: 12)),
                    if (indicators.isNotEmpty && !_isLoggingPeriod)
                      Text(indicators, style: const TextStyle(fontSize: 10, letterSpacing: -1)),
                  ],
                ),
              ),"""

content = content.replace(old_icon_logic, new_icon_logic)

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
