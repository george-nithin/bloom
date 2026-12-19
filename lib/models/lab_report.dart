enum BiomarkerStatus {
  normal,
  high,
  low,
  critical,
  borderline,
}

class LabBiomarker {
  final String id;
  final String name;
  final double value;
  final String valueDisplay;
  final String unit;
  final String referenceRange;
  final BiomarkerStatus status;
  final String category; // Hormones, Blood & Iron, Thyroid, Metabolic, Vitamins
  final String clinicalInsight;

  const LabBiomarker({
    required this.id,
    required this.name,
    required this.value,
    required this.valueDisplay,
    required this.unit,
    required this.referenceRange,
    required this.status,
    required this.category,
    required this.clinicalInsight,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'valueDisplay': valueDisplay,
      'unit': unit,
      'referenceRange': referenceRange,
      'status': status.name,
      'category': category,
      'clinicalInsight': clinicalInsight,
    };
  }

  factory LabBiomarker.fromJson(Map<String, dynamic> json) {
    return LabBiomarker(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      value: (json['value'] as num? ?? 0).toDouble(),
      valueDisplay: (json['valueDisplay'] ?? json['value_display']) as String? ?? '',
      unit: json['unit'] as String? ?? '',
      referenceRange: (json['referenceRange'] ?? json['reference_range']) as String? ?? '',
      status: BiomarkerStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BiomarkerStatus.normal,
      ),
      category: json['category'] as String? ?? 'General',
      clinicalInsight: (json['clinicalInsight'] ?? json['clinical_insight']) as String? ?? '',
    );
  }
}

class LabReport {
  final String id;
  final String fileName;
  final DateTime reportDate;
  final String title;
  final int overallScore; // 0-100
  final String overallStatus;
  final List<LabBiomarker> biomarkers;
  final List<String> keyFindings;
  final List<String> dietRecommendations;
  final List<String> supplementRecommendations;
  final List<String> lifestyleRecommendations;
  final List<String> questionsForDoctor;
  final String rawExtractedText;
  final String? fileUrl;
  final String? storagePath;
  final DateTime createdAt;

  const LabReport({
    required this.id,
    required this.fileName,
    required this.reportDate,
    required this.title,
    required this.overallScore,
    required this.overallStatus,
    required this.biomarkers,
    required this.keyFindings,
    required this.dietRecommendations,
    required this.supplementRecommendations,
    required this.lifestyleRecommendations,
    required this.questionsForDoctor,
    required this.rawExtractedText,
    this.fileUrl,
    this.storagePath,
    required this.createdAt,
  });

  /// Resolves the canonical `lab-report-pdf` object path (e.g. `<userId>/<ts>.pdf`)
  /// from either [storagePath] or a legacy signed/public Supabase Storage URL in [fileUrl].
  String? get resolvedStoragePath =>
      extractStoragePath(storagePath) ?? extractStoragePath(fileUrl);

  static String? extractStoragePath(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    const marker = '/lab-report-pdf/';
    final idx = uri.path.indexOf(marker);
    if (idx == -1) return null;
    final extracted = Uri.decodeComponent(uri.path.substring(idx + marker.length));
    return extracted.isEmpty ? null : extracted;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'reportDate': reportDate.toIso8601String(),
      'title': title,
      'overallScore': overallScore,
      'overallStatus': overallStatus,
      'biomarkers': biomarkers.map((b) => b.toJson()).toList(),
      'keyFindings': keyFindings,
      'dietRecommendations': dietRecommendations,
      'supplementRecommendations': supplementRecommendations,
      'lifestyleRecommendations': lifestyleRecommendations,
      'questionsForDoctor': questionsForDoctor,
      'rawExtractedText': rawExtractedText,
      'file_url': storagePath ?? fileUrl,
      'storage_path': resolvedStoragePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LabReport.fromJson(Map<String, dynamic> json) {
    final rawFileUrl = json['file_url'] as String?;
    final rawStoragePath = json['storage_path'] as String?;
    return LabReport(
      id: json['id'] as String? ?? '',
      fileName: (json['fileName'] ?? json['file_name']) as String? ?? 'Medical Report.pdf',
      reportDate: (json['reportDate'] ?? json['report_date']) != null
          ? DateTime.parse(json['reportDate'] ?? json['report_date'])
          : DateTime.now(),
      title: json['title'] as String? ?? 'Lab Analysis Report',
      overallScore: (json['overallScore'] ?? json['overall_score']) as int? ?? 85,
      overallStatus: (json['overallStatus'] ?? json['overall_status']) as String? ?? 'Optimal',
      biomarkers: (json['biomarkers'] as List? ?? [])
          .map((b) => LabBiomarker.fromJson(b as Map<String, dynamic>))
          .toList(),
      keyFindings: List<String>.from(json['keyFindings'] ?? json['key_findings'] ?? []),
      dietRecommendations: List<String>.from(json['dietRecommendations'] ?? json['diet_recommendations'] ?? []),
      supplementRecommendations:
          List<String>.from(json['supplementRecommendations'] ?? json['supplement_recommendations'] ?? []),
      lifestyleRecommendations:
          List<String>.from(json['lifestyleRecommendations'] ?? json['lifestyle_recommendations'] ?? []),
      questionsForDoctor: List<String>.from(json['questionsForDoctor'] ?? json['questions_for_doctor'] ?? []),
      rawExtractedText: (json['rawExtractedText'] ?? json['raw_extracted_text']) as String? ?? '',
      fileUrl: rawFileUrl,
      storagePath: rawStoragePath ?? extractStoragePath(rawFileUrl),
      createdAt: (json['createdAt'] ?? json['created_at']) != null
          ? DateTime.parse(json['createdAt'] ?? json['created_at'])
          : DateTime.now(),
    );
  }
}
