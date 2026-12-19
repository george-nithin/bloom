import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;

import '../../domain/reproductive/reproductive.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

class CycleHeroWidget extends StatefulWidget {
  const CycleHeroWidget({Key? key}) : super(key: key);

  @override
  State<CycleHeroWidget> createState() => _CycleHeroWidgetState();
}

class _CycleHeroWidgetState extends State<CycleHeroWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fertilityBandLabel(FertilityBand? band) {
    return switch (band) {
      FertilityBand.peak => 'Peak',
      FertilityBand.high => 'High',
      FertilityBand.moderate => 'Moderate',
      FertilityBand.low => 'Low',
      null => '--',
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final cycInfo = state.cycInfo();
    final resolved = state.resolveOvulationAndFertility();
    final dayState = resolved.dayState;
    final ssotPred = resolved.periodPrediction.value;
    final ssotOv = resolved.ovulation.value;
    final expectedOvulation = ssotOv != null
        ? DateTime(
            ssotOv.estimatedOvulationDate.year,
            ssotOv.estimatedOvulationDate.month,
            ssotOv.estimatedOvulationDate.day,
          )
        : null;
    final daysUntilNextPeriod = ssotPred?.daysUntilPredictedStart;
    final cycleDay = dayState.cycleDay.value;
    final pregnancyWeek =
        dayState.pregnancyStatus?.value?.gestationalAge?.displayWeek;
    final isPregnancyMode = state.isPregnant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // The Animated Organic Background
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: SizedBox(
              height: 480,
              width: double.infinity,
              child: Stack(
                children: [
                  // Base background
                  Container(
                    color: const Color(0xFFF9F0FF), // Very soft purple/pink base
                  ),
                  
                  // Animated Blobs
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final t = _controller.value * 2 * math.pi;
                      return Stack(
                        children: [
                          _buildBlob(
                            color: const Color(0xFFD2B4FE), // Lavender
                            size: 280,
                            x: math.cos(t) * 50 - 20,
                            y: math.sin(t) * 30 - 50,
                          ),
                          _buildBlob(
                            color: const Color(0xFFFFB3D9), // Soft pink
                            size: 320,
                            x: math.sin(t + math.pi/2) * 60 + 80,
                            y: math.cos(t + math.pi/2) * 40 + 60,
                          ),
                          _buildBlob(
                            color: const Color(0xFFC4E4FF), // Soft blue
                            size: 250,
                            x: math.cos(t + math.pi) * 40 + 20,
                            y: math.sin(t + math.pi) * 50 + 150,
                          ),
                        ],
                      );
                    },
                  ),
                  
                  // Glassmorphism Blur Layer
                  BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),

                  // Overlay Content
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Top Chip (Greeting or Day)
                          _buildGreetingChip(state.greetTxt().toUpperCase()),
                          
                          const SizedBox(height: 24),
                          
                          // Main Title (Phase)
                          Text(
                            "BLOOM PHASE",
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: BloomColors.textDark.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isPregnancyMode ? "Pregnancy Era" : _formatPhaseName(cycInfo.phase),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 36,
                              fontWeight: FontWeight.w500,
                              height: 1.1,
                              letterSpacing: -0.5,
                              color: BloomColors.textDark,
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Subtitle Action Chip
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.favorite_rounded, size: 16, color: BloomColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  cycInfo.sub,
                                  style: GoogleFonts.roboto(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const Spacer(),
                          
                          // Bottom Metrics Grid
                          if (!isPregnancyMode)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildMetricCard(
                                    title: "Next Period",
                                    value: _formatDatePrediction(state.getNextPredictedPeriodDate()),
                                    sub: daysUntilNextPeriod != null && daysUntilNextPeriod >= 0
                                        ? "in $daysUntilNextPeriod days"
                                        : "in -- days",
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildMetricCard(
                                    title: "Ovulation",
                                    value: _formatDatePrediction(expectedOvulation),
                                    sub: expectedOvulation != null ? "Estimated peak" : "Waiting for data",
                                  ),
                                ),
                              ],
                            ),
                          if (!isPregnancyMode) const SizedBox(height: 12),
                          if (!isPregnancyMode)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildMetricCard(
                                    title: "Cycle Day",
                                    value: "${cycleDay != null && cycleDay > 0 ? cycleDay : '--'}",
                                    sub: "out of ${state.cyLen}",
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildMetricCard(
                                    title: "Pregnancy Chance",
                                    value: _fertilityBandLabel(dayState.fertilityBand.value),
                                    sub: "Based on phase",
                                    icon: Icons.favorite_border,
                                  ),
                                ),
                              ],
                            ),
                            
                          if (isPregnancyMode)
                            _buildMetricCard(
                              title: "Pregnancy Progress",
                              value: "Week ${pregnancyWeek ?? '--'}",
                              sub: "Keep taking care of yourself",
                              fullWidth: true,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob({required Color color, required double size, required double x, required double y}) {
    return Positioned(
      left: x,
      top: y,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildGreetingChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wb_sunny_outlined, size: 14, color: BloomColors.textDark),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.roboto(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({required String title, required String value, required String sub, IconData? icon, bool fullWidth = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    color: BloomColors.textDark.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (icon != null)
                Icon(icon, size: 14, color: BloomColors.textDark.withValues(alpha: 0.5)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: BloomColors.textDark,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: GoogleFonts.roboto(
              fontSize: 11,
              color: BloomColors.textDark.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatPhaseName(String rawPhase) {
    if (rawPhase == "NO DATA YET") return "Welcome to\nBloom";
    
    // Some phases are like "PERIOD ERA — DAY 2" 
    if (rawPhase.contains("—")) {
      final parts = rawPhase.split('—');
      return "${_capitalize(parts[0].trim())}\n${parts[1].trim()}";
    }

    final parts = rawPhase.split(' ');
    if (parts.length > 1) {
      final first = parts[0];
      final rest = parts.sublist(1).join(' ');
      return "${_capitalize(first)}\n${_capitalize(rest)}";
    }
    return _capitalize(rawPhase);
  }
  
  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }
  
  String _formatDatePrediction(DateTime? date) {
    if (date == null) return "--";
    return DateFormat('MMM d').format(date);
  }
}
