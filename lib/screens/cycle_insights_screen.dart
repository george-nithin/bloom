import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/bloom_state.dart';
import 'routine_detail_screen.dart';

class CycleInsightsScreen extends StatefulWidget {
  final int dayNumber;
  final String phase;

  const CycleInsightsScreen({Key? key, required this.dayNumber, required this.phase}) : super(key: key);

  @override
  State<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

class _CycleInsightsScreenState extends State<CycleInsightsScreen> {
  Map<String, dynamic>? _insightData;
  List<dynamic> _routines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final client = Supabase.instance.client;
      
      int normalizedDay = widget.dayNumber;
      if (normalizedDay > 28) normalizedDay = 28;
      if (normalizedDay < 1) normalizedDay = 1;

      String dbPhase = widget.phase.toLowerCase();
      if (dbPhase == 'menstrual') dbPhase = 'period';

      final insightRes = await client
          .from('cycle_days')
          .select()
          .eq('day_number', normalizedDay)
          .maybeSingle();

      final routineRes = await client
          .from('routines')
          .select()
          .contains('target_phases', [dbPhase]);

      setState(() {
        _insightData = insightRes;
        _routines = routineRes;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching cycle insights: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: BloomColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFFD166), width: 4),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.water_drop, color: BloomColors.primary, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Cycle Day ${widget.dayNumber}",
                    style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  Text(
                    "Current - ${widget.phase}",
                    style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 32),
                  
                  if (_insightData != null) ...[
                    Text(
                      _insightData!['description'] ?? "Listen to your body today.",
                      style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[800], height: 1.5),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 24),
                    
                    if (_insightData!['foods_to_eat'] != null) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "What to Eat",
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _insightData!['foods_to_eat'],
                        style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[800]),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],

                  if (_routines.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Suggested Routines",
                        style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _routines.length,
                        itemBuilder: (context, index) {
                          final routine = _routines[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => RoutineDetailScreen(routineId: routine['id'], routineTitle: routine['title']),
                              ));
                            },
                            child: Container(
                              width: 160,
                              margin: const EdgeInsets.only(right: 16),
                              decoration: BoxDecoration(
                                color: BloomColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFFD166),
                                        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(Icons.self_improvement, size: 64, color: Colors.white),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Text(
                                      routine['title'] ?? "",
                                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  ]
                ],
              ),
            ),
    );
  }
}
