import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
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
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    super.dispose();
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
          totalArea: totalArea,
          areaUnit: _areaUnit,
          farmType: _farmType,
        );
        if (!mounted) return;
        context.pushReplacement('/my-farm/add-plot', extra: {'farmId': created.id});
      } else {
        await notifier.updateFarm(
          widget.existingFarm!.id,
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          totalArea: totalArea,
          areaUnit: _areaUnit,
          farmType: _farmType,
        );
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
                    Text('Location', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(hintText: 'e.g., Nashik, Maharashtra'),
                    ),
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
