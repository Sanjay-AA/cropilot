import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../weather/models/weather_models.dart';
import '../../weather/providers/weather_provider.dart';
import '../models/farm_models.dart';
import '../providers/my_farm_provider.dart';
import '../widgets/my_farm_components.dart';

/// Farm Registration / Edit screen (Figma node 257:927).
class FarmRegistrationScreen extends ConsumerStatefulWidget {
  const FarmRegistrationScreen({super.key, this.existingFarm});

  final Farm? existingFarm;

  @override
  ConsumerState<FarmRegistrationScreen> createState() => _FarmRegistrationScreenState();
}

class _FarmRegistrationScreenState extends ConsumerState<FarmRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _areaController;
  late String _areaUnit;
  late String _farmType;

  double? _latitude;
  double? _longitude;
  bool _searchingLocation = false;
  List<LocationSuggestion> _suggestions = const [];
  String? _locationSearchError;

  bool _saving = false;
  String? _error;

  static const _units = ['acres', 'hectares'];
  static const _farmTypes = ['Mixed Crop Farm', 'Irrigated Row Crops', 'Orchard / Horticulture'];

  @override
  void initState() {
    super.initState();
    final f = widget.existingFarm;
    _nameController = TextEditingController(text: f?.name ?? '');
    _locationController = TextEditingController(text: f?.location ?? '');
    _areaController = TextEditingController(
      text: f?.totalArea != null ? f!.totalArea.toString() : '',
    );
    _areaUnit = _units.contains(f?.areaUnit) ? f!.areaUnit! : 'acres';
    _farmType = _farmTypes.contains(f?.farmType) ? f!.farmType! : _farmTypes.first;
    _latitude = f?.latitude;
    _longitude = f?.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _searchPlace() async {
    final q = _locationController.text.trim();
    if (q.length < 2) {
      setState(() => _locationSearchError = 'Type at least 2 characters to search.');
      return;
    }

    setState(() {
      _searchingLocation = true;
      _locationSearchError = null;
      _suggestions = const [];
    });

    try {
      final api = ref.read(apiClientProvider);
      final encoded = Uri.encodeQueryComponent(q);
      final rows = await api.getJsonList('/api/v1/locations/search?q=$encoded');
      final list = rows.map(LocationSuggestion.fromJson).toList();
      if (!mounted) return;
      setState(() {
        _suggestions = list;
        if (list.isEmpty) {
          _locationSearchError = 'No matching places found.';
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _locationSearchError = e.message);
    } catch (_) {
      if (mounted) setState(() => _locationSearchError = 'Could not search places.');
    } finally {
      if (mounted) setState(() => _searchingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final areaText = _areaController.text.trim();
      final totalArea = areaText.isEmpty ? null : double.tryParse(areaText);
      final notifier = ref.read(myFarmProvider.notifier);

      if (widget.existingFarm == null) {
        final created = await notifier.createFarm(
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          latitude: _latitude,
          longitude: _longitude,
          totalArea: totalArea,
          areaUnit: _areaUnit,
          farmType: _farmType,
        );
        ref.invalidate(weatherProvider);
        ref.invalidate(weatherAlertsProvider);
        if (!mounted) return;
        context.pushReplacement('/my-farm/add-plot', extra: {'farmId': created.id});
      } else {
        await notifier.updateFarm(
          widget.existingFarm!.id,
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          latitude: _latitude,
          longitude: _longitude,
          totalArea: totalArea,
          areaUnit: _areaUnit,
          farmType: _farmType,
        );
        ref.invalidate(weatherProvider);
        ref.invalidate(weatherAlertsProvider);
        if (!mounted) return;
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Failed to save farm. Please retry.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingFarm != null;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Farm' : 'Register Your Farm', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.lg),
            child: Center(child: StatusPill(label: 'Step 1 of 2')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Let's get your farm set up for smarter agricultural decisions.",
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_error != null) ...[
                ErrorRetryCard(message: _error!, onRetry: _submit),
                const SizedBox(height: AppSpacing.md),
              ],
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Farm Details', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    Text('Farm Name *', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(hintText: 'e.g., Green Valley Farm'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Farm name is required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Farm Location (search to set coordinates)', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _locationController,
                            decoration: const InputDecoration(hintText: 'e.g., Nashik or Erode'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _searchingLocation ? null : _searchPlace,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(84, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: _searchingLocation
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : const Text('Search'),
                        ),
                      ],
                    ),
                    if (_latitude != null && _longitude != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Coordinates: ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                    if (_locationSearchError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _locationSearchError!,
                        style: const TextStyle(fontSize: 11, color: AppColors.error),
                      ),
                    ],
                    if (_suggestions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.bgSoft,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(color: AppColors.borderInput),
                        ),
                        child: Column(
                          children: _suggestions
                              .map(
                                (s) => ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  title: Text(
                                    s.displayName,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                  ),
                                  onTap: () {
                                    setState(() {
                                      _locationController.text = s.displayName;
                                      _latitude = s.latitude;
                                      _longitude = s.longitude;
                                      _suggestions = const [];
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text('Farm Type', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _farmType,
                      items: _farmTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _farmType = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total Farm Area', style: textTheme.bodySmall),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _areaController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(hintText: 'e.g., 4.5'),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return null;
                                  final num = double.tryParse(v.trim());
                                  if (num == null || num <= 0) {
                                    return 'Enter a positive number';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Area Unit', style: textTheme.bodySmall),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _areaUnit,
                                items: _units
                                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _areaUnit = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                      )
                    : Text(isEdit ? 'Save Farm Changes' : 'Continue to Add Plot →'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
