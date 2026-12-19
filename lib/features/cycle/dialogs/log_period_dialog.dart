import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../models/cycle.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/cycle_colors.dart';
import '../../../utils/cycle_validator.dart';

void showLogPeriodDialog(BuildContext context, BloomState state, VoidCallback onUpdate) {
  DateTime? selectedStart;
  DateTime? selectedEnd;
  DateTime dialogMonth = DateTime.now();
  String? validationMessage;
  bool isOverlapWarning = false;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          int daysInMonth = DateUtils.getDaysInMonth(
            dialogMonth.year,
            dialogMonth.month,
          );
          DateTime firstDay = DateTime(
            dialogMonth.year,
            dialogMonth.month,
            1,
          );
          int firstOffset = firstDay.weekday == 7 ? 0 : firstDay.weekday;

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: CycleColors.primary.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.water_drop_rounded,
                                color: CycleColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Log Period',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: CycleColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: CycleColors.bgCream,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: CycleColors.textGray,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: CycleColors.lightPink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        selectedStart == null
                            ? 'Tap the start date of your period'
                            : selectedEnd == null
                            ? '${DateFormat("MMM d").format(selectedStart!)} • Tap end date or tap Save'
                            : '${DateFormat("MMM d").format(selectedStart!)} → ${DateFormat("MMM d").format(selectedEnd!)}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CycleColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Month navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => setDialogState(() {
                            dialogMonth = DateTime(
                              dialogMonth.year,
                              dialogMonth.month - 1,
                            );
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: CycleColors.bgCream,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.chevron_left_rounded,
                              color: CycleColors.textDark,
                              size: 20,
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('MMMM yyyy').format(dialogMonth),
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: CycleColors.textDark,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setDialogState(() {
                            dialogMonth = DateTime(
                              dialogMonth.year,
                              dialogMonth.month + 1,
                            );
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: CycleColors.bgCream,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: CycleColors.textDark,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Weekday headers
                    Row(
                      children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: GoogleFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: (d == 'S')
                                    ? CycleColors.primary
                                    : CycleColors.textGray,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    // Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: daysInMonth + firstOffset,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 3,
                            childAspectRatio: 1.0,
                          ),
                      itemBuilder: (_, index) {
                        if (index < firstOffset) return const SizedBox.shrink();
                        final day = index - firstOffset + 1;
                        final date = DateTime(
                          dialogMonth.year,
                          dialogMonth.month,
                          day,
                        );
                        final isSelected =
                            selectedStart != null &&
                            selectedEnd != null &&
                            !date.isBefore(selectedStart!) &&
                            !date.isAfter(selectedEnd!);
                        final isStart =
                            selectedStart != null &&
                            date.year == selectedStart!.year &&
                            date.month == selectedStart!.month &&
                            date.day == selectedStart!.day;
                        final isEnd =
                            selectedEnd != null &&
                            date.year == selectedEnd!.year &&
                            date.month == selectedEnd!.month &&
                            date.day == selectedEnd!.day;
                        final isToday =
                            date.year == DateTime.now().year &&
                            date.month == DateTime.now().month &&
                            date.day == DateTime.now().day;

                        Color bg = Colors.transparent;
                        Color textC = CycleColors.textDark;
                        BoxBorder? border;

                        if (isStart || isEnd) {
                          bg = CycleColors.primary;
                          textC = Colors.white;
                        } else if (isSelected) {
                          bg = CycleColors.veryLightPink;
                          textC = CycleColors.primary;
                        }
                        if (isToday && !isStart && !isEnd) {
                          border = Border.all(
                            color: CycleColors.primary,
                            width: 1.8,
                          );
                        }

                        // Restrict future dates
                        final today = DateTime.now();
                        final isFuture = date.isAfter(
                          DateTime(today.year, today.month, today.day),
                        );

                        if (isFuture) {
                          return Container(
                            alignment: Alignment.center,
                            child: Text(
                              '$day',
                              style: GoogleFonts.roboto(
                                fontSize: 13,
                                color: CycleColors.borderGray,
                              ),
                            ),
                          );
                        }

                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              validationMessage = null;
                              isOverlapWarning = false;
                              if (selectedStart == null) {
                                selectedStart = date;
                              } else if (selectedEnd == null) {
                                if (date.isBefore(selectedStart!)) {
                                  selectedEnd = selectedStart;
                                  selectedStart = date;
                                } else {
                                  selectedEnd = date;
                                }
                              } else {
                                selectedStart = date;
                                selectedEnd = null;
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(10),
                              border: border,
                              boxShadow: (isStart || isEnd)
                                  ? [
                                      BoxShadow(
                                        color: CycleColors.primary.withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$day',
                              style: GoogleFonts.roboto(
                                fontSize: 13,
                                fontWeight: (isStart || isEnd || isSelected)
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: textC,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    if (validationMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isOverlapWarning
                              ? const Color(0xFFFFF8E1)
                              : const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isOverlapWarning
                                ? const Color(0xFFFFB300)
                                : const Color(0xFFE53935),
                          ),
                        ),
                        child: Text(
                          validationMessage!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isOverlapWarning
                                ? const Color(0xFF795548)
                                : const Color(0xFFC62828),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else
                      const SizedBox(height: 6),
                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: CycleColors.borderLightGray,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.roboto(
                                color: CycleColors.textGray,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow:
                                  (selectedStart != null)
                                  ? [
                                      BoxShadow(
                                        color: CycleColors.primary.withValues(alpha: 0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: ElevatedButton(
                              onPressed:
                                  (selectedStart != null)
                                  ? () {
                                      final bool hasExplicitEnd = selectedEnd != null;
                                      final startUtc = DateTime.utc(
                                        selectedStart!.year,
                                        selectedStart!.month,
                                        selectedStart!.day,
                                      );
                                      final endUtc = hasExplicitEnd
                                          ? DateTime.utc(
                                              selectedEnd!.year,
                                              selectedEnd!.month,
                                              selectedEnd!.day,
                                            )
                                          : null;
                                      final int periodLen = endUtc != null
                                          ? endUtc.difference(startUtc).inDays + 1
                                          : (state.pLen > 0 ? state.pLen : 5);
                                      final result = state.addOrUpdateCycle(
                                        Cycle(
                                          id: const Uuid().v4(),
                                          startDate: CycleValidator.formatUtcDateOnly(startUtc),
                                          endDate: endUtc != null
                                              ? CycleValidator.formatUtcDateOnly(endUtc)
                                              : null,
                                          periodLength: periodLen,
                                          createdAt: DateTime.now().toIso8601String(),
                                        ),
                                        allowOverlap: isOverlapWarning,
                                      );
                                      if (!result.saved) {
                                        setDialogState(() {
                                          if (result.validation.isValid &&
                                              result.validation.hasOverlap) {
                                            isOverlapWarning = true;
                                            validationMessage =
                                                '${result.validation.firstMessage} Tap "Save Anyway" to keep both records.';
                                          } else {
                                            isOverlapWarning = false;
                                            validationMessage =
                                                result.validation.firstMessage ??
                                                'Unable to save this period.';
                                          }
                                        });
                                        return;
                                      }
                                      Navigator.pop(ctx);
                                      onUpdate();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result.resolvedDuplicateByStartDate
                                                ? 'Period updated! 🩸'
                                                : 'Period logged! 🩸',
                                            style: GoogleFonts.roboto(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          backgroundColor: CycleColors.primary,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CycleColors.primary,
                                disabledBackgroundColor: CycleColors.primary.withValues(alpha: 0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                isOverlapWarning ? 'Save Anyway' : 'Save',
                                style: GoogleFonts.roboto(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
