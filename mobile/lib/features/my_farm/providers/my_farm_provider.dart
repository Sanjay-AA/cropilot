import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../models/farm_models.dart';

class MyFarmState {
  const MyFarmState({
    required this.farms,
    required this.plots,
  });

  final List<Farm> farms;
  final List<Plot> plots;

  Farm? get primaryFarm => farms.isNotEmpty ? farms.first : null;
}

class MyFarmNotifier extends AsyncNotifier<MyFarmState> {
  @override
  Future<MyFarmState> build() async {
    return _load();
  }

  Future<MyFarmState> _load() async {
    final api = ref.read(apiClientProvider);
    final farmRows = await api.getJsonList('/farms');
    final farms = farmRows.map(Farm.fromJson).where((f) => f.id.isNotEmpty).toList();

    if (farms.isEmpty) {
      return const MyFarmState(farms: [], plots: []);
    }

    final plotRows = await api.getJsonList('/plots?farm_id=${farms.first.id}');
    final plots = plotRows.map(Plot.fromJson).where((p) => p.id.isNotEmpty).toList();
    return MyFarmState(farms: farms, plots: plots);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<Farm> createFarm({
    required String name,
    String? location,
    double? latitude,
    double? longitude,
    double? totalArea,
    String areaUnit = 'acres',
    String? farmType,
  }) async {
    final api = ref.read(apiClientProvider);
    final json = await api.postJson('/farms', {
      'name': name,
      if (location != null && location.isNotEmpty) 'location': location,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (totalArea != null) 'total_area': totalArea,
      'area_unit': areaUnit,
      if (farmType != null && farmType.isNotEmpty) 'farm_type': farmType,
    });
    final farm = Farm.fromJson(json);
    await refresh();
    return farm;
  }

  Future<Farm> updateFarm(
    String farmId, {
    String? name,
    String? location,
    double? latitude,
    double? longitude,
    double? totalArea,
    String? areaUnit,
    String? farmType,
  }) async {
    final api = ref.read(apiClientProvider);
    final json = await api.patchJson('/farms/$farmId', {
      if (name != null) 'name': name,
      if (location != null) 'location': location,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (totalArea != null) 'total_area': totalArea,
      if (areaUnit != null) 'area_unit': areaUnit,
      if (farmType != null) 'farm_type': farmType,
    });
    final farm = Farm.fromJson(json);
    await refresh();
    return farm;
  }

  Future<void> deleteFarm(String farmId) async {
    final api = ref.read(apiClientProvider);
    await api.delete('/farms/$farmId');
    await refresh();
  }

  Future<Plot> createPlot({
    required String farmId,
    required String name,
    required String crop,
    required double area,
    String areaUnit = 'acres',
    required String growthStage,
    String? sowingDate,
  }) async {
    final api = ref.read(apiClientProvider);
    final json = await api.postJson('/plots', {
      'farm_id': farmId,
      'name': name,
      'crop': crop,
      'area': area,
      'area_unit': areaUnit,
      'growth_stage': growthStage,
      if (sowingDate != null && sowingDate.isNotEmpty) 'sowing_date': sowingDate,
    });
    final plot = Plot.fromJson(json);
    await refresh();
    return plot;
  }

  Future<Plot> updatePlot(
    String plotId, {
    String? name,
    String? crop,
    double? area,
    String? areaUnit,
    String? growthStage,
    String? sowingDate,
  }) async {
    final api = ref.read(apiClientProvider);
    final json = await api.patchJson('/plots/$plotId', {
      if (name != null) 'name': name,
      if (crop != null) 'crop': crop,
      if (area != null) 'area': area,
      if (areaUnit != null) 'area_unit': areaUnit,
      if (growthStage != null) 'growth_stage': growthStage,
      if (sowingDate != null && sowingDate.isNotEmpty) 'sowing_date': sowingDate,
    });
    final plot = Plot.fromJson(json);
    await refresh();
    return plot;
  }

  Future<void> deletePlot(String plotId) async {
    final api = ref.read(apiClientProvider);
    await api.delete('/plots/$plotId');
    await refresh();
  }
}

final myFarmProvider = AsyncNotifierProvider<MyFarmNotifier, MyFarmState>(
  MyFarmNotifier.new,
);
