import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/yoga_models.dart';
import 'act_pose_detail_v2.dart';

/// Routine detail screen with auto-play timer per pose + manual tap option
class RoutineDetailScreen extends StatefulWidget {
  final YogaRoutine routine;

  const RoutineDetailScreen({Key? key, required this.routine}) : super(key: key);

  @override
  State<RoutineDetailScreen> createState() => _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends State<RoutineDetailScreen>
    with TickerProviderStateMixin {
  List<RoutinePose> _poses = [];
  Map<String, YogaPose> _poseMap = {};
  bool _loading = true;

  // Player state
  bool _isPlaying = false;
  int _currentIndex = 0;
  int _secondsLeft = 0;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _fetchPoses();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _fetchPoses() async {
    try {
      // Fetch routine poses ordered
      final rp = await Supabase.instance.client
          .from('yoga_routine_poses')
          .select('*')
          .eq('routine_id', widget.routine.id)
          .order('sort_order');

      final List<RoutinePose> routinePoses = (rp as List).map((j) => RoutinePose.fromJson(j)).toList();

      if (routinePoses.isNotEmpty) {
        // Fetch all linked poses in one call
        final poseIds = routinePoses.map((rp) => rp.poseId).toList();
        final posesRes = await Supabase.instance.client
            .from('yoga_poses')
            .select('*')
            .inFilter('id', poseIds);

        final poses = (posesRes as List).map((j) => YogaPose.fromJson(j)).toList();
        _poseMap = {for (var p in poses) p.id: p};

        // Attach pose objects
        for (var rp in routinePoses) {
          rp.pose = _poseMap[rp.poseId];
        }
      }

      if (mounted) {
        setState(() {
          _poses = routinePoses;
          _loading = false;
          if (_poses.isNotEmpty) _secondsLeft = _poses[0].durationSeconds;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startTimer() {
    setState(() => _isPlaying = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          // Move to next
          if (_currentIndex < _poses.length - 1) {
            _currentIndex++;
            _secondsLeft = _poses[_currentIndex].durationSeconds;
          } else {
            // Done
            t.cancel();
            _isPlaying = false;
            _showCompletionDialog();
          }
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isPlaying = false);
  }

  void _jumpTo(int index) {
    _timer?.cancel();
    setState(() {
      _currentIndex = index;
      _secondsLeft = _poses[index].durationSeconds;
      _isPlaying = false;
    });
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Routine Complete!', textAlign: TextAlign.center),
        content: Text(
          'You completed ${widget.routine.title}!\n${widget.routine.durationMinutes} minutes of mindful movement.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Finish')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() { _currentIndex = 0; _secondsLeft = _poses[0].durationSeconds; });
            },
            child: const Text('Repeat'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return m > 0 ? '$m:${s.toString().padLeft(2, '0')}' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final routine = widget.routine;
    final currentPose = _poses.isNotEmpty ? _poses[_currentIndex] : null;
    final currentPoseData = currentPose?.pose;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero Header ──────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF9D88E3),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9D88E3), Color(0xFF7551D4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      if (routine.imageUrl != null && routine.imageUrl!.isNotEmpty)
                        ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(routine.imageUrl!, width: 80, height: 80, fit: BoxFit.cover))
                      else
                        Text(routine.emoji, style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 8),
                      Text(routine.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('${routine.durationMinutes} min · ${routine.difficulty}', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: _loading
                ? const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
                : Column(
                    children: [
                      // ── Info Pills ──────────────────────────────
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            _infoPill('🎯', routine.goal.isNotEmpty ? routine.goal : 'Wellness'),
                            const SizedBox(width: 8),
                            _infoPill('📅', routine.bestPhase.isNotEmpty ? routine.bestPhase.first : 'All Phases'),
                            const SizedBox(width: 8),
                            if (routine.isPeriodSafe) _infoPill('🩸', 'Period Safe'),
                            if (routine.isPregnancySafe) _infoPill('🤰', 'Pregnancy Safe'),
                          ],
                        ),
                      ),

                      if (routine.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(routine.description, style: TextStyle(color: Colors.grey[600], fontSize: 14, height: 1.5)),
                        ),
                      const SizedBox(height: 16),

                      // ── Current Pose Player ─────────────────────
                      if (currentPoseData != null)
                        _buildPlayer(currentPoseData, currentPose!),

                      const SizedBox(height: 24),

                      // ── Pose List ─────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Text('Poses in this Routine', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Text('${_poses.length} poses', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _poses.length,
                        itemBuilder: (ctx, i) => _buildPoseListItem(i),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer(YogaPose pose, RoutinePose rp) {
    final progress = _secondsLeft / rp.durationSeconds;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9D88E3), Color(0xFF7551D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 1 - progress,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pose ${_currentIndex + 1} of ${_poses.length}', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11)),
              Text(_formatTime(_secondsLeft), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          // Current pose display
          AnimatedBuilder(
            animation: _pulseController,
            builder: (ctx, _) => Transform.scale(
              scale: _isPlaying ? (1.0 + _pulseController.value * 0.05) : 1.0,
              child: pose.imageUrl != null && pose.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(pose.imageUrl!, width: 140, height: 140, fit: BoxFit.cover),
                    )
                  : Text(pose.emoji, style: const TextStyle(fontSize: 64)),
            ),
          ),
          const SizedBox(height: 8),
          Text(pose.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          if (pose.sanskrit.isNotEmpty)
            Text(pose.sanskrit, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, fontStyle: FontStyle.italic)),
          const SizedBox(height: 12),
          if (pose.breathing.isNotEmpty)
            Text('💨 ${pose.breathing}', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Previous
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 32),
                onPressed: _currentIndex > 0 ? () => _jumpTo(_currentIndex - 1) : null,
              ),
              // Play / Pause
              GestureDetector(
                onTap: _isPlaying ? _pauseTimer : _startTimer,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 12)]),
                  child: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: const Color(0xFF7551D4), size: 36),
                ),
              ),
              // Next
              IconButton(
                icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 32),
                onPressed: _currentIndex < _poses.length - 1 ? () => _jumpTo(_currentIndex + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPoseListItem(int i) {
    final rp = _poses[i];
    final pose = rp.pose;
    final isCurrent = i == _currentIndex;

    return GestureDetector(
      onTap: () {
        if (pose != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => PoseDetailV2Screen(pose: pose)));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrent ? const Color(0xFF9D88E3).withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isCurrent ? Border.all(color: const Color(0xFF9D88E3), width: 1.5) : null,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        ),
        child: Row(
          children: [
            // Index / done indicator
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCurrent ? const Color(0xFF9D88E3) : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isCurrent
                    ? const Icon(Icons.play_arrow, color: Colors.white, size: 18)
                    : Text('${i + 1}', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
              child: pose?.imageUrl != null && pose!.imageUrl!.isNotEmpty
                  ? ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.network(pose.imageUrl!, width: 40, height: 40, fit: BoxFit.cover))
                  : Text(pose?.emoji ?? '🧘', style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pose?.name ?? 'Pose', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  if (pose?.sanskrit.isNotEmpty ?? false)
                    Text(pose!.sanskrit, style: TextStyle(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            // Duration
            Text(_formatTime(rp.durationSeconds), style: const TextStyle(color: Color(0xFF9D88E3), fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(width: 4),
            const Icon(Icons.info_outline_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF9D88E3).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('$emoji $label', style: const TextStyle(fontSize: 12, color: Color(0xFF7551D4), fontWeight: FontWeight.w500)),
    );
  }
}
