import sys
import os

frag_cycle_path = "/Users/nithin/bloom/lib/features/cycle/frag_cycle.dart"

with open(frag_cycle_path, "r") as f:
    content = f.read()

# Replace the build method
build_method_old = """  @override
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
                const SizedBox(height: 32),
                
                if (widget.state.hydrationState != null)
                  AnimatedBuilder(
                    animation: widget.state.hydrationState!,
                    builder: (context, child) {
                      return HydrationDashboardCard(
                        hydrationState: widget.state.hydrationState!,
                        onAddWater: () {
                          widget.state.hydrationState!.addDrink(widget.state.hydrationState!.settings.defaultCupSizeMl);
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HydrationDashboardScreen(
                                hydrationState: widget.state.hydrationState!,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  
                if (widget.state.hydrationState != null) const SizedBox(height: 32),

                DottedActionButton(
                  text: "Log Today's Health",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DailyHealthLogScreen(state: widget.state)),
                    ).then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 32),
              ] else ...[
                _buildLoggingActions(),
              ]
            ],
          ),
        ),
      ),
    );
  }"""

build_method_new = """  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 140, left: 12, right: 12, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCalendar(),
                  const SizedBox(height: 16),
                  _buildCalendarLegend(),
                  const SizedBox(height: 24),
                  if (!_isLoggingPeriod) ...[
                    if (!widget.state.isPregnant) _buildFilters(),
                    if (!widget.state.isPregnant) const SizedBox(height: 32),
                    
                    widget.state.isPregnant ? _buildPregnancyDashboard() : _buildPeriodDashboard(),
                    
                    const SizedBox(height: 32),
                    
                    if (widget.state.hydrationState != null)
                      AnimatedBuilder(
                        animation: widget.state.hydrationState!,
                        builder: (context, child) {
                          return HydrationDashboardCard(
                            hydrationState: widget.state.hydrationState!,
                            onAddWater: () {
                              widget.state.hydrationState!.addDrink(widget.state.hydrationState!.settings.defaultCupSizeMl);
                            },
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HydrationDashboardScreen(
                                    hydrationState: widget.state.hydrationState!,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ] else ...[
                    _buildLoggingActions(),
                  ]
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: BloomColors.scaffoldBg.withValues(alpha: 0.85),
                ),
                padding: const EdgeInsets.only(top: 8, left: 12, right: 12, bottom: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    _buildStickyLogButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyLogButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.state.isPregnant 
              ? [const Color(0xFFB07FD4), const Color(0xFF8B5A96)] 
              : [const Color(0xFFFC5C82), const Color(0xFFE85D75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (widget.state.isPregnant ? const Color(0xFFB07FD4) : const Color(0xFFFC5C82)).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DailyHealthLogScreen(state: widget.state)),
            ).then((_) => setState(() {}));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      widget.state.isPregnant ? Icons.pregnant_woman : Icons.favorite, 
                      color: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Log Today's Health",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }"""

content = content.replace(build_method_old, build_method_new)

# Calendar day building logic replacement
calendar_cell_old = """            Widget dayWidget = Container(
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
                       style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                     ),
                   ),
                 ],
               );
            }"""

calendar_cell_new = """            Widget dayWidget = Container(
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
            );

            if (!isPregnancyMode) {
               if (isLoggedPeriod) {
                  dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("🩸", style: TextStyle(fontSize: 10)))]);
               } else if (isOvulation) {
                  dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("🥚", style: TextStyle(fontSize: 10)))]);
               } else if (isFertile) {
                  dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("💗", style: TextStyle(fontSize: 10)))]);
               } else if (isPMS) {
                  dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("⚠", style: TextStyle(fontSize: 10)))]);
               }
            } else {
               // Pregnancy Mode Indicators
               if (prediction.pregnancyWeek != null && prediction.pregnancyWeek! >= 0) {
                 bool isWeekStart = widget.state.pregnancyStartDate != null && date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0;
                 if (isWeekStart) {
                   dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("👶", style: TextStyle(fontSize: 10)))]);
                 } else if (date.day % 14 == 0) { // Mock doctor appointment
                   dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("🩺", style: TextStyle(fontSize: 10)))]);
                 } else if (date.day % 5 == 0) { // Mock milestone
                   dayWidget = Stack(alignment: Alignment.center, children: [dayWidget, const Positioned(bottom: -2, child: Text("❤️", style: TextStyle(fontSize: 10)))]);
                 }
               }
            }"""

content = content.replace(calendar_cell_old, calendar_cell_new)

legend_old = """  Widget _buildCalendarLegend() {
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
  }"""

legend_new = """  Widget _buildCalendarLegend() {
    bool isPregnancyMode = widget.state.isPregnant;

    if (isPregnancyMode) {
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
                _legendItem("Pregnancy Day", color: const Color(0xFFF1E9FA)),
                _legendItem("👶 Week Start", color: const Color(0xFFB07FD4)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _legendItem("🩺 Doctor", color: Colors.transparent),
                _legendItem("❤️ Milestone", color: Colors.transparent),
                _legendItem("📍 Ultrasound", color: Colors.transparent),
              ],
            ),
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
              _legendItem("🩸 Logged Period", color: const Color(0xFFE5CCFF)),
              _legendItem("Predicted Period", border: Border.all(color: const Color(0xFFB07FD4).withOpacity(0.5), width: 1.5)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _legendItem("💗 Fertile Window", color: const Color(0xFFFFE4EC)),
              _legendItem("🥚 Ovulation", color: const Color(0xFFFC5C82)),
              _legendItem("⚠ PMS", color: Colors.transparent),
            ],
          ),
        ],
      ),
    );
  }"""

content = content.replace(legend_old, legend_new)


dashboard_old = """  Widget _buildCycleStats() {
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
          style: TextStyle(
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
  }"""

dashboard_new = """  Widget _buildPeriodDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Icon(Icons.drag_handle, color: Color(0xFFE0D5D0))),
        const SizedBox(height: 24),
        const Text(
          "About Your Cycle",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard(icon: Icons.sync, title: "Cycle\nLength", value: "${widget.state.cyLen} days")),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard(icon: Icons.water_drop, title: "Period\nLength", value: "${widget.state.pLen} days")),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.history,
           title: "Days since last period",
           value: _getDaysSinceLastPeriod(),
           isWide: true,
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.spa,
           title: "Current Hormonal Phase",
           value: "Luteal Phase", // Mock for now
           isWide: true,
        ),
      ],
    );
  }

  Widget _buildPregnancyDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Icon(Icons.drag_handle, color: Color(0xFFE0D5D0))),
        const SizedBox(height: 24),
        const Text(
          "About Your Pregnancy",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard(icon: Icons.child_care, title: "Current\nTrimester", value: "2nd")),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard(icon: Icons.event, title: "Days\nRemaining", value: "112 days")),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.monitor_weight_outlined,
           title: "Baby Size Comparison",
           value: "Size of a Papaya",
           isWide: true,
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.favorite_border,
           title: "Baby Development",
           value: "Baby's hearing is improving",
           isWide: true,
        ),
      ],
    );
  }"""

content = content.replace(dashboard_old, dashboard_new)

with open(frag_cycle_path, "w") as f:
    f.write(content)

