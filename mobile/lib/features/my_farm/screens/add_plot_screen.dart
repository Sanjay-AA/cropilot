import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/backend_l10n.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/farm_models.dart';
import '../providers/my_farm_provider.dart';
import '../widgets/my_farm_components.dart';

/// Add / Edit Plot screen (Figma node 265:1242).
class AddPlotScreen extends ConsumerStatefulWidget {
  const AddPlotScreen({
    super.key,
    required this.farmId,
    this.existingPlot,
  });

  final String farmId;
  final Plot? existingPlot;

  @override
  ConsumerState<AddPlotScreen> createState() => _AddPlotScreenState();
}

class _AddPlotScreenState extends ConsumerState<AddPlotScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _sowingDateController;
  late String _selectedCrop;
  late String _growthStage;
  late String _areaUnit;

  bool _saving = false;
  String? _error;

  static const _stages = ['Seedling', 'Vegetative', 'Flowering', 'Fruiting', 'Harvesting'];
  static const _units = ['acres', 'hectares'];

  @override
  void initState() {
    super.initState();
    final p = widget.existingPlot;
    _nameController = TextEditingController(text: p?.name ?? '');
    _areaController = TextEditingController(text: p != null ? p.area.toString() : '');
    _sowingDateController = TextEditingController(text: p?.sowingDate ?? '');
    _selectedCrop = p?.crop ?? 'Tomato';
    _growthStage = _stages.contains(p?.growthStage) ? p!.growthStage : 'Flowering';
    _areaUnit = _units.contains(p?.areaUnit) ? p!.areaUnit! : 'acres';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _sowingDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      _sowingDateController.text = '${picked.year}-$mm-$dd';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final area = double.parse(_areaController.text.trim());
      final sowing = _sowingDateController.text.trim();
      final notifier = ref.read(myFarmProvider.notifier);

      if (widget.existingPlot == null) {
        await notifier.createPlot(
          farmId: widget.farmId,
          name: _nameController.text.trim(),
          crop: _selectedCrop,
          area: area,
          areaUnit: _areaUnit,
          growthStage: _growthStage,
          sowingDate: sowing.isEmpty ? null : sowing,
        );
      } else {
        await notifier.updatePlot(
          widget.existingPlot!.id,
          name: _nameController.text.trim(),
          crop: _selectedCrop,
          area: area,
          areaUnit: _areaUnit,
          growthStage: _growthStage,
          sowingDate: sowing.isEmpty ? null : sowing,
        );
      }
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save plot. Please retry.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;
    final isEdit = widget.existingPlot != null;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit
              ? (l10n?.add_plot_edit_title ?? 'Edit Plot')
              : (l10n?.add_plot_new_title ?? 'Add New Plot'),
          style: textTheme.titleLarge,
        ),
        backgroundColor: c.bgApp,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: StatusPill(label: l10n?.add_plot_step ?? 'Step 2 of 2'),
            ),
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
                'Divide your farm into plots to manage individual crops and field conditions.',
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
                    Text(l10n?.add_plot_details ?? 'Plot Details', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n?.add_plot_name_label ?? 'Plot Name *', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: l10n?.add_plot_name_hint ?? 'e.g., North Field / Zone A',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Plot name is required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n?.add_plot_area_label ?? 'Plot Area *', style: textTheme.bodySmall),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _areaController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  hintText: l10n?.add_plot_area_hint ?? 'e.g., 2.0',
                                ),
                                validator: (v) {
                                  final num = double.tryParse((v ?? '').trim());
                                  if (num == null || num <= 0) {
                                    return l10n?.add_plot_area_invalid ?? 'Enter valid area';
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
                              Text(l10n?.add_plot_unit_label ?? 'Area Unit *', style: textTheme.bodySmall),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _areaUnit,
                                isExpanded: true,
                                items: _units
                                    .map(
                                      (u) => DropdownMenuItem(
                                        value: u,
                                        child: Text(BackendL10n.areaUnit(context, u, 2)),
                                      ),
                                    )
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
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n?.add_plot_growing_label ?? 'What are you growing?',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Choose the primary crop cultivated in this plot.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CropPickerGrid(
                      selectedCrop: _selectedCrop,
                      onSelect: (crop) => setState(() => _selectedCrop = crop),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n?.add_plot_crop_details ?? 'Crop Details',
                            style: textTheme.titleMedium,
                          ),
                        ),
                        StatusPill(label: BackendL10n.cropName(context, _selectedCrop)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n?.add_plot_stage_label ?? 'Growth Stage *', style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _growthStage,
                      isExpanded: true,
                      items: _stages
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(BackendL10n.growthStage(context, s)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _growthStage = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n?.add_plot_sowing_label ?? 'Sowing Date (YYYY-MM-DD)',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _sowingDateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        hintText: l10n?.add_plot_sowing_hint ?? 'Select sowing date',
                        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                      ),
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
                    : Text(
                        isEdit
                            ? (l10n?.add_plot_save_btn ?? 'Save Plot Changes')
                            : (l10n?.add_plot_create_btn ?? 'Save & Create Plot'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
