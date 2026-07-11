import re

with open('lib/features/pregnancy/act_pregnancy_hub.dart', 'r') as f:
    content = f.read()

# 1. Remove unwanted background
content = content.replace('backgroundColor: const Color(0xFFFFF0E6),', 'backgroundColor: Colors.white,')

# 2. Remove back button
old_app_bar = """      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("""
new_app_bar = """      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text("""
content = content.replace(old_app_bar, new_app_bar)

# 3. Modify calendar to be horizontally scrollable without arc
old_calendar_logic = """    // Build a window of up to 7 days centered on the selected day, clipped to month bounds.
    final List<DateTime> days = [];
    int start = centerDay - 3;
    int end = centerDay + 3;
    if (start < 1) {
      end += (1 - start);
      start = 1;
    }
    if (end > daysInMonth) {
      start -= (end - daysInMonth);
      end = daysInMonth;
    }
    start = start < 1 ? 1 : start;
    for (int d = start; d <= end; d++) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month, d));
    }

    return Column(
      children: [
        // Month selector header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.black54),
                onPressed: () => _shiftMonth(-1),
              ),
              GestureDetector(
                onTap: _showMonthPicker,
                child: Row(
                  children: [
                    Text(
                      DateFormat('MMMM').format(_displayedMonth),
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.black54),
                onPressed: () => _shiftMonth(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Arc-shaped day strip
        SizedBox(
          height: 130,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(days.length, (index) {
                final date = days[index];
                final mid = (days.length - 1) / 2;
                final t = (index - mid) / (mid == 0 ? 1 : mid); // -1 .. 1
                final arcOffset =
                    34.0 * (t * t); // parabola: center sinks lower
                final isSelected =
                    date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;

                return Transform.translate(
                  offset: Offset(0, arcOffset),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isSelected ? 56 : 44,
                      height: isSelected ? 56 : 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,"""

new_calendar_logic = """    final List<DateTime> days = [];
    for (int d = 1; d <= daysInMonth; d++) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month, d));
    }

    return Column(
      children: [
        // Month selector header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.black54),
                onPressed: () => _shiftMonth(-1),
              ),
              GestureDetector(
                onTap: _showMonthPicker,
                child: Row(
                  children: [
                    Text(
                      DateFormat('MMMM').format(_displayedMonth),
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.black54),
                onPressed: () => _shiftMonth(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Horizontally scrollable day strip
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              final isSelected =
                  date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 56 : 44,
                    height: isSelected ? 56 : 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,"""

content = content.replace(old_calendar_logic, new_calendar_logic)

# Replace the closing of the Transform.translate
old_close = """                                    ),
                                  ],
                                ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),"""

new_close = """                                    ),
                                  ],
                                ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),"""
content = content.replace(old_close, new_close)

with open('lib/features/pregnancy/act_pregnancy_hub.dart', 'w') as f:
    f.write(content)

