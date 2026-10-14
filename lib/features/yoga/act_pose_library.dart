import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/yoga_models.dart';
import 'act_pose_detail_v2.dart';

class PoseLibraryScreen extends StatefulWidget {
  const PoseLibraryScreen({Key? key}) : super(key: key);

  @override
  State<PoseLibraryScreen> createState() => _PoseLibraryScreenState();
}

class _PoseLibraryScreenState extends State<PoseLibraryScreen> {
  List<YogaPose> _allPoses = [];
  List<YogaPose> _filtered = [];
  bool _loading = true;

  String _searchQuery = '';
  String _selectedDifficulty = 'All';
  String _selectedPhase = 'All';
  String _selectedCategory = 'All';

  final List<String> _difficulties = ['All', 'Beginner', 'Intermediate', 'Advanced'];
  final List<String> _phases = ['All', 'Period', 'Follicular', 'Ovulation', 'Luteal'];

  @override
  void initState() {
    super.initState();
    _fetchPoses();
  }

  Future<void> _fetchPoses() async {
    try {
      final res = await Supabase.instance.client.from('yoga_poses').select('*').eq('is_active', true).order('name');
      if (mounted) {
        final poses = (res as List).map((j) => YogaPose.fromJson(j)).toList();
        setState(() {
          _allPoses = poses;
          _filtered = poses;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _allPoses.where((p) {
        final matchSearch = _searchQuery.isEmpty ||
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.sanskrit.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.category.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchDiff = _selectedDifficulty == 'All' || p.difficulty == _selectedDifficulty;
        final matchPhase = _selectedPhase == 'All' || p.bestPhase.contains(_selectedPhase);
        final matchCat = _selectedCategory == 'All' || p.category == _selectedCategory;
        return matchSearch && matchDiff && matchPhase && matchCat;
      }).toList();
    });
  }


  Color _difficultyColor(String d) {
    switch (d) {
      case 'Beginner':     return const Color(0xFF26de81);
      case 'Intermediate': return const Color(0xFFFFCA57);
      case 'Advanced':     return const Color(0xFFFF6B8A);
      default:             return const Color(0xFF9D88E3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Pose Library', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Search + Filters ──────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (v) { _searchQuery = v; _applyFilters(); },
                    decoration: const InputDecoration(
                      hintText: 'Search poses...',
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Filter chips row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Difficulty
                      ..._difficulties.map((d) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(d, style: const TextStyle(fontSize: 12)),
                          selected: _selectedDifficulty == d,
                          onSelected: (_) { _selectedDifficulty = d; _applyFilters(); },
                          selectedColor: const Color(0xFF9D88E3).withOpacity(0.2),
                          checkmarkColor: const Color(0xFF9D88E3),
                        ),
                      )),
                      const VerticalDivider(width: 16),
                      // Phase
                      ..._phases.skip(1).map((p) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(p, style: const TextStyle(fontSize: 12)),
                          selected: _selectedPhase == p,
                          onSelected: (_) { _selectedPhase = _selectedPhase == p ? 'All' : p; _applyFilters(); },
                          selectedColor: const Color(0xFFFF6B8A).withOpacity(0.2),
                          checkmarkColor: const Color(0xFFFF6B8A),
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Count ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text('${_filtered.length} poses', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500)),
              ],
            ),
          ),

          // ── Grid ───────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? const Center(child: Text('No poses found'))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) => _buildPoseCard(_filtered[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoseCard(YogaPose pose) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PoseDetailV2Screen(pose: pose))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji hero
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: pose.imageUrl != null && pose.imageUrl!.isNotEmpty ? Colors.black12 : null,
                gradient: pose.imageUrl == null || pose.imageUrl!.isEmpty ? LinearGradient(
                  colors: [const Color(0xFF9D88E3).withOpacity(0.15), const Color(0xFFFF6B8A).withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ) : null,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: pose.imageUrl != null && pose.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(pose.imageUrl!, fit: BoxFit.cover),
                    )
                  : Center(child: Text(pose.emoji, style: const TextStyle(fontSize: 48))),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pose.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (pose.sanskrit.isNotEmpty)
                    Text(pose.sanskrit, style: TextStyle(fontSize: 10, color: Colors.grey[500], fontStyle: FontStyle.italic), maxLines: 1),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _difficultyColor(pose.difficulty).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(pose.difficulty, style: TextStyle(fontSize: 10, color: _difficultyColor(pose.difficulty), fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 6),
                      Text('${pose.durationSeconds}s', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
