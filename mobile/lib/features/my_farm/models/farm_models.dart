import '../../../core/network/api_client.dart';

class Farm {
  const Farm({
    required this.id,
    required this.name,
    this.userId,
    this.location,
    this.latitude,
    this.longitude,
    this.totalArea,
    this.areaUnit,
    this.farmType,
  });

  final String id;
  final String? userId;
  final String name;
  final String? location;
  final double? latitude;
  final double? longitude;
  final double? totalArea;
  final String? areaUnit;
  final String? farmType;

  bool get hasCoordinates => latitude != null && longitude != null;

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: asNullableString(json['id']) ?? '',
      userId: asNullableString(json['user_id']),
      name: asNullableString(json['name']) ?? 'Unnamed Farm',
      location: asNullableString(json['location']),
      latitude: asNullableDouble(json['latitude']),
      longitude: asNullableDouble(json['longitude']),
      totalArea: asNullableDouble(json['total_area']),
      areaUnit: asNullableString(json['area_unit']),
      farmType: asNullableString(json['farm_type']),
    );
  }
}

class Plot {
  const Plot({
    required this.id,
    required this.farmId,
    required this.name,
    required this.crop,
    required this.area,
    required this.growthStage,
    this.userId,
    this.areaUnit,
    this.sowingDate,
  });

  final String id;
  final String? userId;
  final String farmId;
  final String name;
  final String crop;
  final double area;
  final String? areaUnit;
  final String growthStage;
  final String? sowingDate;

  factory Plot.fromJson(Map<String, dynamic> json) {
    return Plot(
      id: asNullableString(json['id']) ?? '',
      userId: asNullableString(json['user_id']),
      farmId: asNullableString(json['farm_id']) ?? '',
      name: asNullableString(json['name']) ?? 'Unnamed Plot',
      crop: asNullableString(json['crop']) ?? 'Other',
      area: asNullableDouble(json['area']) ?? 0,
      areaUnit: asNullableString(json['area_unit']),
      growthStage: asNullableString(json['growth_stage']) ?? 'Unknown',
      sowingDate: asNullableString(json['sowing_date']),
    );
  }
}
