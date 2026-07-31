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
      valueDisplay: json['valueDisplay'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      referenceRange: json['referenceRange'] as String? ?? '',
      status: BiomarkerStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BiomarkerStatus.normal,
      ),
      category: json['category'] as String? ?? 'General',
      clinicalInsight: json['clinicalInsight'] as String? ?? '',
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
    required this.createdAt,
  });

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
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LabReport.fromJson(Map<String, dynamic> json) {
    return LabReport(
      id: json['id'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'Medical Report.pdf',
      reportDate: json['reportDate'] != null
          ? DateTime.parse(json['reportDate'])
          : DateTime.now(),
      title: json['title'] as String? ?? 'Lab Analysis Report',
      overallScore: json['overallScore'] as int? ?? 85,
      overallStatus: json['overallStatus'] as String? ?? 'Optimal',
      biomarkers: (json['biomarkers'] as List? ?? [])
          .map((b) => LabBiomarker.fromJson(b as Map<String, dynamic>))
          .toList(),
      keyFindings: List<String>.from(json['keyFindings'] ?? []),
      dietRecommendations: List<String>.from(json['dietRecommendations'] ?? []),
      supplementRecommendations:
          List<String>.from(json['supplementRecommendations'] ?? []),
      lifestyleRecommendations:
          List<String>.from(json['lifestyleRecommendations'] ?? []),
      questionsForDoctor: List<String>.from(json['questionsForDoctor'] ?? []),
      rawExtractedText: json['rawExtractedText'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
