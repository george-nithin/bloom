import '../../theme/bloom_theme.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoutineDetailScreen extends StatefulWidget {
  final String routineId;
  final String routineTitle;

  const RoutineDetailScreen({
    Key? key,
    required this.routineId,
    required this.routineTitle,
  }) : super(key: key);

  @override
  State<RoutineDetailScreen> createState() => _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends State<RoutineDetailScreen> {
  Map<String, dynamic>? _routine;
  List<dynamic> _steps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRoutineDetails();
  }

  Future<void> _fetchRoutineDetails() async {
    try {
      final client = Supabase.instance.client;
      final routineRes = await client.from('routines').select().eq('id', widget.routineId).maybeSingle();
      final stepsRes = await client.from('routine_steps').select().eq('routine_id', widget.routineId).order('step_order', ascending: true);

      setState(() {
        _routine = routineRes;
        _steps = stepsRes;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching routine details: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startRoutine() {
    if (_steps.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RoutinePlayerScreen(steps: _steps, routineTitle: widget.routineTitle),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: BloomColors.primary)),
      );
    }

    if (_routine == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.routineTitle)),
        body: const Center(child: Text("Routine not found.")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.routineTitle,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                ),
              ),
              background: _routine!['hero_image_url'] != null
                  ? Image.network(
                      _routine!['hero_image_url'],
                      fit: BoxFit.cover,
                    )
                  : Container(color: BloomColors.primary),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.timer, color: Color(0xFFA89B94), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "${_routine!['duration_minutes'] ?? 0} mins",
                        style: GoogleFonts.outfit(fontSize: 16, color: const Color(0xFFA89B94)),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: _startRoutine,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Start"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BloomColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "About this routine",
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _routine!['description'] ?? "",
                    style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700], height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    "Poses & Exercises",
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final step = _steps[index];
                final durationSecs = step['duration_seconds'] as int;
                final mins = durationSecs ~/ 60;
                final secs = durationSecs % 60;
                final durationStr = "${mins > 0 ? '$mins m ' : ''}${secs > 0 ? '$secs s' : ''}".trim();

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  leading: step['image_url'] != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(step['image_url'], width: 60, height: 60, fit: BoxFit.cover),
                        )
                      : Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: BloomColors.scaffoldBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text("${index + 1}", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                          ),
                        ),
                  title: Text(
                    step['title'],
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    durationStr,
                    style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.primary, fontWeight: FontWeight.w600),
                  ),
                );
              },
              childCount: _steps.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class RoutinePlayerScreen extends StatefulWidget {
  final List<dynamic> steps;
  final String routineTitle;

  const RoutinePlayerScreen({Key? key, required this.steps, required this.routineTitle}) : super(key: key);

  @override
  State<RoutinePlayerScreen> createState() => _RoutinePlayerScreenState();
}

class _RoutinePlayerScreenState extends State<RoutinePlayerScreen> {
  int _currentStepIndex = 0;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _startStep(_currentStepIndex);
  }

  void _startStep(int index) {
    if (index >= widget.steps.length) {
      // Done
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _currentStepIndex = index;
      _remainingSeconds = widget.steps[index]['duration_seconds'] as int;
      _isPaused = false;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;

      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _startStep(_currentStepIndex + 1);
        }
      });
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _nextStep() {
    _timer?.cancel();
    _startStep(_currentStepIndex + 1);
  }

  void _prevStep() {
    if (_currentStepIndex > 0) {
      _timer?.cancel();
      _startStep(_currentStepIndex - 1);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentStepIndex];
    final progress = 1.0 - (_remainingSeconds / (step['duration_seconds'] as int));

    return Scaffold(
      backgroundColor: const Color(0xFF2D1B14), // Dark immersive background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.routineTitle,
          style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Image / Visual
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: BloomColors.primary.withOpacity(0.2), blurRadius: 30, spreadRadius: 5)
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: step['image_url'] != null
                      ? Image.network(step['image_url'], fit: BoxFit.cover, width: double.infinity)
                      : Container(color: Colors.grey[800], width: double.infinity),
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Text Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    Text(
                      step['title'],
                      style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      step['description'] ?? "",
                      style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[400], height: 1.5),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            
            // Timer & Controls
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                  Text(
                    _formatTime(_remainingSeconds),
                    style: GoogleFonts.outfit(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  
                  // Progress Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(BloomColors.primary),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _currentStepIndex > 0 ? _prevStep : null,
                        icon: const Icon(Icons.skip_previous),
                        color: Colors.white,
                        iconSize: 36,
                        disabledColor: Colors.white24,
                      ),
                      const SizedBox(width: 24),
                      GestureDetector(
                        onTap: _togglePause,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: BloomColors.primary,
                          ),
                          child: Icon(
                            _isPaused ? Icons.play_arrow : Icons.pause,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        onPressed: _currentStepIndex < widget.steps.length - 1 ? _nextStep : null,
                        icon: const Icon(Icons.skip_next),
                        color: Colors.white,
                        iconSize: 36,
                        disabledColor: Colors.white24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
