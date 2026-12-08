import '../../../core/network/api_client.dart';

bool? asNullableBool(Object? value) {
  if (value is bool) return value;
  return null;
}

List<String> asStringList(Object? value) {
  if (value is List) {
    return value.whereType<String>().where((s) => s.trim().isNotEmpty).toList();
  }
  return const [];
}

class TreatmentGuideline {
  const TreatmentGuideline({
    required this.id,
    required this.crop,
    required this.issueKey,
    required this.issueName,
    required this.category,
    required this.productOrMethod,
    this.activeIngredient,
    required this.usageAmountText,
    required this.applicationFrequency,
    this.maxApplications,
    this.preHarvestIntervalDays,
    required this.safetyNotes,
    required this.sourceName,
    required this.sourceUrl,
    this.sourceYear,
    this.reviewStatus = 'pending_expert_review',
    this.translationStatus = 'english',
  });

  final String id;
  final String crop;
  final String issueKey;
  final String issueName;
  final String category;
  final String productOrMethod;
  final String? activeIngredient;
  final String usageAmountText;
  final String applicationFrequency;
  final int? maxApplications;
  final int? preHarvestIntervalDays;
  final String safetyNotes;
  final String sourceName;
  final String sourceUrl;
  final int? sourceYear;
  final String reviewStatus;
  final String translationStatus;

  factory TreatmentGuideline.fromJson(Map<String, dynamic> json) {
    final maxApps = json['max_applications'];
    final phi = json['pre_harvest_interval_days'];
    final year = json['source_year'];
    return TreatmentGuideline(
      id: asNullableString(json['id']) ?? '',
      crop: asNullableString(json['crop']) ?? '',
      issueKey: asNullableString(json['issue_key']) ?? '',
      issueName: asNullableString(json['issue_name']) ?? '',
      category: asNullableString(json['category']) ?? 'natural',
      productOrMethod: asNullableString(json['product_or_method']) ?? '',
      activeIngredient: asNullableString(json['active_ingredient']),
      usageAmountText: asNullableString(json['usage_amount_text']) ?? '',
      applicationFrequency: asNullableString(json['application_frequency']) ?? '',
      maxApplications: maxApps is num ? maxApps.toInt() : null,
      preHarvestIntervalDays: phi is num ? phi.toInt() : null,
      safetyNotes: asNullableString(json['safety_notes']) ?? '',
      sourceName: asNullableString(json['source_name']) ?? '',
      sourceUrl: asNullableString(json['source_url']) ?? '',
      sourceYear: year is num ? year.toInt() : null,
      reviewStatus: asNullableString(json['review_status']) ?? 'pending_expert_review',
      translationStatus: asNullableString(json['translation_status']) ?? 'english',
    );
  }
}

class TreatmentOptionsGrouped {
  const TreatmentOptionsGrouped({
    this.natural = const [],
    this.nutrient = const [],
    this.chemical = const [],
  });

  final List<TreatmentGuideline> natural;
  final List<TreatmentGuideline> nutrient;
  final List<TreatmentGuideline> chemical;

  factory TreatmentOptionsGrouped.fromJson(Map<String, dynamic> json) {
    List<TreatmentGuideline> parseList(Object? raw) {
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(TreatmentGuideline.fromJson)
            .toList();
      }
      return const [];
    }

    return TreatmentOptionsGrouped(
      natural: parseList(json['natural']),
      nutrient: parseList(json['nutrient']),
      chemical: parseList(json['chemical']),
    );
  }
}

class ScanResult {
  const ScanResult({
    required this.id,
    required this.crop,
    this.imagePath,
    this.imageUrl,
    this.isPlantLeaf,
    this.imageQuality,
    this.visibleSymptoms = const [],
    this.issueKeys = const [],
    this.possibleIssues = const [],
    this.generalCareTips = const [],
    this.seeExpert = false,
    this.seeExpertReason,
    this.sourceLabel,
    this.disclaimer = 'AI-suggested, not a confirmed diagnosis',
    this.treatmentOptions = const TreatmentOptionsGrouped(),
    this.hasPendingReview = false,
    this.treatmentMessage,
    this.generalCareFallback = const [],
    this.safetyBox = const [],
    this.createdAt,
  });

  final String id;
  final String crop;
  final String? imagePath;
  final String? imageUrl;
  final bool? isPlantLeaf;
  final String? imageQuality;
  final List<String> visibleSymptoms;
  final List<String> issueKeys;
  final List<String> possibleIssues;
  final List<String> generalCareTips;
  final bool seeExpert;
  final String? seeExpertReason;
  final String? sourceLabel;
  final String disclaimer;
  final TreatmentOptionsGrouped treatmentOptions;
  final bool hasPendingReview;
  final String? treatmentMessage;
  final List<String> generalCareFallback;
  final List<String> safetyBox;
  final String? createdAt;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final optsRaw = json['treatment_options'];
    return ScanResult(
      id: asNullableString(json['id']) ?? '',
      crop: asNullableString(json['crop']) ?? 'General',
      imagePath: asNullableString(json['image_path']),
      imageUrl: asNullableString(json['image_url']),
      isPlantLeaf: asNullableBool(json['is_plant_leaf']),
      imageQuality: asNullableString(json['image_quality']),
      visibleSymptoms: asStringList(json['visible_symptoms']),
      issueKeys: asStringList(json['issue_keys']),
      possibleIssues: asStringList(json['possible_issues']),
      generalCareTips: asStringList(json['general_care_tips']),
      seeExpert: asNullableBool(json['see_expert']) ?? false,
      seeExpertReason: asNullableString(json['see_expert_reason']),
      sourceLabel: asNullableString(json['source_label']),
      disclaimer:
          asNullableString(json['disclaimer']) ?? 'AI-suggested, not a confirmed diagnosis',
      treatmentOptions: optsRaw is Map<String, dynamic>
          ? TreatmentOptionsGrouped.fromJson(optsRaw)
          : const TreatmentOptionsGrouped(),
      hasPendingReview: asNullableBool(json['has_pending_review']) ?? false,
      treatmentMessage: asNullableString(json['treatment_message']),
      generalCareFallback: asStringList(json['general_care_fallback']),
      safetyBox: asStringList(json['safety_box']),
      createdAt: asNullableString(json['created_at']),
    );
  }
}
