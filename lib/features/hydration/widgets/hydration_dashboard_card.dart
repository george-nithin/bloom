import 'package:flutter/material.dart';
import '../services/hydration_state.dart';

class HydrationDashboardCard extends StatelessWidget {
  final HydrationState hydrationState;
  final VoidCallback onAddWater;
  final VoidCallback onTap;

  const HydrationDashboardCard({
    Key? key,
    required this.hydrationState,
    required this.onAddWater,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 160,
          child: Row(
            children: [
              // Left Section
              Expanded(
                flex: 6,
                child: Container(
                  color: const Color(0xFF649EBC),
                  padding: const EdgeInsets.all(20),
                  child: Stack(
                    children: [
                      // Bubbles graphic simulation using icons
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(
                          Icons.bubble_chart,
                          color: Colors.white.withValues(alpha: 0.15),
                          size: 140,
                        ),
                      ),
                      Positioned(
                        right: 40,
                        bottom: 40,
                        child: Icon(
                          Icons.circle_outlined,
                          color: Colors.white.withValues(alpha: 0.1),
                          size: 80,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Hydration\nMeasurements",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              height: 1.2,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            "Goal",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                "${hydrationState.today.actualConsumedMl}",
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Inter',
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                "ml",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Right Section
              Expanded(
                flex: 4,
                child: GestureDetector(
                  onTap: onAddWater,
                  child: Container(
                    color: const Color(0xFFE5F1F8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/glass_of_water.png',
                          fit: BoxFit.cover,
                        ),
                        // Small hint that you can tap the glass to add water
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
