import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../models/lab_report.dart';

class LabTestDef {
  final String key;
  final String name;
  final List<String> aliases;
  final String category;
  final String defaultUnit;
  final double minNormal;
  final double maxNormal;
  final String clinicalInsightHigh;
  final String clinicalInsightLow;

  const LabTestDef({
    required this.key,
    required this.name,
    required this.aliases,
    required this.category,
    required this.defaultUnit,
    required this.minNormal,
    required this.maxNormal,
    required this.clinicalInsightHigh,
    required this.clinicalInsightLow,
  });
}

class LabOcrService {
  // Medical Master Catalog for regex scanning
  static final List<LabTestDef> _catalog = [
    // --- THYROID PANEL ---
    const LabTestDef(
      key: "tsh",
      name: "TSH (Thyroid Stimulating)",
      aliases: ["tsh", "thyroid stimulating hormone", "s-tsh", "thyrotropin"],
      category: "Thyroid",
      defaultUnit: "mIU/L",
      minNormal: 0.4,
      maxNormal: 4.2,
      clinicalInsightHigh:
          "Elevated TSH indicates subclinical or clinical hypothyroidism. May cause fatigue, weight gain, sluggish digestion, and cold intolerance.",
      clinicalInsightLow:
          "Low TSH suggests hyperthyroidism or excess thyroid replacement. May cause heart palpitations, anxiety, and heat intolerance.",
    ),
    const LabTestDef(
      key: "ft4",
      name: "Free T4 (Thyroxine)",
      aliases: ["free t4", "ft4", "free thyroxine"],
      category: "Thyroid",
      defaultUnit: "ng/dL",
      minNormal: 0.8,
      maxNormal: 1.8,
      clinicalInsightHigh: "Elevated Free T4 indicates excess active thyroid hormone circulating in the blood.",
      clinicalInsightLow: "Low Free T4 indicates reduced thyroid production, slowing metabolism and basal energy.",
    ),
    const LabTestDef(
      key: "ft3",
      name: "Free T3 (Triiodothyronine)",
      aliases: ["free t3", "ft3", "free triiodothyronine"],
      category: "Thyroid",
      defaultUnit: "pg/mL",
      minNormal: 2.0,
      maxNormal: 4.4,
      clinicalInsightHigh: "Elevated Free T3 indicates active hyperthyroidism or overactive T4 to T3 peripheral conversion.",
      clinicalInsightLow: "Low Free T3 suggests impaired T4-to-T3 conversion, often due to chronic stress, dieting, or selenium deficiency.",
    ),
    const LabTestDef(
      key: "t3_total",
      name: "Total T3",
      aliases: ["total t3", "s-t3", "triiodothyronine total"],
      category: "Thyroid",
      defaultUnit: "ng/dL",
      minNormal: 80.0,
      maxNormal: 200.0,
      clinicalInsightHigh: "High Total T3 indicates thyrotoxicosis or elevated thyroid binding globulin.",
      clinicalInsightLow: "Low Total T3 reflects reduced active thyroid hormone output.",
    ),
    const LabTestDef(
      key: "t4_total",
      name: "Total T4",
      aliases: ["total t4", "s-t4", "thyroxine total"],
      category: "Thyroid",
      defaultUnit: "ug/dL",
      minNormal: 4.5,
      maxNormal: 12.0,
      clinicalInsightHigh: "Elevated Total T4 is seen in hyperthyroidism or high estrogen/binding protein states.",
      clinicalInsightLow: "Low Total T4 indicates reduced total circulating thyroid hormone.",
    ),
    const LabTestDef(
      key: "anti_tpo",
      name: "Anti-TPO Antibodies",
      aliases: ["anti tpo", "anti-tpo", "tpo antibodies", "thyroid peroxidase antibody"],
      category: "Thyroid",
      defaultUnit: "IU/mL",
      minNormal: 0.0,
      maxNormal: 34.0,
      clinicalInsightHigh: "Elevated Anti-TPO antibodies strongly point to Hashimoto's Autoimmune Thyroiditis.",
      clinicalInsightLow: "Normal/negative Anti-TPO rules out primary peroxidase autoimmune thyroid disease.",
    ),

    // --- BLOOD & IRON (CBC & IRON PROFILE) ---
    const LabTestDef(
      key: "hb",
      name: "Hemoglobin",
      aliases: ["hemoglobin", "hb", "hgb"],
      category: "Blood & Iron",
      defaultUnit: "g/dL",
      minNormal: 12.0,
      maxNormal: 15.5,
      clinicalInsightHigh: "Elevated hemoglobin may indicate dehydration, high altitude adaptation, or polycythemia.",
      clinicalInsightLow: "Low hemoglobin signals anemia, impairing oxygen delivery and causing breathlessness and fatigue.",
    ),
    const LabTestDef(
      key: "ferritin",
      name: "Serum Ferritin",
      aliases: ["ferritin", "s-ferritin", "iron stores"],
      category: "Blood & Iron",
      defaultUnit: "ng/mL",
      minNormal: 20.0,
      maxNormal: 200.0,
      clinicalInsightHigh:
          "High ferritin can be a marker of acute inflammation, liver stress, or iron overload (hemochromatosis).",
      clinicalInsightLow:
          "Depleted ferritin indicates low iron storage. Frequently leads to chronic fatigue, restless legs, hair shedding, and heavy period weakness.",
    ),
    const LabTestDef(
      key: "iron_serum",
      name: "Serum Iron",
      aliases: ["serum iron", "s-iron", "iron serum"],
      category: "Blood & Iron",
      defaultUnit: "ug/dL",
      minNormal: 50.0,
      maxNormal: 170.0,
      clinicalInsightHigh: "High serum iron indicates excessive iron supplementation or hemolytic conditions.",
      clinicalInsightLow: "Low serum iron indicates deficient circulating iron for red blood cell production.",
    ),
    const LabTestDef(
      key: "tibc",
      name: "TIBC (Total Iron Binding)",
      aliases: ["tibc", "total iron binding capacity"],
      category: "Blood & Iron",
      defaultUnit: "ug/dL",
      minNormal: 250.0,
      maxNormal: 450.0,
      clinicalInsightHigh: "Elevated TIBC is a classic compensatory response to iron deficiency anemia.",
      clinicalInsightLow: "Low TIBC occurs in chronic inflammation, malnutrition, or iron overload.",
    ),
    const LabTestDef(
      key: "rbc",
      name: "RBC Count",
      aliases: ["rbc", "red blood cell count", "red cell count", "total rbc"],
      category: "Blood & Iron",
      defaultUnit: "10^6/uL",
      minNormal: 3.8,
      maxNormal: 5.2,
      clinicalInsightHigh: "High RBC count (erythrocytosis) occurs in dehydration or chronic hypoxia.",
      clinicalInsightLow: "Low RBC count is an essential diagnostic marker for anemia.",
    ),
    const LabTestDef(
      key: "wbc",
      name: "Total WBC Count (TLC)",
      aliases: ["wbc", "white blood cell count", "tlc", "total leucocyte count", "leukocytes"],
      category: "Blood & Iron",
      defaultUnit: "10^3/uL",
      minNormal: 4.0,
      maxNormal: 11.0,
      clinicalInsightHigh: "Elevated WBC indicates active bacterial/viral infection, systemic inflammation, or stress response.",
      clinicalInsightLow: "Low WBC (leukopenia) signals reduced immune defense, viral suppression, or bone marrow fatigue.",
    ),
    const LabTestDef(
      key: "platelets",
      name: "Platelet Count",
      aliases: ["platelets", "platelet count", "plt"],
      category: "Blood & Iron",
      defaultUnit: "10^3/uL",
      minNormal: 150.0,
      maxNormal: 450.0,
      clinicalInsightHigh: "High platelet count (thrombocytosis) occurs in acute phase inflammatory reactions.",
      clinicalInsightLow: "Low platelet count (thrombocytopenia) increases bruising and bleeding tendencies.",
    ),
    const LabTestDef(
      key: "hct",
      name: "Hematocrit (PCV)",
      aliases: ["hematocrit", "hct", "pcv", "packed cell volume"],
      category: "Blood & Iron",
      defaultUnit: "%",
      minNormal: 36.0,
      maxNormal: 46.0,
      clinicalInsightHigh: "Elevated hematocrit indicates hemoconcentration due to fluid deficit.",
      clinicalInsightLow: "Low hematocrit indicates reduced proportion of red blood cells in circulating blood.",
    ),
    const LabTestDef(
      key: "mcv",
      name: "MCV (Mean Corpuscular Vol)",
      aliases: ["mcv", "mean corpuscular volume"],
      category: "Blood & Iron",
      defaultUnit: "fL",
      minNormal: 80.0,
      maxNormal: 100.0,
      clinicalInsightHigh: "Elevated MCV (macrocytosis) strongly points to Vitamin B12 or Folate deficiency.",
      clinicalInsightLow: "Low MCV (microcytosis) indicates microcytic iron deficiency anemia or thalassemia trait.",
    ),
    const LabTestDef(
      key: "esr",
      name: "ESR (Erythrocyte Sed Rate)",
      aliases: ["esr", "erythrocyte sedimentation rate", "sed rate"],
      category: "Blood & Iron",
      defaultUnit: "mm/hr",
      minNormal: 0.0,
      maxNormal: 20.0,
      clinicalInsightHigh: "Elevated ESR is a key marker of non-specific systemic inflammation or auto-immune activity.",
      clinicalInsightLow: "Normal ESR indicates absence of significant acute systemic inflammatory cascade.",
    ),

    // --- VITAMINS & MINERALS ---
    const LabTestDef(
      key: "vitd",
      name: "Vitamin D3 (25-OH)",
      aliases: ["vitamin d", "vit d", "25-oh vitamin d", "calcidiol", "25-hydroxy"],
      category: "Vitamins",
      defaultUnit: "ng/mL",
      minNormal: 30.0,
      maxNormal: 100.0,
      clinicalInsightHigh: "Excessively high Vitamin D (above 100 ng/mL) can lead to hypercalcemia and kidney strain.",
      clinicalInsightLow:
          "Vitamin D insufficiency impairs immune health, mood regulation, bone density, and ovarian progesterone production.",
    ),
    const LabTestDef(
      key: "b12",
      name: "Vitamin B12",
      aliases: ["vitamin b12", "b12", "cobalamin", "cyanocobalamin"],
      category: "Vitamins",
      defaultUnit: "pg/mL",
      minNormal: 211.0,
      maxNormal: 911.0,
      clinicalInsightHigh: "Elevated B12 is usually harmless from supplementation, but extreme levels warrant liver evaluation.",
      clinicalInsightLow: "B12 deficiency causes tingling in hands/feet, brain fog, macrocytic anemia, and low nerve conduction.",
    ),
    const LabTestDef(
      key: "calcium",
      name: "Serum Calcium",
      aliases: ["serum calcium", "s-calcium", "calcium total"],
      category: "Vitamins",
      defaultUnit: "mg/dL",
      minNormal: 8.5,
      maxNormal: 10.5,
      clinicalInsightHigh: "High calcium (hypercalcemia) points to hyperparathyroidism or high Vitamin D toxicity.",
      clinicalInsightLow: "Low calcium (hypocalcemia) can cause muscle cramps, tingling, and bone loss.",
    ),
    const LabTestDef(
      key: "magnesium",
      name: "Serum Magnesium",
      aliases: ["magnesium", "s-magnesium", "serum mg"],
      category: "Vitamins",
      defaultUnit: "mg/dL",
      minNormal: 1.7,
      maxNormal: 2.4,
      clinicalInsightHigh: "High magnesium is uncommon outside of kidney impairment or over-supplementation.",
      clinicalInsightLow: "Low magnesium contributes to menstrual cramps, PMS anxiety, insomnia, and insulin resistance.",
    ),

    // --- METABOLIC & DIABETES ---
    const LabTestDef(
      key: "hba1c",
      name: "HbA1c (Glycated Hemoglobin)",
      aliases: ["hba1c", "a1c", "glycated hemoglobin", "glycohemoglobin"],
      category: "Metabolic",
      defaultUnit: "%",
      minNormal: 4.0,
      maxNormal: 5.6,
      clinicalInsightHigh:
          "HbA1c between 5.7% - 6.4% indicates prediabetes; >= 6.5% indicates diabetes. Reflects 3-month average blood glucose.",
      clinicalInsightLow: "Low HbA1c is uncommon; may occur in chronic anemia or red blood cell turnover disorders.",
    ),
    const LabTestDef(
      key: "glucose",
      name: "Fasting Blood Glucose",
      aliases: ["fasting glucose", "fasting blood sugar", "fbs", "glucose fasting", "serum glucose"],
      category: "Metabolic",
      defaultUnit: "mg/dL",
      minNormal: 70.0,
      maxNormal: 99.0,
      clinicalInsightHigh: "Elevated fasting glucose suggests reduced insulin sensitivity or impaired glucose tolerance.",
      clinicalInsightLow: "Low fasting glucose (hypoglycemia) can cause shakiness, dizziness, sweating, and brain fog.",
    ),
    const LabTestDef(
      key: "ppbs",
      name: "Post Prandial Blood Glucose",
      aliases: ["post prandial", "ppbs", "postprandial glucose", "2hr pp"],
      category: "Metabolic",
      defaultUnit: "mg/dL",
      minNormal: 70.0,
      maxNormal: 140.0,
      clinicalInsightHigh: "Elevated post-meal blood sugar indicates postprandial glucose dysregulation.",
      clinicalInsightLow: "Low post-meal sugar indicates reactive hypoglycemia.",
    ),
    const LabTestDef(
      key: "insulin",
      name: "Fasting Insulin",
      aliases: ["fasting insulin", "s-insulin", "serum insulin"],
      category: "Metabolic",
      defaultUnit: "uIU/mL",
      minNormal: 2.0,
      maxNormal: 10.0,
      clinicalInsightHigh: "Elevated fasting insulin is a major driver of PCOS hyperandrogenism and stubborn weight gain.",
      clinicalInsightLow: "Low fasting insulin indicates good basal insulin sensitivity.",
    ),

    // --- LIPID PROFILE ---
    const LabTestDef(
      key: "cholesterol",
      name: "Total Cholesterol",
      aliases: ["total cholesterol", "cholesterol total", "serum cholesterol"],
      category: "Lipids",
      defaultUnit: "mg/dL",
      minNormal: 125.0,
      maxNormal: 200.0,
      clinicalInsightHigh: "Elevated total cholesterol warrants evaluating saturated fat intake and metabolic health.",
      clinicalInsightLow: "Low cholesterol (< 120 mg/dL) can impair steroid hormone synthesis.",
    ),
    const LabTestDef(
      key: "triglycerides",
      name: "Triglycerides",
      aliases: ["triglycerides", "tg", "s-triglycerides"],
      category: "Lipids",
      defaultUnit: "mg/dL",
      minNormal: 40.0,
      maxNormal: 150.0,
      clinicalInsightHigh: "High triglycerides are associated with refined carbohydrate intake and metabolic syndrome.",
      clinicalInsightLow: "Low triglycerides are generally optimal and healthy.",
    ),
    const LabTestDef(
      key: "hdl",
      name: "HDL (Good Cholesterol)",
      aliases: ["hdl", "hdl cholesterol", "high density lipoprotein"],
      category: "Lipids",
      defaultUnit: "mg/dL",
      minNormal: 50.0,
      maxNormal: 90.0,
      clinicalInsightHigh: "High HDL is cardiovascular protective.",
      clinicalInsightLow: "Low HDL (< 50 mg/dL in females) increases cardiovascular risk.",
    ),
    const LabTestDef(
      key: "ldl",
      name: "LDL (Bad Cholesterol)",
      aliases: ["ldl", "ldl cholesterol", "low density lipoprotein"],
      category: "Lipids",
      defaultUnit: "mg/dL",
      minNormal: 50.0,
      maxNormal: 100.0,
      clinicalInsightHigh: "Elevated LDL increases atherogenic plaque risk.",
      clinicalInsightLow: "Low LDL is cardiovascular protective.",
    ),

    // --- LIVER FUNCTION TEST (LFT) ---
    const LabTestDef(
      key: "sgpt",
      name: "SGPT / ALT (Liver Enzyme)",
      aliases: ["sgpt", "alt", "alanine aminotransferase"],
      category: "Liver Function",
      defaultUnit: "U/L",
      minNormal: 7.0,
      maxNormal: 35.0,
      clinicalInsightHigh: "Elevated ALT/SGPT indicates hepatocellular inflammation, fatty liver, or medication stress.",
      clinicalInsightLow: "Low ALT is normal and healthy.",
    ),
    const LabTestDef(
      key: "sgot",
      name: "SGOT / AST (Liver Enzyme)",
      aliases: ["sgot", "ast", "aspartate aminotransferase"],
      category: "Liver Function",
      defaultUnit: "U/L",
      minNormal: 8.0,
      maxNormal: 35.0,
      clinicalInsightHigh: "Elevated AST/SGOT signals liver cell strain or muscular damage.",
      clinicalInsightLow: "Low AST is standard and healthy.",
    ),
    const LabTestDef(
      key: "alp",
      name: "Alkaline Phosphatase (ALP)",
      aliases: ["alp", "alkaline phosphatase", "alk phos"],
      category: "Liver Function",
      defaultUnit: "U/L",
      minNormal: 44.0,
      maxNormal: 120.0,
      clinicalInsightHigh: "High ALP suggests biliary duct congestion, high bone turnover, or gallbladder sluggishness.",
      clinicalInsightLow: "Low ALP may occur in zinc deficiency or hypothyroidism.",
    ),
    const LabTestDef(
      key: "bilirubin_total",
      name: "Total Bilirubin",
      aliases: ["total bilirubin", "s-bilirubin", "bilirubin total"],
      category: "Liver Function",
      defaultUnit: "mg/dL",
      minNormal: 0.2,
      maxNormal: 1.2,
      clinicalInsightHigh: "Elevated bilirubin causes mild jaundice; can occur in Gilbert's syndrome or biliary blockage.",
      clinicalInsightLow: "Low bilirubin has no clinical concern.",
    ),

    // --- KIDNEY FUNCTION TEST (KFT) ---
    const LabTestDef(
      key: "creatinine",
      name: "Serum Creatinine",
      aliases: ["creatinine", "s-creatinine", "serum creatinine"],
      category: "Kidney Function",
      defaultUnit: "mg/dL",
      minNormal: 0.5,
      maxNormal: 1.1,
      clinicalInsightHigh: "Elevated creatinine indicates reduced kidney filtration clearance or severe dehydration.",
      clinicalInsightLow: "Low creatinine occurs in low muscle mass or pregnancy hyperfiltration.",
    ),
    const LabTestDef(
      key: "uric_acid",
      name: "Serum Uric Acid",
      aliases: ["uric acid", "s-uric acid", "serum uric acid"],
      category: "Kidney Function",
      defaultUnit: "mg/dL",
      minNormal: 2.4,
      maxNormal: 6.0,
      clinicalInsightHigh: "High uric acid can cause joint gout crystals and kidney stone risk.",
      clinicalInsightLow: "Low uric acid is uncommon and generally harmless.",
    ),
    const LabTestDef(
      key: "bun",
      name: "BUN (Blood Urea Nitrogen)",
      aliases: ["bun", "blood urea nitrogen", "serum urea"],
      category: "Kidney Function",
      defaultUnit: "mg/dL",
      minNormal: 7.0,
      maxNormal: 20.0,
      clinicalInsightHigh: "High BUN indicates high protein breakdown, dehydration, or reduced kidney clearance.",
      clinicalInsightLow: "Low BUN occurs in low protein intake or overhydration.",
    ),

    // --- HORMONES ---
    const LabTestDef(
      key: "lh",
      name: "LH (Luteinizing Hormone)",
      aliases: ["luteinizing hormone", "lh", "s-lh"],
      category: "Hormones",
      defaultUnit: "mIU/mL",
      minNormal: 2.4,
      maxNormal: 12.6,
      clinicalInsightHigh: "Elevated LH relative to FSH (LH:FSH ratio > 2:1) is a key diagnostic indicator of PCOS.",
      clinicalInsightLow: "Low LH can indicate hypothalamic amenorrhea, severe low energy availability, or stress.",
    ),
    const LabTestDef(
      key: "fsh",
      name: "FSH (Follicle Stimulating)",
      aliases: ["follicle stimulating hormone", "fsh", "s-fsh"],
      category: "Hormones",
      defaultUnit: "mIU/mL",
      minNormal: 3.5,
      maxNormal: 12.5,
      clinicalInsightHigh: "Elevated baseline FSH can indicate diminished ovarian reserve or perimenopausal transition.",
      clinicalInsightLow: "Low FSH suppresses follicle development and delays ovulation.",
    ),
    const LabTestDef(
      key: "testosterone",
      name: "Total / Free Testosterone",
      aliases: ["testosterone", "free testosterone", "total testosterone", "s-testosterone"],
      category: "Hormones",
      defaultUnit: "ng/dL",
      minNormal: 15.0,
      maxNormal: 70.0,
      clinicalInsightHigh: "Elevated testosterone in females contributes to adult cystic acne, hirsutism, and ovulation delay.",
      clinicalInsightLow: "Low testosterone can contribute to loss of libido, muscle tone reduction, and low motivation.",
    ),
    const LabTestDef(
      key: "estradiol",
      name: "Estradiol (E2)",
      aliases: ["estradiol", "e2", "estrogen", "serum estradiol"],
      category: "Hormones",
      defaultUnit: "pg/mL",
      minNormal: 30.0,
      maxNormal: 200.0,
      clinicalInsightHigh: "High estradiol relative to progesterone (estrogen dominance) can cause heavy periods and breast tenderness.",
      clinicalInsightLow: "Low estradiol causes vaginal dryness, hot flashes, and delayed endometrial growth.",
    ),
    const LabTestDef(
      key: "progesterone",
      name: "Progesterone",
      aliases: ["progesterone", "prog", "s-progesterone"],
      category: "Hormones",
      defaultUnit: "ng/mL",
      minNormal: 5.0,
      maxNormal: 25.0,
      clinicalInsightHigh: "High progesterone is typical during luteal phase or early pregnancy.",
      clinicalInsightLow: "Sub-optimal luteal progesterone indicates weak or anovulatory cycle, triggering PMS anxiety.",
    ),
    const LabTestDef(
      key: "prolactin",
      name: "Serum Prolactin",
      aliases: ["prolactin", "s-prolactin", "prl"],
      category: "Hormones",
      defaultUnit: "ng/mL",
      minNormal: 4.8,
      maxNormal: 23.3,
      clinicalInsightHigh: "Elevated prolactin (hyperprolactinemia) suppresses ovulation and can cause irregular cycles or galactorrhea.",
      clinicalInsightLow: "Low prolactin is rare.",
    ),
    const LabTestDef(
      key: "crp",
      name: "C-Reactive Protein (CRP)",
      aliases: ["crp", "c-reactive protein", "hs-crp", "hscrp"],
      category: "Inflammation",
      defaultUnit: "mg/L",
      minNormal: 0.0,
      maxNormal: 3.0,
      clinicalInsightHigh: "Elevated CRP is a sensitive direct biomarker of systemic metabolic or acute infection inflammation.",
      clinicalInsightLow: "Low CRP indicates low baseline inflammatory activity.",
    ),
  ];

  /// Process uploaded PDF/image document bytes or raw text
  static Future<LabReport> processMedicalReport({
    required String fileName,
    List<int>? fileBytes,
    String? filePath,
    String? rawText,
    String? ocrApiUrl,
    String? geminiApiKey,
  }) async {
    String text = rawText ?? '';

    if (text.isEmpty && (ocrApiUrl != null && ocrApiUrl.isNotEmpty) && fileBytes != null) {
      text = await _callUnlimitedOcrApi(ocrApiUrl, fileName, fileBytes);
    }

    if (text.isEmpty && fileBytes != null && fileBytes.isNotEmpty) {
      text = extractTextFromPdfBytes(fileBytes);
    } else if (text.isEmpty && filePath != null && filePath.isNotEmpty) {
      try {
        final f = File(filePath);
        if (await f.exists()) {
          final bytes = await f.readAsBytes();
          text = extractTextFromPdfBytes(bytes);
        }
      } catch (e) {
        debugPrint("Error reading file path: $e");
      }
    }

    LabReport? report;

    // 1. Try local offline multi-stage engine first
    if (text.trim().isNotEmpty) {
      try {
        final biomarkers = _parseBiomarkersFromText(text);
        if (biomarkers.isNotEmpty) {
          final score = _calculateOverallScore(biomarkers);
          final status = _determineStatus(score);

          report = LabReport(
            id: "report_${DateTime.now().millisecondsSinceEpoch}",
            fileName: fileName,
            reportDate: DateTime.now(),
            title: _determineReportTitle(fileName, text, biomarkers),
            overallScore: score,
            overallStatus: status,
            biomarkers: biomarkers,
            keyFindings: _generateKeyFindings(biomarkers),
            dietRecommendations: _generateDietRecommendations(biomarkers),
            supplementRecommendations: _generateSupplementRecommendations(biomarkers),
            lifestyleRecommendations: _generateLifestyleRecommendations(biomarkers),
            questionsForDoctor: _generateDoctorQuestions(biomarkers),
            rawExtractedText: text,
            createdAt: DateTime.now(),
          );
        }
      } catch (e) {
        debugPrint("Local OCR parsing notice: $e");
      }
    }

    // 2. Fallback to Gemini AI if API key is provided and local extraction needs AI assistance
    if ((report == null || report.biomarkers.length < 3) &&
        geminiApiKey != null &&
        geminiApiKey.trim().isNotEmpty) {
      try {
        return await analyzeWithGeminiAI(
          fileName: fileName,
          text: text,
          fileBytes: fileBytes,
          apiKey: geminiApiKey.trim(),
        );
      } catch (e) {
        debugPrint("Gemini AI fallback error: $e");
        // Always rethrow so "Invalid Document" errors surface to the user
        rethrow;
      }
    }

    if (report != null) return report;

    throw Exception(
      "Invalid Document: Could not extract lab biomarkers from this file. Please ensure it is a valid text or image medical lab report.",
    );
  }

  /// Analyze report using Google Gemini 1.5 / 2.0 Flash REST API
  static Future<LabReport> analyzeWithGeminiAI({
    required String fileName,
    required String text,
    List<int>? fileBytes,
    required String apiKey,
  }) async {
    // Truncate text to avoid huge payloads causing timeouts (keep first 12000 chars which covers most lab reports)
    final truncatedText = text.length > 12000 ? text.substring(0, 12000) : text;

    final promptText = """
You are a board-certified clinical laboratory pathologist and medical AI analyzer.
First, verify if this document is actually a medical or diagnostic lab report. If it is NOT a medical report (e.g., it's a resume, a bill, a normal letter, or random text), set "isMedicalReport" to false and return empty arrays. Do not try to extract names, ages, dates, or non-medical parameters as biomarkers.
If it is a medical report, set "isMedicalReport" to true and extract ALL diagnostic test markers, their values, units, reference ranges, and health statuses.

Report Filename: $fileName
Extracted Document Text:
$truncatedText

Return strict JSON only (no markdown wrapping, no extra text) matching this JSON structure:
{
  "isMedicalReport": true,
  "title": "Comprehensive Diagnostic Lab Report",
  "overallScore": 80,
  "overallStatus": "Good — Minor Biomarker Adjustments Needed",
  "biomarkers": [
    {
      "name": "Test Name",
      "value": 12.6,
      "unit": "g/dL",
      "referenceRange": "11.5 - 16.5",
      "status": "normal",
      "category": "Blood & Iron",
      "clinicalInsight": "Detailed medical explanation of this marker result."
    }
  ],
  "keyFindings": [
    "Key finding bullet point 1",
    "Key finding bullet point 2"
  ],
  "dietRecommendations": [
    "Diet recommendation 1"
  ],
  "supplementRecommendations": [
    "Supplement recommendation 1"
  ],
  "lifestyleRecommendations": [
    "Lifestyle recommendation 1"
  ],
  "questionsForDoctor": [
    "Question for doctor 1"
  ]
}

Note: For status, use strictly one of: "normal", "high", "low", "borderline".
Category should be one of: "Blood & Iron", "Thyroid", "Hormones", "Vitamins", "Metabolic", "Lipids", "Liver Function", "Kidney Function", "General Diagnostics".
""";

    Map<String, dynamic> requestBody;

    if (text.trim().isNotEmpty) {
      requestBody = {
        "contents": [
          {
            "parts": [
              {"text": promptText}
            ]
          }
        ],
        "generationConfig": {
          "responseMimeType": "application/json"
        }
      };
    } else if (fileBytes != null && fileBytes.isNotEmpty) {
      final mimeType = fileName.toLowerCase().endsWith(".pdf")
          ? "application/pdf"
          : fileName.toLowerCase().endsWith(".png")
              ? "image/png"
              : "image/jpeg";

      final base64Data = base64Encode(fileBytes);

      requestBody = {
        "contents": [
          {
            "parts": [
              {"text": promptText},
              {
                "inline_data": {
                  "mime_type": mimeType,
                  "data": base64Data
                }
              }
            ]
          }
        ],
        "generationConfig": {
          "responseMimeType": "application/json"
        }
      };
    } else {
      throw Exception("No text or image data available for Gemini AI analysis.");
    }

    // Support both AQ. auth keys (x-goog-api-key header) and AIza standard API keys (?key= param)
    final isAuthKey = apiKey.startsWith('AQ.');
    final Uri uri;
    final Map<String, String> headers;

    if (isAuthKey) {
      uri = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent",
      );
      headers = {
        "Content-Type": "application/json",
        "x-goog-api-key": apiKey,
      };
    } else {
      uri = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=$apiKey",
      );
      headers = {"Content-Type": "application/json"};
    }

    http.Response response;
    try {
      response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw Exception("Gemini AI timed out. The report may be too large. Please try again or use a smaller/clearer PDF.");
    }

    if (response.statusCode == 200) {
      final resJson = jsonDecode(response.body);
      String rawJson = "";
      if (resJson['candidates'] != null &&
          (resJson['candidates'] as List).isNotEmpty) {
        final cand = resJson['candidates'][0];
        if (cand['content'] != null && cand['content']['parts'] != null) {
          rawJson = cand['content']['parts'][0]['text'] ?? '';
        }
      }

      if (rawJson.startsWith("```")) {
        rawJson = rawJson.replaceAll(RegExp(r'^```json\s*|^```\s*|```$'), '').trim();
      }

      final parsedData = jsonDecode(rawJson) as Map<String, dynamic>;

      final isMedicalReport = parsedData['isMedicalReport'] as bool? ?? true;
      if (!isMedicalReport) {
        throw Exception("Invalid Document: The uploaded file does not appear to be a valid medical laboratory report.");
      }

      final title = parsedData['title'] as String? ?? "AI Medical Analysis Report";
      final overallScore = (parsedData['overallScore'] as num?)?.toInt() ?? 78;
      final overallStatus = parsedData['overallStatus'] as String? ?? "Analyzed by Gemini Medical AI";

      final rawBiomarkers = (parsedData['biomarkers'] as List?) ?? [];
      final List<LabBiomarker> biomarkers = [];

      for (var bm in rawBiomarkers) {
        final bMap = bm as Map<String, dynamic>;
        final bName = bMap['name'] as String? ?? "Diagnostic Test";
        final bVal = (bMap['value'] as num?)?.toDouble() ?? 0.0;
        final bUnit = bMap['unit'] as String? ?? "";
        final bRef = bMap['referenceRange'] as String? ?? "Standard Range";
        final bCat = bMap['category'] as String? ?? "General Diagnostics";
        final bInsight = bMap['clinicalInsight'] as String? ?? "Analyzed by AI.";

        BiomarkerStatus bStatus = BiomarkerStatus.normal;
        final stStr = (bMap['status'] as String? ?? 'normal').toLowerCase();
        if (stStr == 'high') bStatus = BiomarkerStatus.high;
        else if (stStr == 'low') bStatus = BiomarkerStatus.low;
        else if (stStr == 'borderline') bStatus = BiomarkerStatus.borderline;

        biomarkers.add(LabBiomarker(
          id: "bm_ai_${DateTime.now().millisecondsSinceEpoch}_${biomarkers.length}",
          name: bName,
          value: bVal,
          valueDisplay: bVal.toString(),
          unit: bUnit,
          referenceRange: bRef,
          status: bStatus,
          category: bCat,
          clinicalInsight: bInsight,
        ));
      }

      final keyFindings = (parsedData['keyFindings'] as List?)?.map((e) => e.toString()).toList() ?? ["Parsed report successfully."];
      final dietRecs = (parsedData['dietRecommendations'] as List?)?.map((e) => e.toString()).toList() ?? ["Maintain balanced nutrition."];
      final suppRecs = (parsedData['supplementRecommendations'] as List?)?.map((e) => e.toString()).toList() ?? ["Consult doctor for supplements."];
      final lifestyleRecs = (parsedData['lifestyleRecommendations'] as List?)?.map((e) => e.toString()).toList() ?? ["Maintain healthy sleep routines."];
      final doctorQuestions = (parsedData['questionsForDoctor'] as List?)?.map((e) => e.toString()).toList() ?? ["Review findings with physician."];

      return LabReport(
        id: "report_ai_${DateTime.now().millisecondsSinceEpoch}",
        fileName: fileName,
        reportDate: DateTime.now(),
        title: title,
        overallScore: overallScore,
        overallStatus: overallStatus,
        biomarkers: biomarkers,
        keyFindings: keyFindings,
        dietRecommendations: dietRecs,
        supplementRecommendations: suppRecs,
        lifestyleRecommendations: lifestyleRecs,
        questionsForDoctor: doctorQuestions,
        rawExtractedText: text,
        createdAt: DateTime.now(),
      );
    } else {
      throw Exception("Gemini AI API Error (${response.statusCode}): ${response.body}");
    }
  }

  /// Extract text from PDF bytes using Syncfusion PDF page by page
  static String extractTextFromPdfBytes(List<int> bytes) {
    try {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final StringBuffer sb = StringBuffer();

      // Extract each page individually to ensure multi-page PDFs are fully captured
      for (int i = 0; i < document.pages.count; i++) {
        final String pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        sb.writeln("--- PAGE ${i + 1} ---");
        sb.writeln(pageText);
      }

      final resultText = sb.toString();
      document.dispose();
      return resultText.trim().isNotEmpty ? resultText : extractor.extractText();
    } catch (e) {
      debugPrint("PDF Extraction Error: $e");
      return '';
    }
  }

  /// Optional HTTP multipart POST request to Unlimited-OCR / custom OCR endpoint
  static Future<String> _callUnlimitedOcrApi(
      String apiUrl, String fileName, List<int> fileBytes) async {
    try {
      final uri = Uri.parse(apiUrl);
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
        ),
      );

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map && decoded.containsKey('text')) {
          return decoded['text'] as String;
        } else if (decoded is Map && decoded.containsKey('markdown')) {
          return decoded['markdown'] as String;
        } else if (decoded is String) {
          return decoded;
        }
      }
    } catch (e) {
      debugPrint("Unlimited-OCR API Error: $e");
    }
    return '';
  }

  /// Parse raw text string dynamically using bulletproof multi-pattern medical parser
  static List<LabBiomarker> _parseBiomarkersFromText(String text) {
    if (text.isEmpty) {
      throw Exception("Could not extract any readable text from this document. If this is a scanned image/PDF, please ensure it has clear selectable text.");
    }

    // Step 1: STRICT medical-first gate — validate BEFORE any extraction attempt.
    // This prevents car insurance, resumes, bills, etc. from ever reaching the parser.
    if (!_verifyIsMedicalReport(text, [])) {
      throw Exception(
        "Invalid Document: The uploaded file does not appear to be a medical or laboratory report. Please upload a valid lab report PDF.",
      );
    }

    // Step 2: Pre-clean boilerplate text lines (MethodName, dates, page footers)
    final cleanedText = _cleanRawText(text);

    List<LabBiomarker> parsedList = [];

    // Step 3: Line-by-Line & Context-Window Extraction Engine
    _extractAllBiomarkersFromText(cleanedText, parsedList);

    // Step 4: Deduplication & Clean Up
    final uniqueList = _deduplicateBiomarkers(parsedList);

    if (uniqueList.isEmpty) {
      throw Exception(
        "Invalid Document: The uploaded file does not appear to be a recognized medical or laboratory report. Please upload a valid lab report PDF.",
      );
    }

    return uniqueList;
  }

  /// Clean boilerplate lines, patient demographics, doctor signatures from OCR text
  static String _cleanRawText(String raw) {
    final lines = raw.split(RegExp(r'[\r\n]+'));
    final List<String> cleanLines = [];

    for (var l in lines) {
      final t = l.trim();
      if (t.isEmpty) continue;
      final lower = t.toLowerCase();

      // Skip noise lines, doctor signatures, patient demographics
      if (lower.startsWith("methodname:") ||
          lower.startsWith("releasedate:") ||
          lower.startsWith("result finalized") ||
          lower.startsWith("ack. date:") ||
          lower.startsWith("order date") ||
          lower.startsWith("printed at:") ||
          lower.startsWith("printed by:") ||
          lower.startsWith("patient name:") ||
          lower.startsWith("patient name") ||
          lower.startsWith("age/gender:") ||
          lower.startsWith("age/gender") ||
          lower.startsWith("uhid:") ||
          lower.startsWith("dob:") ||
          lower.startsWith("bill no:") ||
          lower.startsWith("bill no") ||
          lower.startsWith("ref.by:") ||
          lower.startsWith("ref.by") ||
          lower.startsWith("referred by:") ||
          lower.startsWith("col.date") ||
          lower.startsWith("rep.date") ||
          lower.startsWith("dr. ") ||
          lower.startsWith("dr ") ||
          lower.contains("doctor") ||
          lower.contains("physician") ||
          lower.contains("hospital") ||
          lower.contains("diagnostic centre") ||
          lower.contains("clinical laboratory") ||
          lower.startsWith("note:") ||
          lower.startsWith("page:") ||
          lower.contains("computer generated report")) {
        continue;
      }
      cleanLines.add(t);
    }
    return cleanLines.join('\n');
  }

  /// Master Biomarker Extractor Engine
  static void _extractAllBiomarkersFromText(String text, List<LabBiomarker> parsedList) {
    final lines = text.split(RegExp(r'[\r\n]+'));

    // Master Clinical Units Pattern
    final unitRegex = RegExp(
      r'\b(gm/dl|g/dl|g/l|mg/dl|mg/l|µg/dl|ug/dl|ng/ml|ng/dl|pg/ml|pg/dl|miu/l|miu/ml|µiu/ml|uiu/ml|u/l|iu/l|iu/ml|mmol/l|µmol/l|umol/l|%|10\^3/µl|10\^3/ul|10\^6/µl|10\^6/ul|k/ul|m/ul|x10\^3/ul|x10\^6/ul|fl|pg|mm/1hour|mm/hr|meq/l|nmol/l|pmol/l|/hpf|cells/cumm|cells/µl|cells/ul|lakhs cells / cumm|lakhs/cumm|lakh/µl|lakh/ul|millions cells / cumm|million|millions|cubic microns|micro microgram|u/ml)\b',
      caseSensitive: false,
    );

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.length < 3) continue;

      final lowerLine = line.toLowerCase();

      // Skip non-test headers and patient info lines
      if (lowerLine.startsWith("patient name") ||
          lowerLine.startsWith("age/gender") ||
          lowerLine.startsWith("uhid:") ||
          lowerLine.startsWith("dob:") ||
          lowerLine.startsWith("bill no") ||
          lowerLine.startsWith("ref.by") ||
          lowerLine.startsWith("col.date") ||
          lowerLine.startsWith("rep.date") ||
          lowerLine.startsWith("service name") ||
          lowerLine.startsWith("name of test") ||
          lowerLine.startsWith("laboratory report") ||
          lowerLine.startsWith("haematology report") ||
          lowerLine.startsWith("hormones assay report") ||
          lowerLine.startsWith("cbc with haemogram") ||
          lowerLine.startsWith("differential count") ||
          lowerLine.startsWith("thyroid profile") ||
          lowerLine.startsWith("thyroid hormone panel") ||
          lowerLine.contains("dr.") ||
          lowerLine.contains("doctor") ||
          lowerLine.contains("mrs.") ||
          lowerLine.contains("mr.") ||
          lowerLine.contains("ms.")) {
        continue;
      }

      // Check for value in current line OR block (i..i+2)
      int endIdx = (i + 3 < lines.length) ? i + 3 : lines.length;
      String blockStr = lines.sublist(i, endIdx).join(' ');

      // Check for Flag (L or H or High or Low)
      String? flag;
      if (RegExp(r'\b[LH]\b').hasMatch(line) || lowerLine.contains(" high") || lowerLine.contains(" low")) {
        if (line.contains(RegExp(r'\bL\b')) || lowerLine.contains(" low")) {
          flag = "low";
        } else if (line.contains(RegExp(r'\bH\b')) || lowerLine.contains(" high")) {
          flag = "high";
        }
      }

      // Find reference range in line/block
      String? refRange;
      String femaleRef = "";
      final refMatch = RegExp(r'\(?\s*(\d+(?:\.\d+)?)\s*[-–to]+\s*(\d+(?:\.\d+)?)\s*\)?').firstMatch(blockStr);
      
      // Check for gender specific reference ranges like M:13.5-18.5 F:11.5-16.5
      final fMatch = RegExp(r'F:\s*(\d+(?:\.\d+)?)\s*[-–to]+\s*(\d+(?:\.\d+)?)', caseSensitive: false).firstMatch(blockStr);
      if (fMatch != null) {
        femaleRef = "${fMatch.group(1)} - ${fMatch.group(2)}";
      } else if (refMatch != null) {
        refRange = "${refMatch.group(1)} - ${refMatch.group(2)}";
      }

      // Extract Unit
      String? matchedUnit;
      final unitM = unitRegex.firstMatch(line) ?? unitRegex.firstMatch(blockStr);
      if (unitM != null) {
        matchedUnit = unitM.group(0)!;
      }

      // Find result value
      double? value;
      String? valStr;

      final numMatches = RegExp(r'\b(\d+(?:\.\d+)?)\b').allMatches(line);
      for (var nm in numMatches) {
        final s = nm.group(1)!;
        final v = double.tryParse(s);
        if (v != null && v > 0 && v < 10000) {
          // Skip min/max of ref range
          if (refMatch != null && (s == refMatch.group(1) || s == refMatch.group(2))) {
            continue;
          }
          if (fMatch != null && (s == fMatch.group(1) || s == fMatch.group(2))) {
            continue;
          }
          value = v;
          valStr = s;
          break;
        }
      }

      // If value wasn't on line i, check line i+1
      if (value == null && i + 1 < lines.length) {
        final nextLine = lines[i + 1].trim();
        final nextNum = RegExp(r'\b(\d+(?:\.\d+)?)\b').firstMatch(nextLine);
        if (nextNum != null) {
          final v = double.tryParse(nextNum.group(1)!);
          if (v != null && v > 0 && v < 10000) {
            value = v;
            valStr = nextNum.group(1)!;
          }
        }
      }

      if (value == null) continue;

      // Extract Test Name (text before numbers/units on current line or line above)
      String namePart = line.split(RegExp(r'\b[LH]\b|\d')).first.trim();
      namePart = namePart.replaceAll(RegExp(r'[:;,=\-*_#]|\*\*'), '').trim();

      if (namePart.length < 2 && i > 0) {
        final prev = lines[i - 1].trim().replaceAll(RegExp(r'[:;,=\-*_#]|\*\*'), '').trim();
        if (prev.length >= 2 && !RegExp(r'^\d+$').hasMatch(prev)) {
          namePart = prev;
        }
      }

      // Clean up test name
      if (namePart.toLowerCase().endsWith(" serum")) {
        namePart = namePart.substring(0, namePart.length - 6).trim();
      }
      if (namePart.startsWith(",")) namePart = namePart.substring(1).trim();

      final lowerName = namePart.toLowerCase();
      if (lowerName.length < 2 ||
          lowerName == "test" ||
          lowerName == "result" ||
          lowerName == "unit" ||
          lowerName == "investigation" ||
          lowerName == "observed value" ||
          lowerName == "reference range") {
        continue;
      }

      // Check status
      BiomarkerStatus status = BiomarkerStatus.normal;
      String insight = "Lab test result is within standard range.";

      final activeRef = femaleRef.isNotEmpty ? femaleRef : refRange;
      if (activeRef != null && activeRef.isNotEmpty) {
        final parts = activeRef.split('-').map((e) => double.tryParse(e.trim())).toList();
        if (parts.length == 2 && parts[0] != null && parts[1] != null) {
          final minR = parts[0]!;
          final maxR = parts[1]!;
          if (value > maxR) {
            status = BiomarkerStatus.high;
            insight = "Result ($value) is higher than upper reference limit ($maxR).";
          } else if (value < minR) {
            status = BiomarkerStatus.low;
            insight = "Result ($value) is lower than lower reference limit ($minR).";
          }
        }
      } else if (flag == "high") {
        status = BiomarkerStatus.high;
        insight = "Flagged high in report.";
      } else if (flag == "low") {
        status = BiomarkerStatus.low;
        insight = "Flagged low in report.";
      }

      // Find catalog insight match for richer clinical details if available
      final catalogMatch = _catalog.firstWhere(
        (c) => c.aliases.any((a) => lowerName.contains(a.toLowerCase())),
        orElse: () => const LabTestDef(
          key: "gen",
          name: "",
          aliases: [],
          category: "General Diagnostics",
          defaultUnit: "",
          minNormal: 0,
          maxNormal: 0,
          clinicalInsightHigh: "",
          clinicalInsightLow: "",
        ),
      );

      // If it has no unit and is not a known catalog biomarker, it's likely junk text (e.g. "Age 24")
      if (matchedUnit == null && catalogMatch.name.isEmpty) {
        continue;
      }

      String category = catalogMatch.category.isNotEmpty && catalogMatch.category != "General Diagnostics"
          ? catalogMatch.category
          : _categorizeTestName(namePart);

      if (status == BiomarkerStatus.high && catalogMatch.clinicalInsightHigh.isNotEmpty) {
        insight = catalogMatch.clinicalInsightHigh;
      } else if (status == BiomarkerStatus.low && catalogMatch.clinicalInsightLow.isNotEmpty) {
        insight = catalogMatch.clinicalInsightLow;
      }

      parsedList.add(LabBiomarker(
        id: "bm_${DateTime.now().millisecondsSinceEpoch}_${parsedList.length}",
        name: catalogMatch.name.isNotEmpty ? catalogMatch.name : namePart,
        value: value,
        valueDisplay: valStr ?? value.toString(),
        unit: matchedUnit ?? catalogMatch.defaultUnit,
        referenceRange: activeRef ?? (catalogMatch.minNormal > 0 ? "${catalogMatch.minNormal} - ${catalogMatch.maxNormal}" : "Standard Range"),
        status: status,
        category: category,
        clinicalInsight: insight,
      ));
    }
  }

  /// Helper to categorize uncataloged test names
  static String _categorizeTestName(String name) {
    final l = name.toLowerCase();
    if (l.contains("t3") || l.contains("t4") || l.contains("tsh") || l.contains("thyroid")) return "Thyroid";
    if (l.contains("ferritin") || l.contains("iron") || l.contains("tibc")) return "Blood & Iron";
    if (l.contains("hemoglobin") || l.contains("wbc") || l.contains("rbc") || l.contains("platelet") || l.contains("mcv") || l.contains("mch") || l.contains("pcv") || l.contains("neutrophil") || l.contains("lymphocyte") || l.contains("esr")) return "Blood & Iron";
    if (l.contains("vitamin") || l.contains("calcium") || l.contains("magnesium") || l.contains("zinc") || l.contains("b12")) return "Vitamins";
    if (l.contains("glucose") || l.contains("hba1c") || l.contains("insulin")) return "Metabolic";
    if (l.contains("cholesterol") || l.contains("triglycerides") || l.contains("hdl") || l.contains("ldl")) return "Lipids";
    if (l.contains("prolactin") || l.contains("lh") || l.contains("fsh") || l.contains("testosterone") || l.contains("estradiol") || l.contains("progesterone")) return "Hormones";
    return "General Diagnostics";
  }

  /// Deduplicate biomarkers by normalized test name
  static List<LabBiomarker> _deduplicateBiomarkers(List<LabBiomarker> list) {
    final Map<String, LabBiomarker> map = {};
    for (var b in list) {
      final key = b.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (!map.containsKey(key)) {
        map[key] = b;
      }
    }
    return map.values.toList();
  }

  /// Medical Report Validation Engine
  /// Returns true ONLY if the document is highly likely to be a medical/laboratory report.
  /// Requires both structural lab keywords AND biomedical terms to be present.
  static bool _verifyIsMedicalReport(String text, List<LabBiomarker> parsedCatalogMarkers) {
    final lower = text.toLowerCase();

    // IMMEDIATE REJECTION: documents with these strong non-medical signals
    final nonMedicalSignals = [
      'insurance policy', 'car insurance', 'vehicle insurance', 'motor insurance',
      'premium amount', 'policy number', 'policy no', 'insured vehicle',
      'sum insured', 'nominee', 'claim form', 'invoice', 'quotation',
      'terms and conditions', 'dear customer', 'sincerely yours',
      'regards,', 'resume', 'curriculum vitae', 'work experience',
      'job description', 'cover letter', 'to whom it may concern',
      'rental agreement', 'lease agreement', 'bank statement',
    ];
    for (final signal in nonMedicalSignals) {
      if (lower.contains(signal)) return false;
    }

    // STRUCTURAL LAB KEYWORDS — these appear in actual lab reports
    final structuralKeywords = [
      'reference range', 'ref. range', 'ref range', 'normal range',
      'observed value', 'test result', 'investigation', 'haematology',
      'biochemistry', 'pathology', 'specimen', 'sample type',
      'reporting laboratory', 'clinical laboratory', 'diagnostic report',
    ];

    // BIOMEDICAL TERMS — actual biological parameters
    final biomedicalTerms = [
      'hemoglobin', 'haemoglobin', 'platelet', 'creatinine', 'bilirubin',
      'cholesterol', 'triglycerides', 'glucose', 'insulin', 'ferritin',
      'thyroid', 'tsh', 'estradiol', 'progesterone', 'testosterone',
      'prolactin', 'vitamin d', 'vitamin b12', 'serum iron', 'tibc',
      'wbc', 'rbc', 'hba1c', 'uric acid', 'sgpt', 'sgot', 'alkaline phosphatase',
      'blood urea', 'sodium', 'potassium', 'lymphocyte', 'neutrophil',
    ];

    // MEDICAL UNITS — only found in lab reports
    final medicalUnits = [
      'g/dl', 'mg/dl', 'ng/ml', 'pg/ml', 'miu/l', 'miu/ml', 'u/l',
      'iu/l', 'mmol/l', 'µmol/l', 'umol/l', 'µg/dl', 'ug/dl',
      'ng/dl', '10^3/ul', '10^6/ul', 'k/ul', 'm/ul', 'mm/hr',
    ];

    int structuralCount = 0;
    for (final kw in structuralKeywords) {
      if (lower.contains(kw)) structuralCount++;
    }

    int biomedicalCount = 0;
    for (final term in biomedicalTerms) {
      if (lower.contains(term)) biomedicalCount++;
    }

    int unitCount = 0;
    for (final unit in medicalUnits) {
      if (lower.contains(unit)) unitCount++;
    }

    // A valid lab report must satisfy AT LEAST ONE of:
    // 1. Has 1+ structural lab keyword AND 1+ biomedical term
    // 2. Has 3+ biomedical terms (clearly a panel)
    // 3. Has 2+ medical units AND 1+ biomedical term
    if (structuralCount >= 1 && biomedicalCount >= 1) return true;
    if (biomedicalCount >= 3) return true;
    if (unitCount >= 2 && biomedicalCount >= 1) return true;

    return false;
  }


  /// Preset Sample Reports
  static List<LabReport> getPresetSampleReports() {
    final now = DateTime.now();

    return [
      LabReport(
        id: "sample_pcos_hormones",
        fileName: "Hormone_PCOS_Comprehensive_Panel.pdf",
        reportDate: now.subtract(const Duration(days: 2)),
        title: "Hormonal & PCOS Diagnostic Panel",
        overallScore: 68,
        overallStatus: "Attention Recommended — Elevated LH/FSH Ratio & Free Testosterone",
        biomarkers: const [
          LabBiomarker(
            id: "b1",
            name: "LH (Luteinizing Hormone)",
            value: 14.2,
            valueDisplay: "14.2",
            unit: "mIU/mL",
            referenceRange: "2.4 - 12.6",
            status: BiomarkerStatus.high,
            category: "Hormones",
            clinicalInsight:
                "Elevated LH levels during early follicular phase can disrupt normal ovulation and contribute to irregular menstrual cycles commonly seen in PCOS.",
          ),
          LabBiomarker(
            id: "b2",
            name: "FSH (Follicle Stimulating)",
            value: 4.8,
            valueDisplay: "4.8",
            unit: "mIU/mL",
            referenceRange: "3.5 - 12.5",
            status: BiomarkerStatus.normal,
            category: "Hormones",
            clinicalInsight:
                "Normal FSH level. However, LH/FSH ratio is ~3:1 (optimal is 1:1), indicating a pattern characteristic of polycystic ovarian syndrome.",
          ),
          LabBiomarker(
            id: "b3",
            name: "Free Testosterone",
            value: 4.2,
            valueDisplay: "4.2",
            unit: "pg/mL",
            referenceRange: "0.5 - 3.2",
            status: BiomarkerStatus.high,
            category: "Hormones",
            clinicalInsight:
                "Slightly elevated free testosterone may cause symptoms such as adult acne, facial hair growth, or scalp hair thinning.",
          ),
          LabBiomarker(
            id: "b4",
            name: "Fasting Insulin",
            value: 18.5,
            valueDisplay: "18.5",
            unit: "uIU/mL",
            referenceRange: "2.0 - 10.0",
            status: BiomarkerStatus.high,
            category: "Metabolic",
            clinicalInsight:
                "High fasting insulin indicates insulin resistance, which directly stimulates ovarian androgen production in PCOS.",
          ),
          LabBiomarker(
            id: "b5",
            name: "Progesterone (Mid-Luteal)",
            value: 6.2,
            valueDisplay: "6.2",
            unit: "ng/mL",
            referenceRange: "10.0 - 25.0",
            status: BiomarkerStatus.low,
            category: "Hormones",
            clinicalInsight:
                "Sub-optimal luteal phase progesterone suggests weak or anovulatory cycle, leading to heavier periods and PMS mood swings.",
          ),
        ],
        keyFindings: const [
          "LH/FSH Ratio is 2.96:1 (Classic PCOS signature).",
          "Elevated Fasting Insulin indicating mild insulin sensitivity reduction.",
          "Mildly elevated Free Testosterone & reduced luteal progesterone.",
        ],
        dietRecommendations: const [
          "Adopt a Low-Glycemic Index (GI) whole food diet to manage insulin spikes.",
          "Incorporate anti-inflammatory spearmint tea (shown to reduce bioavailable androgen levels).",
          "Prioritize high-fiber vegetables (flaxseed, broccoli, chia seeds) to metabolize excess estrogens.",
        ],
        supplementRecommendations: const [
          "Myo-Inositol & D-Chiro Inositol (40:1 ratio, 2000mg/day) for insulin sensitivity & ovulation.",
          "Omega-3 Fatty Acids (1500mg EPA/DHA) to decrease systemic inflammation.",
          "Magnesium Glycinate (300mg before bed) for hormone synthesis & sleep.",
        ],
        lifestyleRecommendations: const [
          "Perform 20-30 mins of low-impact strength training or zone 2 walking rather than intense high-cortisol HIIT.",
          "Maintain a consistent 7-8 hour sleep schedule to regulate circadian hormone release.",
        ],
        questionsForDoctor: const [
          "Should I get a pelvic ultrasound to confirm PCOS follicle appearance?",
          "Would starting Myo-Inositol or Metformin be appropriate for my insulin levels?",
          "Can we re-check mid-luteal progesterone on Day 21 of my next cycle?",
        ],
        rawExtractedText: "SAMPLE REPORT TEXT - PCOS PANEL",
        createdAt: now.subtract(const Duration(days: 2)),
      ),

      LabReport(
        id: "sample_iron_cbc",
        fileName: "Complete_Blood_Count_Iron_Profile.pdf",
        reportDate: now.subtract(const Duration(days: 5)),
        title: "CBC & Iron Deficiency Panel",
        overallScore: 72,
        overallStatus: "Low Ferritin & Hemoglobin — Iron Deficiency Anemia Pattern",
        biomarkers: const [
          LabBiomarker(
            id: "b10",
            name: "Serum Ferritin",
            value: 12.0,
            valueDisplay: "12.0",
            unit: "ng/mL",
            referenceRange: "20.0 - 200.0",
            status: BiomarkerStatus.low,
            category: "Blood & Iron",
            clinicalInsight:
                "Ferritin represents iron stores. A level of 12 ng/mL is depleted, frequently causing chronic fatigue, cold hands, and hair loss.",
          ),
          LabBiomarker(
            id: "b11",
            name: "Hemoglobin (Hb)",
            value: 10.8,
            valueDisplay: "10.8",
            unit: "g/dL",
            referenceRange: "12.0 - 15.5",
            status: BiomarkerStatus.low,
            category: "Blood & Iron",
            clinicalInsight:
                "Low hemoglobin indicates mild anemia due to heavy menstrual blood loss or insufficient iron absorption.",
          ),
          LabBiomarker(
            id: "b12",
            name: "Vitamin D3 (25-OH)",
            value: 22.4,
            valueDisplay: "22.4",
            unit: "ng/mL",
            referenceRange: "30.0 - 100.0",
            status: BiomarkerStatus.low,
            category: "Vitamins",
            clinicalInsight:
                "Sub-optimal Vitamin D impairs immune function, calcium absorption, and worsens premenstrual fatigue.",
          ),
        ],
        keyFindings: const [
          "Depleted Iron Storage (Ferritin = 12 ng/mL).",
          "Mild Anemia (Hemoglobin = 10.8 g/dL).",
          "Vitamin D insufficiency (22.4 ng/mL).",
        ],
        dietRecommendations: const [
          "Pair heme iron foods (spinach, lentils, dark poultry) with Vitamin C (citrus, peppers) to triple iron absorption.",
          "Avoid drinking black tea or coffee within 1 hour of meals as tannins block iron absorption.",
        ],
        supplementRecommendations: const [
          "Gentle Iron Bisglycinate (25mg - 50mg daily with food) for lower stomach irritation.",
          "Vitamin D3 (2000 - 4000 IU/day) with Vitamin K2 for bone and immune support.",
        ],
        lifestyleRecommendations: const [
          "Pace daily activities and avoid intense endurance cardio until hemoglobin recovers.",
          "Track menstrual blood flow intensity using the Bloom daily flow log.",
        ],
        questionsForDoctor: const [
          "Would gentle iron bisglycinate or liquid iron supplement be best for my stomach?",
          "Is a follow-up CBC & Ferritin test recommended in 8 to 12 weeks?",
        ],
        rawExtractedText: "SAMPLE REPORT TEXT - CBC & IRON",
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  static int _calculateOverallScore(List<LabBiomarker> biomarkers) {
    if (biomarkers.isEmpty) return 85;

    int totalScore = 100;
    for (var b in biomarkers) {
      if (b.status == BiomarkerStatus.critical) {
        totalScore -= 20;
      } else if (b.status == BiomarkerStatus.high || b.status == BiomarkerStatus.low) {
        totalScore -= 12;
      } else if (b.status == BiomarkerStatus.borderline) {
        totalScore -= 5;
      }
    }

    return max(35, min(98, totalScore));
  }

  static String _determineStatus(int score) {
    if (score >= 88) return "Optimal Health Profile";
    if (score >= 75) return "Good — Minor Biomarker Adjustments Needed";
    if (score >= 60) return "Attention Recommended — Key Markers Out of Range";
    return "Requires Medical Review & Consultation";
  }

  static String _determineReportTitle(
      String fileName, String text, List<LabBiomarker> biomarkers) {
    final lower = (fileName + " " + text).toLowerCase();
    if (lower.contains("pcos") || lower.contains("lh") || lower.contains("hormone")) {
      return "Hormone & Fertility Analysis Report";
    }
    if (lower.contains("cbc") || lower.contains("iron") || lower.contains("ferritin")) {
      return "Blood Count & Iron Status Report";
    }
    if (lower.contains("thyroid") || lower.contains("tsh")) {
      return "Thyroid & Metabolic Report";
    }
    if (biomarkers.isNotEmpty) {
      return "${biomarkers.first.category} Medical Report Analysis";
    }
    return "Uploaded Medical Report";
  }

  static List<String> _generateKeyFindings(List<LabBiomarker> biomarkers) {
    final abnormal = biomarkers.where((b) => b.status != BiomarkerStatus.normal).toList();
    if (abnormal.isEmpty) {
      return ["All analyzed biomarkers fall within standard reference ranges."];
    }

    return abnormal.map((b) {
      final direction = b.status == BiomarkerStatus.high
          ? "Elevated"
          : b.status == BiomarkerStatus.low
              ? "Low"
              : "Borderline";
      return "$direction ${b.name} (${b.valueDisplay} ${b.unit}). Reference range: ${b.referenceRange}.";
    }).toList();
  }

  static List<String> _generateDietRecommendations(List<LabBiomarker> biomarkers) {
    List<String> list = [];
    final hasLowIron = biomarkers.any((b) =>
        (b.name.toLowerCase().contains('ferritin') || b.name.toLowerCase().contains('hemoglobin')) &&
        b.status == BiomarkerStatus.low);
    final hasHighInsulin = biomarkers.any((b) =>
        (b.name.toLowerCase().contains('insulin') || b.name.toLowerCase().contains('glucose')) &&
        b.status == BiomarkerStatus.high);
    final hasHighAndrogens = biomarkers.any((b) =>
        (b.name.toLowerCase().contains('testosterone') || b.name.toLowerCase().contains('lh')) &&
        b.status == BiomarkerStatus.high);

    if (hasLowIron) {
      list.add("Boost Iron Intake: Consume dark leafy greens, red lentils, pumpkin seeds, and pair with Vitamin C (lemon juice, bell peppers) to triple iron absorption.");
      list.add("Avoid Tannin Interference: Refrain from drinking tea, coffee, or calcium drinks within 60 minutes of meals.");
    }
    if (hasHighInsulin || hasHighAndrogens) {
      list.add("Low Glycemic Loading: Focus on slow-digesting carbohydrates (quinoa, sweet potatoes, legumes) to smooth glucose spikes.");
      list.add("Hormone-Balancing Spearmint: Drink 2 cups of organic spearmint tea daily to help regulate bioavailable androgens.");
    }
    if (list.isEmpty) {
      list.add("Maintain a colorful, anti-inflammatory Mediterranean diet with adequate protein and healthy fats (avocados, extra virgin olive oil).");
      list.add("Stay hydrated with 2.5L of water daily to support kidney filtration and blood volume.");
    }

    return list;
  }

  static List<String> _generateSupplementRecommendations(List<LabBiomarker> biomarkers) {
    List<String> list = [];
    final hasLowVitD = biomarkers.any((b) => b.name.toLowerCase().contains('vitamin d') && b.status != BiomarkerStatus.normal);
    final hasLowIron = biomarkers.any((b) => b.name.toLowerCase().contains('ferritin') && b.status == BiomarkerStatus.low);
    final hasPCOS = biomarkers.any((b) => b.name.toLowerCase().contains('lh') && b.status == BiomarkerStatus.high);

    if (hasLowVitD) {
      list.add("Vitamin D3 + K2: Take 2000–4000 IU Vitamin D3 daily with fat-containing meals for maximum absorption and bone/immune support.");
    }
    if (hasLowIron) {
      list.add("Gentle Iron Bisglycinate: 25mg daily with food (less constipation/nausea compared to ferrous sulfate).");
    }
    if (hasPCOS) {
      list.add("Myo-Inositol & D-Chiro Inositol (40:1 ratio, 2000mg/day) to support ovarian function and insulin signaling.");
    }

    if (list.isEmpty) {
      list.add("Daily Women's Multivitamin with active Methylfolate & Vitamin B12.");
      list.add("Omega-3 Fish Oil (1000mg EPA/DHA) for cell membrane integrity.");
    }

    return list;
  }

  static List<String> _generateLifestyleRecommendations(List<LabBiomarker> biomarkers) {
    return const [
      "Prioritize Circadian Alignment: Sleep 7.5 - 8.5 hours in a dark, cool room to optimize nocturnal growth hormone and LH pulsing.",
      "Cortisol Management: Practice 10 minutes of deep diaphragmatic breathing or meditation daily to decrease adrenal stress.",
      "Tailored Movement: Align workout intensity with your cycle phase — low impact walking/yoga during follicular & luteal phases if fatigued.",
    ];
  }

  static List<String> _generateDoctorQuestions(List<LabBiomarker> biomarkers) {
    List<String> questions = [];

    for (var b in biomarkers) {
      if (b.status != BiomarkerStatus.normal) {
        questions.add("My report shows ${b.name} is ${b.valueDisplay} ${b.unit} (${b.status.name}). What root causes should we explore?");
      }
    }

    questions.add("When would you recommend repeating this lab test to monitor progress?");
    questions.add("Are there complementary diagnostic tests (e.g. pelvic ultrasound, full thyroid antibody panel) we should order?");

    return questions;
  }
}
