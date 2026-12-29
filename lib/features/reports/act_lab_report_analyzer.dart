import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/lab_report.dart';
import '../../services/lab_ocr_service.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/premium_gate.dart';

class LabReportAnalyzerScreen extends StatefulWidget {
  final LabReport? initialReport;

  const LabReportAnalyzerScreen({
    super.key,
    this.initialReport,
  });

  @override
  State<LabReportAnalyzerScreen> createState() =>
      _LabReportAnalyzerScreenState();
}

class _LabReportAnalyzerScreenState extends State<LabReportAnalyzerScreen> {
  static const _tabs = ['Upload', 'Report', 'Insights', 'History'];

  int _selectedTab = 0;
  bool _isProcessing = false;
  String _processingMessage = 'Reading your report...';

  LabReport? _currentReport;
  String _selectedSeverityFilter = 'All';

  @override
  void initState() {
    super.initState();
    if (widget.initialReport != null) {
      _currentReport = widget.initialReport;
      _selectedTab = 1;
    } else if (context.read<BloomState>().labReports.isNotEmpty) {
      _currentReport = context.read<BloomState>().labReports.first;
    }
  }

  static const int _maxUploadBytes = 10 * 1024 * 1024; // 10 MB

  Future<bool> _confirmAiLabTransfer() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Analyze Lab Report',
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.w800,
            color: BloomColors.textDark,
          ),
        ),
        content: Text(
          'Your report will be scanned on-device first. If AI assistance is needed to read unclear biomarkers, extracted text or the file will be sent securely to Bloom’s server-side analyzer. Results are for educational awareness only, not a medical diagnosis.',
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            height: 1.45,
            color: BloomColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('I Understand & Continue'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _pickAndProcessFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final ext = file.name.split('.').last.toLowerCase();
        if (!const {'pdf', 'png', 'jpg', 'jpeg'}.contains(ext)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select a PDF, PNG, or JPG lab report.'),
                backgroundColor: Color(0xFFD32F2F),
              ),
            );
          }
          return;
        }

        final fileSize = file.bytes?.length ?? file.size;
        if (fileSize > _maxUploadBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File exceeds the 10 MB limit. Please upload a smaller report.'),
                backgroundColor: Color(0xFFD32F2F),
              ),
            );
          }
          return;
        }

        if (!mounted) return;
        final consented = await _confirmAiLabTransfer();
        if (!consented || !mounted) return;

        setState(() {
          _isProcessing = true;
          _processingMessage = 'Reading ${file.name}...';
        });

        var report = await LabOcrService.processMedicalReport(
          fileName: file.name,
          fileBytes: file.bytes,
          filePath: file.path,
        );

        // Upload file to Supabase storage if signed in and path is available
        if (mounted &&
            context.read<BloomState>().currentUser != null &&
            file.path != null) {
          try {
            final ext = file.name.split('.').last;
            final userId = context.read<BloomState>().currentUser!.id;
            final storagePath =
                '$userId/${DateTime.now().millisecondsSinceEpoch}.$ext';
            await Supabase.instance.client.storage
                .from('lab-report-pdf')
                .upload(storagePath, File(file.path!));

            report = LabReport(
              id: report.id,
              fileName: report.fileName,
              reportDate: report.reportDate,
              title: report.title,
              overallScore: report.overallScore,
              overallStatus: report.overallStatus,
              biomarkers: report.biomarkers,
              keyFindings: report.keyFindings,
              dietRecommendations: report.dietRecommendations,
              supplementRecommendations: report.supplementRecommendations,
              lifestyleRecommendations: report.lifestyleRecommendations,
              questionsForDoctor: report.questionsForDoctor,
              rawExtractedText: report.rawExtractedText,
              fileUrl: storagePath,
              storagePath: storagePath,
              createdAt: report.createdAt,
            );
          } catch (e) {
            debugPrint('Failed to upload lab report to storage: $e');
          }
        }

        if (!mounted) return;
        context.read<BloomState>().addLabReport(report);

        setState(() {
          _isProcessing = false;
          _currentReport = report;
          _selectedSeverityFilter = 'All';
          _selectedTab = 1;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analyzed ${file.name}'),
            backgroundColor: BloomColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);

      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }

      final isInvalidDoc =
          errorMsg.toLowerCase().contains('invalid document') ||
          errorMsg.toLowerCase().contains('not appear to be a');

      if (isInvalidDoc) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEFF4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: BloomColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Not a lab report',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please choose a blood test, thyroid, hormone, or vitamin lab report (PDF or image).',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    height: 1.45,
                    color: BloomColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Try another file'),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: const Color(0xFFD94F4F),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    if (!state.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'AI Lab Report Analyzer',
        description:
            'Upload bloodwork, hormone panels, or lab PDFs for instant structured insights and trend tracking.',
        icon: Icons.biotech_rounded,
        highlights: [
          'Automatic biomarker extraction & reference ranges',
          'Secure encrypted cloud report storage',
          'Cycle-aware hormone & thyroid context',
        ],
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: BloomColors.textDark,
                size: 16,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [BloomColors.primary, Color(0xFFFF7A90)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            'Lab Reports',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF9EFF3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final selected = i == _selectedTab;
                  return Expanded(
                    child: GestureDetector(
                      key: ValueKey('lab_tab_${_tabs[i].toLowerCase()}'),
                      onTap: () => setState(() => _selectedTab = i),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? const LinearGradient(
                                  colors: [
                                    BloomColors.primary,
                                    Color(0xFFFF6E9C),
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[i],
                          style: GoogleFonts.roboto(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : BloomColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _isProcessing
            ? _buildProcessingView()
            : IndexedStack(
                index: _selectedTab,
                children: [
                  _buildUploadTab(state.labReports),
                  _buildReportTab(),
                  _buildInsightsTab(),
                  _buildHistoryTab(state.labReports),
                ],
              ),
      ),
    );
  }

  // ── Processing View ───────────────────────────────────────────────────────

  Widget _buildProcessingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF2E4E9)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  color: BloomColors.primary,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _processingMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Extracting markers and reference ranges',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: BloomColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 1: Upload (Upload FIRST, zero fluff) ──────────────────────────────

  Widget _buildUploadTab(List<LabReport> reports) {
    const supportedPanels = ['CBC', 'Thyroid', 'Hormones', 'Vitamins'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        // 1. Primary Upload Card (FIRST item on the page)
        GestureDetector(
          key: const ValueKey('lab_upload_dropzone'),
          onTap: _pickAndProcessFile,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: BloomColors.primary.withValues(alpha: 0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEFF4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.upload_file_rounded,
                    color: BloomColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Upload Lab Report',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'PDF, PNG, or JPG',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    color: BloomColors.textMuted,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [BloomColors.primary, Color(0xFFFF6E9C)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _pickAndProcessFile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: Text(
                        'Choose File',
                        style: GoogleFonts.roboto(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 2. Compact supported panel pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: supportedPanels
              .map(
                (panel) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFF0E4E8)),
                  ),
                  child: Text(
                    panel,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ),
              )
              .toList(),
        ),

        // 3. Recent Reports quick list
        if (reports.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Reports',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedTab = 3),
                child: Text(
                  'See all (${reports.length})',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...reports.take(3).map(
                (r) => _buildCompactReportRow(r),
              ),
        ],

        const SizedBox(height: 18),

        // 4. Minimal single-line privacy note
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: BloomColors.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Personal info is stripped automatically',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: BloomColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactReportRow(LabReport r) {
    final scoreColor = _scoreColor(r.overallScore);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentReport = r;
            _selectedSeverityFilter = 'All';
            _selectedTab = 1;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF0E6EA)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${r.overallScore}',
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: scoreColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${r.biomarkers.length} markers · ${r.reportDate.toString().split(' ').first}',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9C9196),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 2: Diagnostic Report ──────────────────────────────────────────────

  Widget _buildReportTab() {
    if (_currentReport == null) {
      return _buildEmptyReportPrompt();
    }

    final report = _currentReport!;
    final criticalCount = report.biomarkers
        .where((b) => b.status == BiomarkerStatus.critical)
        .length;
    final highCount = report.biomarkers
        .where((b) => b.status == BiomarkerStatus.high)
        .length;
    final lowCount = report.biomarkers
        .where((b) => b.status == BiomarkerStatus.low)
        .length;
    final normalCount = report.biomarkers
        .where((b) => b.status == BiomarkerStatus.normal)
        .length;

    final filtered = report.biomarkers.where((b) {
      switch (_selectedSeverityFilter) {
        case 'Critical':
          return b.status == BiomarkerStatus.critical;
        case 'High':
          return b.status == BiomarkerStatus.high;
        case 'Low':
          return b.status == BiomarkerStatus.low;
        case 'Normal':
          return b.status == BiomarkerStatus.normal;
        default:
          return true;
      }
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        _buildScoreSummaryCard(
          report,
          normalCount: normalCount,
          attentionCount: criticalCount + highCount + lowCount,
        ),
        const SizedBox(height: 18),

        // Filter row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterPill('All', report.biomarkers.length, BloomColors.textDark),
              if (criticalCount > 0)
                _buildFilterPill('Critical', criticalCount, const Color(0xFFD94F4F)),
              if (highCount > 0)
                _buildFilterPill('High', highCount, const Color(0xFFE07A5F)),
              if (lowCount > 0)
                _buildFilterPill('Low', lowCount, const Color(0xFFE59A28)),
              _buildFilterPill('Normal', normalCount, const Color(0xFF429659)),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0E6EA)),
            ),
            child: Text(
              'No markers in this category.',
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                color: BloomColors.textMuted,
              ),
            ),
          )
        else
          ...filtered.map(_buildBiomarkerCard),
      ],
    );
  }

  Widget _buildScoreSummaryCard(
    LabReport report, {
    required int normalCount,
    required int attentionCount,
  }) {
    final score = report.overallScore.clamp(0, 100);
    final accent = _scoreColor(score);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E4E9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: CustomPaint(
                  painter: _ScoreRingPainter(
                    progress: score / 100.0,
                    color: accent,
                  ),
                  child: Center(
                    child: Text(
                      '$score',
                      style: GoogleFonts.roboto(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        report.overallStatus,
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      report.reportDate.toString().split(' ').first,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryMiniStat(
                  label: 'Normal',
                  value: '$normalCount',
                  color: const Color(0xFF429659),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMiniStat(
                  label: 'Attention',
                  value: '$attentionCount',
                  color: const Color(0xFFE07A5F),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMiniStat(
                  label: 'Total',
                  value: '${report.biomarkers.length}',
                  color: BloomColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, int count, Color color) {
    final selected = _selectedSeverityFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedSeverityFilter = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? color : const Color(0xFFF0E4E8),
            ),
          ),
          child: Text(
            '$label ($count)',
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : BloomColors.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBiomarkerCard(LabBiomarker b) {
    final Color statusColor;
    final String statusLabel;

    switch (b.status) {
      case BiomarkerStatus.critical:
        statusColor = const Color(0xFFD94F4F);
        statusLabel = 'Critical';
        break;
      case BiomarkerStatus.high:
        statusColor = const Color(0xFFE07A5F);
        statusLabel = 'High';
        break;
      case BiomarkerStatus.low:
        statusColor = const Color(0xFFE59A28);
        statusLabel = 'Low';
        break;
      case BiomarkerStatus.borderline:
        statusColor = const Color(0xFF8C5CF2);
        statusLabel = 'Borderline';
        break;
      case BiomarkerStatus.normal:
        statusColor = const Color(0xFF429659);
        statusLabel = 'Normal';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  b.name,
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${b.valueDisplay} ${b.unit}',
                style: GoogleFonts.roboto(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ref: ${b.referenceRange}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          if (b.clinicalInsight.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              b.clinicalInsight,
              style: GoogleFonts.roboto(
                fontSize: 12.5,
                height: 1.45,
                color: BloomColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Tab 3: Insights ───────────────────────────────────────────────────────

  Widget _buildInsightsTab() {
    if (_currentReport == null) {
      return _buildEmptyReportPrompt();
    }

    final report = _currentReport!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        if (report.keyFindings.isNotEmpty)
          _buildInsightCard(
            title: 'Key Findings',
            icon: Icons.insights_rounded,
            accent: BloomColors.primary,
            items: report.keyFindings,
          ),
        if (report.dietRecommendations.isNotEmpty)
          _buildInsightCard(
            title: 'Nutrition',
            icon: Icons.restaurant_rounded,
            accent: const Color(0xFF429659),
            items: report.dietRecommendations,
          ),
        if (report.supplementRecommendations.isNotEmpty)
          _buildInsightCard(
            title: 'Supplements',
            icon: Icons.medication_rounded,
            accent: const Color(0xFFE59A28),
            items: report.supplementRecommendations,
          ),
        if (report.questionsForDoctor.isNotEmpty)
          _buildInsightCard(
            title: 'Questions for Your Doctor',
            icon: Icons.medical_services_rounded,
            accent: const Color(0xFF8C5CF2),
            items: report.questionsForDoctor,
          ),
      ],
    );
  }

  Widget _buildInsightCard({
    required String title,
    required IconData icon,
    required Color accent,
    required List<String> items,
  }) {
    final bulletRe = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+');
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.asMap().entries.map((entry) {
            final cleaned = entry.value.replaceFirst(bulletRe, '').trim();
            final isLast = entry.key == items.length - 1;
            return Container(
              width: double.infinity,
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10, top: entry.key == 0 ? 0 : 10),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color(0xFFF5ECEF)),
                      ),
              ),
              child: Text(
                cleaned,
                style: GoogleFonts.roboto(
                  fontSize: 13.5,
                  height: 1.45,
                  color: BloomColors.textDark,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Tab 4: History ────────────────────────────────────────────────────────

  Widget _buildHistoryTab(List<LabReport> history) {
    if (history.isEmpty) {
      return _buildEmptyReportPrompt(
        title: 'No saved reports',
        buttonLabel: 'Upload Report',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final r = history[index];
        final isSelected = _currentReport?.id == r.id;
        final scoreColor = _scoreColor(r.overallScore);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? BloomColors.primary : const Color(0xFFF0E6EA),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scoreColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${r.overallScore}',
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: scoreColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${r.biomarkers.length} markers · ${r.reportDate.toString().split(' ').first}',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: BloomColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFD94F4F),
                      size: 20,
                    ),
                    onPressed: () {
                      context.read<BloomState>().deleteLabReport(r.id);
                      setState(() {
                        if (_currentReport?.id == r.id) {
                          final remaining = context.read<BloomState>().labReports;
                          _currentReport =
                              remaining.isNotEmpty ? remaining.first : null;
                        }
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BloomColors.primary,
                        side: BorderSide(
                          color: BloomColors.primary.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _currentReport = r;
                          _selectedSeverityFilter = 'All';
                          _selectedTab = 1;
                        });
                      },
                      child: const Text('View Report'),
                    ),
                  ),
                  if (r.resolvedStoragePath != null || r.fileUrl != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: BloomColors.textDark,
                          side: const BorderSide(color: Color(0xFFE5D8DC)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          try {
                            String? targetUrl;
                            final objectPath = r.resolvedStoragePath;
                            if (objectPath != null && objectPath.isNotEmpty) {
                              targetUrl = await Supabase.instance.client.storage
                                  .from('lab-report-pdf')
                                  .createSignedUrl(objectPath, 600);
                            } else {
                              targetUrl = r.fileUrl;
                            }
                            if (targetUrl == null || targetUrl.isEmpty) {
                              throw Exception('No file reference available');
                            }
                            final url = Uri.parse(targetUrl);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not open file'),
                                ),
                              );
                            }
                          } catch (e) {
                            debugPrint('Failed to open lab report PDF: $e');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not open file'),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Open PDF'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyReportPrompt({
    String title = 'No report selected',
    String buttonLabel = 'Upload Lab Report',
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEFF4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_outlined,
                color: BloomColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => setState(() => _selectedTab = 0),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }

  Color _scoreColor(int score) {
    if (score >= 80) return const Color(0xFF429659);
    if (score >= 65) return const Color(0xFFE59A28);
    return const Color(0xFFD94F4F);
  }
}

class _SummaryMiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryMiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: BloomColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _ScoreRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 8) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF3E6EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.03, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
