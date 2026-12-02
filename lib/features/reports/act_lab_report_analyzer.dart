import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:async';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/lab_report.dart';
import '../../services/lab_ocr_service.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

class LabReportAnalyzerScreen extends StatefulWidget {
  final LabReport? initialReport;

  const LabReportAnalyzerScreen({
    Key? key,
    this.initialReport}) : super(key: key);

  @override
  State<LabReportAnalyzerScreen> createState() =>
      _LabReportAnalyzerScreenState();
}

class _LabReportAnalyzerScreenState extends State<LabReportAnalyzerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;
  String _processingMessage = "Scanning medical PDF document...";
  /// Injected at build time via `--dart-define=GEMINI_API_KEY=...` (or proxy via
  /// Supabase Edge Function in production). Never hardcode secret keys in source.
  String _geminiApiKey = const String.fromEnvironment('GEMINI_API_KEY');

  LabReport? _currentReport;
  String _selectedSeverityFilter = "All";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.initialReport != null) {
      _currentReport = widget.initialReport;
      _tabController.animateTo(1);
    } else if (context.read<BloomState>().labReports.isNotEmpty) {
      _currentReport = context.read<BloomState>().labReports.first;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickAndProcessFile() async {
    try {
      FilePickerResult? result;
      try {
        result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'PDF', 'PNG', 'JPG', 'JPEG'],
          withData: true,
        );
      } catch (e) {
        debugPrint("Custom file picking failed, retrying with FileType.any: $e");
        result = await FilePicker.pickFiles(
          type: FileType.any,
          withData: true,
        );
      }

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _isProcessing = true;
          _processingMessage = "Extracting OCR text & analyzing with Gemini AI...";
        });

        var report = await LabOcrService.processMedicalReport(
          fileName: file.name,
          fileBytes: file.bytes,
          filePath: file.path,
          geminiApiKey: _geminiApiKey,
        );

        // Upload file to Supabase if it exists locally
        if (context.read<BloomState>().currentUser != null && file.path != null) {
          try {
            final String ext = file.name.split('.').last;
            final String storagePath = '${context.read<BloomState>().currentUser!.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';
            await Supabase.instance.client.storage
                .from('lab-report-pdf')
                .upload(storagePath, File(file.path!));
            final signedUrl = await Supabase.instance.client.storage
                .from('lab-report-pdf')
                .createSignedUrl(storagePath, 3600);
            
            // update report with short-lived signed URL for private bucket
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
              fileUrl: signedUrl,
              createdAt: report.createdAt,
            );
          } catch (e) {
            debugPrint("Failed to upload lab report to storage: $e");
          }
        }

        context.read<BloomState>().addLabReport(report);

        setState(() {
          _isProcessing = false;
          _currentReport = report;
        });

        _tabController.animateTo(1); // Jump to Report Tab

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Successfully analyzed ${file.name}!"),
              backgroundColor: BloomColors.primary,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.startsWith("Exception: ")) {
          errorMsg = errorMsg.substring(11);
        }

        final isInvalidDoc = errorMsg.toLowerCase().contains("invalid document") ||
            errorMsg.toLowerCase().contains("not appear to be a");

        if (isInvalidDoc) {
          // Show a clear, informative dialog for rejected non-medical files
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              contentPadding: EdgeInsets.zero,
              content: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.block_rounded, color: Color(0xFFFC5C82), size: 36),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Not a Medical Report",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "The file you uploaded does not appear to be a medical or diagnostic lab report.\n\nPlease upload a valid lab report such as:\n• Blood test / CBC report\n• Thyroid panel (TSH, T3, T4)\n• Hormonal / PCOS panel\n• Vitamin & mineral profile\n• Lipid / metabolic report",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF554841)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFC5C82),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Got it, Upload Correct File"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: Colors.redAccent,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: BloomColors.primary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Lab Report OCR & AI Analyzer",
          style: GoogleFonts.roboto(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: BloomColors.primary,
          ),
        ),
        actions: [
          if (context.read<BloomState>().labReports.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.history, color: BloomColors.primary),
              tooltip: "Report History",
              onPressed: () => _tabController.animateTo(3),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: BloomColors.primary,
          unselectedLabelColor: const Color(0xFFA89B94),
          indicatorColor: BloomColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.document_scanner, size: 18), text: "Upload"),
            Tab(icon: Icon(Icons.assessment, size: 18), text: "Report"),
            Tab(icon: Icon(Icons.insights, size: 18), text: "Insights"),
            Tab(icon: Icon(Icons.history, size: 18), text: "History"),
          ],
        ),
      ),
      body: SafeArea(
        child: _isProcessing
            ? _buildProcessingView()
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildUploadTab(),
                  _buildDiagnosticReportTab(),
                  _buildImprovementPlanTab(),
                  _buildHistoryTab(),
                ],
              ),
      ),
    );
  }

  // --- PROCESSING VIEW ---
  Widget _buildProcessingView() {
    return _AnimatedLoadingView(message: _processingMessage);
  }

  // --- TAB 1: UPLOAD & SCAN ---
  Widget _buildUploadTab() {
    final historyCount = context.read<BloomState>().labReports.length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFC5C82), Color(0xFFFF8DA9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFC5C82).withValues(alpha: 0.25),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.biotech, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "AI Medical Report & OCR Scanner",
                        style: GoogleFonts.roboto(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  "Upload your blood test, thyroid, hormonal, or PCOS lab PDFs. Our hybrid engine extracts diagnostic markers, categorizes critical/extreme issues, and builds actionable health insights.",
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Upload File Box
          GestureDetector(
            onTap: _pickAndProcessFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0F5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.cloud_upload_rounded,
                        color: BloomColors.primary, size: 36),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Tap to Upload Medical PDF or Image",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Supports .PDF, .PNG, .JPG (Blood tests, Thyroid, CBC, Hormones)",
                    style: TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // History Callout Banner
          if (historyCount > 0) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: BloomColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.history, color: BloomColors.primary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Past Saved Reports ($historyCount)",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          "Latest: ${context.read<BloomState>().labReports.first.title}",
                          style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _tabController.animateTo(3),
                    child: const Text("View All", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Security & Privacy Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F7F5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: const [
                Icon(Icons.shield_outlined, color: Color(0xFF6B5E57), size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Strict HIPAA & Privacy Standard: Patient names, DOBs, doctor details, and hospital codes are automatically stripped during analysis.",
                    style: TextStyle(fontSize: 11, height: 1.3, color: Color(0xFF6B5E57)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: DIAGNOSTIC REPORT ---
  Widget _buildDiagnosticReportTab() {
    if (_currentReport == null) {
      return _buildNoReportSelectedView();
    }

    final report = _currentReport!;

    // Counts for severity categories
    final extremeCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.critical).length;
    final highCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.high).length;
    final lowCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.low).length;
    final normalCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.normal).length;

    // Filter list by selected severity
    final filteredBiomarkers = report.biomarkers.where((b) {
      if (_selectedSeverityFilter == "Extreme") return b.status == BiomarkerStatus.critical;
      if (_selectedSeverityFilter == "High") return b.status == BiomarkerStatus.high;
      if (_selectedSeverityFilter == "Low") return b.status == BiomarkerStatus.low;
      if (_selectedSeverityFilter == "Normal") return b.status == BiomarkerStatus.normal;
      return true;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GLOWING HERO SCORE CARD (Dynamic Color Glow based on Score)
          _buildGlowingHeroScoreCard(report),
          const SizedBox(height: 24),

          // SEVERITY CATEGORY FILTERS
          const Text(
            "Categorized Issues & Severity",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSeverityChip("All", report.biomarkers.length, Colors.grey.shade800),
                if (extremeCount > 0)
                  _buildSeverityChip("Extreme", extremeCount, const Color(0xFFB71C1C), icon: Icons.warning_amber_rounded),
                if (highCount > 0)
                  _buildSeverityChip("High", highCount, Colors.redAccent, icon: Icons.arrow_upward_rounded),
                if (lowCount > 0)
                  _buildSeverityChip("Low", lowCount, Colors.orange.shade800, icon: Icons.arrow_downward_rounded),
                _buildSeverityChip("Normal", normalCount, Colors.teal, icon: Icons.check_circle_outline),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Biomarkers List
          if (filteredBiomarkers.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "No biomarkers found for '$_selectedSeverityFilter' severity filter.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFA89B94), fontSize: 13),
              ),
            )
          else
            ...filteredBiomarkers.map((b) => _buildBiomarkerCard(b)).toList(),
        ],
      ),
    );
  }

  Widget _buildSeverityChip(String label, int count, Color color, {IconData? icon}) {
    final isSelected = _selectedSeverityFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        avatar: icon != null
            ? Icon(icon, size: 14, color: isSelected ? Colors.white : color)
            : null,
        label: Text("$label ($count)"),
        selected: isSelected,
        selectedColor: color,
        backgroundColor: color.withValues(alpha: 0.1),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        onSelected: (_) => setState(() => _selectedSeverityFilter = label),
      ),
    );
  }

  Widget _buildBiomarkerCard(LabBiomarker b) {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (b.status) {
      case BiomarkerStatus.critical:
        statusColor = const Color(0xFFB71C1C);
        statusLabel = "CRITICAL / EXTREME";
        statusIcon = Icons.warning_amber_rounded;
        break;
      case BiomarkerStatus.normal:
        statusColor = Colors.teal;
        statusLabel = "Normal";
        statusIcon = Icons.check_circle_rounded;
        break;
      case BiomarkerStatus.high:
        statusColor = Colors.redAccent;
        statusLabel = "High";
        statusIcon = Icons.arrow_circle_up_rounded;
        break;
      case BiomarkerStatus.low:
        statusColor = Colors.orange.shade800;
        statusLabel = "Low";
        statusIcon = Icons.arrow_circle_down_rounded;
        break;
      case BiomarkerStatus.borderline:
        statusColor = Colors.purple;
        statusLabel = "Borderline";
        statusIcon = Icons.info_outline;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: b.status == BiomarkerStatus.critical
              ? const Color(0xFFB71C1C).withValues(alpha: 0.5)
              : Colors.black.withValues(alpha: 0.05),
          width: b.status == BiomarkerStatus.critical ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  b.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D1B14),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, size: 13, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                "${b.valueDisplay} ${b.unit}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Ref: ${b.referenceRange}",
                style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
              ),
            ],
          ),
          if (b.clinicalInsight.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F7F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                b.clinicalInsight,
                style: const TextStyle(fontSize: 12, height: 1.3, color: Color(0xFF554841)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- TAB 3: REPORT INSIGHTS & IMPROVEMENT ---
  Widget _buildImprovementPlanTab() {
    if (_currentReport == null) {
      return _buildNoReportSelectedView();
    }

    final report = _currentReport!;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Title
          Text(
            "Report Insights & Action Plan",
            style: GoogleFonts.roboto(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: BloomColors.primary,
            ),
          ),
          Text(
            "Personalized recommendations based on ${report.title}",
            style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
          ),
          const SizedBox(height: 20),

          // Key Findings
          _buildPlanSection(
            "🔍 Key Clinical Findings",
            report.keyFindings,
            const Color(0xFFFFF0F3),
            BloomColors.primary,
          ),
          const SizedBox(height: 16),

          // Diet Recommendations
          _buildPlanSection(
            "🥗 Personalized Nutrition Protocol",
            report.dietRecommendations,
            const Color(0xFFE8F5E9),
            Colors.teal.shade800,
          ),
          const SizedBox(height: 16),

          // Supplement Recommendations
          _buildPlanSection(
            "💊 Supplement Guidance",
            report.supplementRecommendations,
            const Color(0xFFFFF8E1),
            Colors.orange.shade900,
          ),
          const SizedBox(height: 16),

          // Doctor Consultation Checklist
          _buildPlanSection(
            "🩺 Questions to Discuss with Your Doctor",
            report.questionsForDoctor,
            const Color(0xFFF3E5F5),
            Colors.purple.shade900,
          ),
        ],
      ),
    );
  }

  Widget _buildPlanSection(
      String title, List<String> items, Color bgColor, Color textColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          ...items
              .map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("• ",
                            style: TextStyle(
                                color: textColor, fontWeight: FontWeight.bold)),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                                fontSize: 13, height: 1.4, color: Color(0xFF332A24)),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  // --- TAB 4: REPORT HISTORY ---
  Widget _buildHistoryTab() {
    final history = context.read<BloomState>().labReports;

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.history, size: 48, color: Color(0xFFA89B94)),
              const SizedBox(height: 12),
              const Text(
                "No Saved Reports Yet",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                "Upload your first medical lab PDF to start tracking report history.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                label: const Text("Upload Lab Report"),
                onPressed: () => _tabController.animateTo(0),
              ),
            ],
          ),
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final r = history[index];
          final isSelected = _currentReport?.id == r.id;

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 45.0,
              child: FadeInAnimation(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFF0F3) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? BloomColors.primary
                          : Colors.black.withValues(alpha: 0.05),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: r.overallScore >= 80
                                  ? Colors.teal
                                  : r.overallScore >= 65
                                      ? Colors.orange
                                      : Colors.redAccent,
                              child: Text(
                                "${r.overallScore}",
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${r.fileName} • ${r.biomarkers.length} markers • ${r.reportDate.toString().split(' ')[0]}",
                                    style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                context.read<BloomState>().deleteLabReport(r.id);
                                setState(() {
                                  if (_currentReport?.id == r.id) {
                                    _currentReport = context.read<BloomState>().labReports.isNotEmpty
                                        ? context.read<BloomState>().labReports.first
                                        : null;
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
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: isSelected ? BloomColors.primary : const Color(0xFFD4CBC6)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: Icon(Icons.analytics_rounded, size: 16, color: isSelected ? BloomColors.primary : const Color(0xFF2D1B14)),
                                label: Text(
                                  "View Analysis",
                                  style: TextStyle(color: isSelected ? BloomColors.primary : const Color(0xFF2D1B14), fontSize: 13),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _currentReport = r;
                                  });
                                  _tabController.animateTo(1);
                                },
                              ),
                            ),
                            if (r.fileUrl != null) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFFD4CBC6)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 16, color: Color(0xFF2D1B14)),
                                  label: const Text(
                                    "Open PDF",
                                    style: TextStyle(color: Color(0xFF2D1B14), fontSize: 13),
                                  ),
                                  onPressed: () async {
                                    final Uri url = Uri.parse(r.fileUrl!);
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url);
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Could not open PDF")),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoReportSelectedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.assignment_late_outlined,
                size: 48, color: Color(0xFFA89B94)),
            const SizedBox(height: 12),
            const Text(
              "No Active Lab Report Uploaded",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: const Text("Upload Medical Report PDF"),
              onPressed: () => _tabController.animateTo(0),
            ),
          ],
        ),
      ),
    );
  }

  // --- DYNAMIC GLOWING HERO SCORE CARD (Matching Reference Image) ---
  Widget _buildGlowingHeroScoreCard(LabReport report) {
    final score = report.overallScore;

    Color themeColor;
    Color darkGlowColor;
    IconData topIcon;

    if (score >= 80) {
      // Optimal / Excellent Emerald Green Glow
      themeColor = const Color(0xFF00E676);
      darkGlowColor = const Color(0xFF004D40);
      topIcon = Icons.health_and_safety_rounded;
    } else if (score >= 65) {
      // Moderate / Warm Flame Orange Glow (Matching Screenshot)
      themeColor = const Color(0xFFFF5722);
      darkGlowColor = const Color(0xFFBF360C);
      topIcon = Icons.local_fire_department_rounded;
    } else {
      // High Risk / Crimson Flame Red Glow
      themeColor = const Color(0xFFFF1744);
      darkGlowColor = const Color(0xFF880E4F);
      topIcon = Icons.warning_amber_rounded;
    }

    final normalCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.normal).length;
    final highCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.high).length;
    final lowCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.low).length;
    final extremeCount = report.biomarkers.where((b) => b.status == BiomarkerStatus.critical).length;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0B0D12),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: themeColor.withValues(alpha: 0.35),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dynamic Radial Center Beam Glow Effect
          Container(
            height: 320,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  themeColor.withValues(alpha: 0.5),
                  darkGlowColor.withValues(alpha: 0.7),
                  const Color(0xFF0B0D12),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // Content Layer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Floating Glowing Icon Badge
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: themeColor.withValues(alpha: 0.6),
                          blurRadius: 18,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Icon(topIcon, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(height: 14),

                // Giant Score Typography (With ZoomIn Animation)
                ZoomIn(
                  duration: const Duration(milliseconds: 700),
                  child: Text(
                    "$score",
                    style: GoogleFonts.roboto(
                      fontSize: 88,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                      letterSpacing: -3,
                      shadows: [
                        Shadow(
                          color: themeColor.withValues(alpha: 0.8),
                          blurRadius: 22,
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  "OVERALL HEALTH SCORE",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: themeColor,
                  ),
                ),
                const SizedBox(height: 10),

                // Overall Status Pill
                FadeIn(
                  delay: const Duration(milliseconds: 300),
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      report.overallStatus,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Frosted Dark Glass Metrics Box
                FadeInUp(
                  duration: const Duration(milliseconds: 650),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildHeroMetricItem("Total", "${report.biomarkers.length}", Colors.white),
                        _buildMetricDivider(),
                        _buildHeroMetricItem("Normal", "$normalCount", const Color(0xFF00E676)),
                        _buildMetricDivider(),
                        _buildHeroMetricItem("High", "$highCount", const Color(0xFFFF5252)),
                        _buildMetricDivider(),
                        _buildHeroMetricItem("Low", "$lowCount", const Color(0xFFFFAB40)),
                        if (extremeCount > 0) ...[
                          _buildMetricDivider(),
                          _buildHeroMetricItem("Critical", "$extremeCount", const Color(0xFFFF1744)),
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetricItem(String label, String value, Color valColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white60,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricDivider() {
    return Container(
      height: 22,
      width: 1,
      color: Colors.white12,
    );
  }
}

// --- NEW WIDGET FOR ANIMATED LOADING ---
class _AnimatedLoadingView extends StatefulWidget {
  final String message;
  const _AnimatedLoadingView({Key? key, required this.message}) : super(key: key);

  @override
  State<_AnimatedLoadingView> createState() => _AnimatedLoadingViewState();
}

class _AnimatedLoadingViewState extends State<_AnimatedLoadingView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  int _percentage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Fake progress to 99%
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (mounted && _percentage < 99) {
        setState(() {
          _percentage++;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFC5C82).withValues(alpha: 0.6 * _glowAnimation.value),
                  const Color(0xFFFC5C82).withValues(alpha: 0.1 * _glowAnimation.value),
                  Colors.transparent,
                ],
                stops: const [0.3, 0.7, 1.0],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$_percentage%",
                    style: GoogleFonts.roboto(
                      fontSize: 80,
                      fontWeight: FontWeight.w300,
                      color: const Color(0xFF2D1B14),
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14), 
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Please wait while we read the PDF",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

