import sys

with open('lib/features/profile/act_profile.dart', 'r') as f:
    lines = f.readlines()

start_idx = -1
end_idx = -1

for i, line in enumerate(lines):
    if line.startswith('  @override\n') and lines[i+1].startswith('  Widget build(BuildContext context) {'):
        start_idx = i
    elif line.startswith('  Widget build(BuildContext context) {'):
        if start_idx == -1:
            start_idx = i
    if start_idx != -1 and line.startswith('  void _showGoalSelectionSheet(BuildContext context, BloomState state) {'):
        end_idx = i
        break

if start_idx == -1 or end_idx == -1:
    print("Could not find bounds")
    sys.exit(1)

new_build = """  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: widget.isTab
          ? null
          : AppBar(
              backgroundColor: BloomColors.scaffoldBg,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: BloomColors.textDark),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "Settings",
                style: TextStyle(
                  color: BloomColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Outfit',
                ),
              ),
              centerTitle: true,
            ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (widget.isTab) ...[
            const SizedBox(height: 40),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: BloomColors.textDark),
                  onPressed: () {},
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      "Settings",
                      style: TextStyle(
                        color: BloomColors.textDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 16),
          ],
          
          _buildProfileHeader(context),
          
          _buildHeader("Subscription"),
          _buildPremiumBanner(context),
          
          _buildHeader("My Bloom"),
          _buildSectionContainer([
            _buildSimpleTile(
              icon: Icons.person_outline,
              title: "My Details",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyDetailsScreen(state: widget.state),
                  ),
                ).then((_) => setState(() {}));
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.star_outline,
              title: "Achievements",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AchievementsScreen(state: widget.state),
                  ),
                );
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.document_scanner_outlined,
              title: "Medical & Lab Reports",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LabReportAnalyzerScreen(state: widget.state),
                  ),
                );
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.favorite_outline,
              title: "Saved Products",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SavedProductsScreen(state: widget.state),
                  ),
                );
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.alarm,
              title: "Reminders",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RemindersScreen(state: widget.state),
                  ),
                );
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.book_outlined,
              title: "My Diary",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Scaffold(
                      appBar: AppBar(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      body: JournalTab(state: widget.state),
                    ),
                  ),
                );
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.monitor_weight_outlined,
              title: "Body Metrics",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WeightAnalyticsScreen(state: widget.state),
                  ),
                );
              },
            ),
          ]),
          
          _buildHeader("Other"),
          _buildSectionContainer([
            _buildSimpleTile(
              icon: Icons.flag_outlined,
              title: "Current Goal",
              onTap: () {
                _showGoalSelectionSheet(context, widget.state);
              },
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.star_border,
              title: "Rate the app",
              onTap: () {},
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.chat_bubble_outline,
              title: "Feedback",
              onTap: () {},
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.description_outlined,
              title: "Terms of Use",
              onTap: () {},
            ),
            _buildDivider(),
            _buildSimpleTile(
              icon: Icons.privacy_tip_outlined,
              title: "Privacy Policy",
              onTap: () {},
            ),
          ]),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: BloomColors.primary.withOpacity(0.6), width: 2),
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [BloomColors.primary, BloomColors.gradientBottom],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitials(widget.state.name),
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${widget.state.name.isNotEmpty ? widget.state.name : 'Bestie'}",
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6BCB9B),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        "SYNCED TODAY",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6BCB9B),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade100,
      indent: 56,
      endIndent: 16,
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 28, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: BloomColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: 'Outfit',
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSimpleTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: BloomColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: BloomColors.primary, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: BloomColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBanner(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MySubscriptionScreen(state: widget.state),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: BloomColors.screenGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Bloom Premium",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Manage your subscription",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
"""

if start_idx != -1 and end_idx != -1:
    lines = lines[:start_idx] + [new_build] + lines[end_idx:]
    with open('lib/features/profile/act_profile.dart', 'w') as f:
        f.writelines(lines)
    print("Replacement successful")
else:
    print("Error: Could not find bounds.")

