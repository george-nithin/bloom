import 'package:flutter/material.dart';
import '../../widgets/animated_liquid_heart.dart';

enum PartnerDialogTab { code, waiting, connected }

class PartnerConnectionDialog extends StatelessWidget {
  final PartnerDialogTab activeTab;
  final String title;
  final String subtitle;
  final String? code;
  final double fillPercentage;
  final VoidCallback? onTabChanged;
  final Widget? customContent;

  const PartnerConnectionDialog({
    Key? key,
    required this.activeTab,
    required this.title,
    required this.subtitle,
    this.code,
    this.fillPercentage = 0.5,
    this.onTabChanged,
    this.customContent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 40,
                spreadRadius: -10,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.handshake_rounded, color: Colors.grey.shade800, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Partner Connection",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.favorite, color: Colors.grey.shade800, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          "Connect",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Segmented Control
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _buildSegment("Code", PartnerDialogTab.code),
                    _buildSegment("Waiting", PartnerDialogTab.waiting),
                    _buildSegment("Status", PartnerDialogTab.connected),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Animated Heart
              AnimatedLiquidHeart(
                fillPercentage: fillPercentage,
                baseColor: const Color(0xFFF3E8FF),
                liquidColor: const Color(0xFF8B5CF6),
              ),
              
              const SizedBox(height: 32),
              
              // Titles
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D1B14),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              if (code != null) ...[
                Text(
                  code!,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              if (customContent != null) ...[
                const SizedBox(height: 24),
                customContent!,
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegment(String text, PartnerDialogTab tab) {
    final isActive = activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          // If we want it interactive. Otherwise just visual.
          if (onTabChanged != null) onTabChanged!();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              color: isActive ? Colors.black87 : Colors.grey.shade500,
            ),
          ),
        ),
      ),
    );
  }
}
