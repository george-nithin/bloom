import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WeightModal extends StatefulWidget {
  final double? initialWeightKg;
  final double? initialHeightCm;
  final Function(double weightKg) onSave;

  const WeightModal({
    Key? key,
    this.initialWeightKg,
    this.initialHeightCm,
    required this.onSave,
  }) : super(key: key);

  @override
  State<WeightModal> createState() => _WeightModalState();
}

class _WeightModalState extends State<WeightModal> {
  late double _weight;
  bool _isKg = true;
  bool _showBmi = true;

  @override
  void initState() {
    super.initState();
    _weight = widget.initialWeightKg ?? 60.0;
  }

  double get _displayWeight => _isKg ? _weight : _weight * 2.20462;
  
  void _updateWeight(double change) {
    setState(() {
      if (_isKg) {
        _weight += change;
      } else {
        // change is in lbs, convert to kg
        _weight += change / 2.20462;
      }
      if (_weight < 0) _weight = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text(
                  "Weight",
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    widget.onSave(_weight);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFC5C82),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          
          // Toggle kg / lb
          Container(
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F5FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _isKg = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isKg ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: _isKg ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
                    ),
                    child: Text(
                      "kg",
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: _isKg ? const Color(0xFFFC5C82) : Colors.grey,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isKg = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      color: !_isKg ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: !_isKg ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
                    ),
                    child: Text(
                      "lb",
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: !_isKg ? const Color(0xFFFC5C82) : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Weight Display & Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircleButton(Icons.remove, () => _updateWeight(-0.1)),
                Container(
                  color: const Color(0xFFFFE4EC),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    _displayWeight.toStringAsFixed(2),
                    style: GoogleFonts.outfit(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.delete_outline, color: Colors.grey),
                    const SizedBox(width: 8),
                    _buildCircleButton(Icons.add, () => _updateWeight(0.1)),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 48),
          
          // BMI Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "BMI (kg/m²)",
                        style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Switch(
                        value: _showBmi,
                        onChanged: (val) => setState(() => _showBmi = val),
                        activeColor: const Color(0xFFFC5C82),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_showBmi) ...[
                    Text(
                      "● Normal",
                      style: GoogleFonts.outfit(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    // Mock BMI Scale Bar
                    Row(
                      children: [
                        _buildBmiSegment(const Color(0xFFA1E3CB), 1),
                        const SizedBox(width: 4),
                        _buildBmiSegment(const Color(0xFF6B9BFA), 2),
                        const SizedBox(width: 4),
                        _buildBmiSegment(const Color(0xFF86D572), 2),
                        const SizedBox(width: 4),
                        _buildBmiSegment(const Color(0xFFFFD166), 2),
                        const SizedBox(width: 4),
                        _buildBmiSegment(BloomColors.gradientBottom, 2),
                        const SizedBox(width: 4),
                        _buildBmiSegment(const Color(0xFFEF476F), 2),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Height", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("${widget.initialHeightCm ?? 160.0} cm >", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ]
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Forum Link
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Forum #Fitness & Weight loss#",
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCircleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Color(0xFFFFE4EC),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFFFC5C82)),
      ),
    );
  }
  
  Widget _buildBmiSegment(Color color, int flex) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
