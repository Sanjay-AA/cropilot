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

class ScanResult {
  const ScanResult({
    required this.id,
    required this.crop,
    this.imagePath,
    this.imageUrl,
    this.isPlantLeaf,
    this.imageQuality,
    this.visibleSymptoms = const [],
    this.possibleIssues = const [],
    this.generalCareTips = const [],
    this.seeExpert = false,
    this.seeExpertReason,
    this.sourceLabel,
    this.disclaimer = 'AI-suggested, not a confirmed diagnosis',
    this.createdAt,
  });

  final String id;
  final String crop;
  final String? imagePath;
  final String? imageUrl;
  final bool? isPlantLeaf;
  final String? imageQuality;
  final List<String> visibleSymptoms;
  final List<String> possibleIssues;
  final List<String> generalCareTips;
  final bool seeExpert;
  final String? seeExpertReason;
  final String? sourceLabel;
  final String disclaimer;
  final String? createdAt;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      id: asNullableString(json['id']) ?? '',
      crop: asNullableString(json['crop']) ?? 'General',
      imagePath: asNullableString(json['image_path']),
      imageUrl: asNullableString(json['image_url']),
      isPlantLeaf: asNullableBool(json['is_plant_leaf']),
      imageQuality: asNullableString(json['image_quality']),
      visibleSymptoms: asStringList(json['visible_symptoms']),
      possibleIssues: asStringList(json['possible_issues']),
      generalCareTips: asStringList(json['general_care_tips']),
      seeExpert: asNullableBool(json['see_expert']) ?? false,
      seeExpertReason: asNullableString(json['see_expert_reason']),
      sourceLabel: asNullableString(json['source_label']),
      disclaimer:
          asNullableString(json['disclaimer']) ?? 'AI-suggested, not a confirmed diagnosis',
      createdAt: asNullableString(json['created_at']),
    );
  }
}
