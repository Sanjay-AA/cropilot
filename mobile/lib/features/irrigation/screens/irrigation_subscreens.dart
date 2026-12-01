import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/irrigation_models.dart';
import '../providers/irrigation_provider.dart';

/// 1. Irrigation Schedule (reminders stored in Supabase; local notifications later).
class IrrigationScheduleScreen extends ConsumerStatefulWidget {
  const IrrigationScheduleScreen({super.key, required this.farmId});

  final String farmId;

  @override
  ConsumerState<IrrigationScheduleScreen> createState() => _IrrigationScheduleScreenState();
}

class _IrrigationScheduleScreenState extends ConsumerState<IrrigationScheduleScreen> {
  bool _loading = true;
  String? _error;
  List<IrrigationReminderModel> _reminders = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref
          .read(apiClientProvider)
          .getJsonList('/api/v1/irrigation/reminders?farm_id=${widget.farmId}');
      if (!mounted) return;
      setState(() {
        _reminders = rows.map(IrrigationReminderModel.fromJson).toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to load reminders.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addReminder() async {
    final titleCtrl = TextEditingController(text: 'Morning Irrigation');
    final timeCtrl = TextEditingController(text: '06:30');
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time (HH:MM)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (created != true) return;
    await ref.read(apiClientProvider).postJson('/api/v1/irrigation/reminders', {
      'farm_id': widget.farmId,
      'title': titleCtrl.text.trim(),
      'scheduled_time': timeCtrl.text.trim(),
      'days_of_week': 'Daily',
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Irrigation Schedule')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addReminder,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ErrorRetryCard(message: _error!, onRetry: _load),
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Text(
                      'Saved in Supabase. Local device notifications will be added in a later update.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_reminders.isEmpty)
                      const SectionCard(
                        child: Text('No irrigation reminders yet. Tap + to create one.'),
                      )
                    else
                      for (final r in _reminders)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      Text('${r.scheduledTime} · ${r.daysOfWeek}',
                                          style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  onPressed: () async {
                                    await ref
                                        .read(apiClientProvider)
                                        .delete('/api/v1/irrigation/reminders/${r.id}');
                                    await _load();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
    );
  }
}

/// 2. Zone Control (plots as zones + logs; no fake hardware switches).
class ZoneControlScreen extends StatelessWidget {
  const ZoneControlScreen({super.key, required this.overview});

  final IrrigationOverview overview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zone Control')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const SectionCard(
            backgroundColor: Color(0xFFFFFBEB),
            borderColor: Color(0xFFFDE68A),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.amber, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Valve control needs hardware, coming later.',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.amber),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (overview.plots.isEmpty)
            const SectionCard(child: Text('No plots registered for this farm yet.'))
          else
            for (final p in overview.plots)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.name} · ${p.crop}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${p.area} ${p.areaUnit ?? 'acres'} · ${p.growthStage}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// 3. Water Usage (computed strictly from farmer-entered logs).
class WaterUsageScreen extends ConsumerStatefulWidget {
  const WaterUsageScreen({super.key, required this.overview});

  final IrrigationOverview overview;

  @override
  ConsumerState<WaterUsageScreen> createState() => _WaterUsageScreenState();
}

class _WaterUsageScreenState extends ConsumerState<WaterUsageScreen> {
  bool _loading = true;
  String? _error;
  List<IrrigationLogItem> _logs = const [];
  IrrigationLogSummary _summary = const IrrigationLogSummary(hasLogs: false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final farmId = widget.overview.farm?.id;
    if (farmId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final json = await ref.read(apiClientProvider).getJson('/api/v1/irrigation/logs?farm_id=$farmId');
      final rawLogs = json['logs'];
      final summaryRaw = json['summary'];
      if (!mounted) return;
      setState(() {
        _logs = rawLogs is List
            ? rawLogs.whereType<Map<String, dynamic>>().map(IrrigationLogItem.fromJson).toList()
            : const [];
        _summary = summaryRaw is Map<String, dynamic>
            ? IrrigationLogSummary.fromJson(summaryRaw)
            : const IrrigationLogSummary(hasLogs: false);
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to load water usage logs.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water Usage')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ErrorRetryCard(message: _error!, onRetry: _load),
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    SectionCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Today (Your Log)', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                Text(
                                  _summary.waterTodayLitres != null
                                      ? '${_summary.waterTodayLitres!.toStringAsFixed(0)} L'
                                      : 'No irrigation logged',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Last 7 Days (Your Log)', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                Text(
                                  _summary.waterWeekLitres != null
                                      ? '${_summary.waterWeekLitres!.toStringAsFixed(0)} L'
                                      : 'No irrigation logged',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_logs.isEmpty)
                      const SectionCard(child: Text('No irrigation logged yet.'))
                    else
                      for (final log in _logs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SectionCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${log.litres != null ? '${log.litres!.toStringAsFixed(0)} L' : '-- L'} · ${log.method ?? 'manual'}',
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      Text(log.irrigatedAt, style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  onPressed: () async {
                                    await ref.read(irrigationOverviewProvider.notifier).deleteLog(log.id);
                                    await _load();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
    );
  }
}

/// 4. Irrigation Settings (soil type, method, optional flow rate).
class IrrigationSettingsScreen extends ConsumerStatefulWidget {
  const IrrigationSettingsScreen({super.key, required this.overview});

  final IrrigationOverview overview;

  @override
  ConsumerState<IrrigationSettingsScreen> createState() => _IrrigationSettingsScreenState();
}

class _IrrigationSettingsScreenState extends ConsumerState<IrrigationSettingsScreen> {
  String _soilType = 'loam';
  String _method = 'drip';
  final _flowCtrl = TextEditingController();
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final farmId = widget.overview.farm?.id;
    if (farmId == null) return;
    try {
      final rows = await ref
          .read(apiClientProvider)
          .getJsonList('/api/v1/irrigation/settings?farm_id=$farmId');
      if (rows.isNotEmpty && mounted) {
        final s = IrrigationSettingsModel.fromJson(rows.first);
        setState(() {
          _soilType = s.soilType;
          _method = s.irrigationMethod;
          if (s.flowRateLpm != null) _flowCtrl.text = s.flowRateLpm.toString();
        });
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    final farmId = widget.overview.farm?.id;
    if (farmId == null) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final flow = double.tryParse(_flowCtrl.text.trim());
      await ref.read(apiClientProvider).putJson('/api/v1/irrigation/settings', {
        'farm_id': farmId,
        'soil_type': _soilType,
        'irrigation_method': _method,
        if (flow != null && flow > 0) 'flow_rate_lpm': flow,
      });
      await ref.read(irrigationOverviewProvider.notifier).refresh();
      if (mounted) setState(() => _message = 'Settings saved.');
    } on ApiException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Irrigation Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _soilType,
                  decoration: const InputDecoration(labelText: 'Soil Type'),
                  items: const ['sand', 'loam', 'clay']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _soilType = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration: const InputDecoration(labelText: 'Irrigation Method'),
                  items: const ['drip', 'sprinkler', 'flood', 'none']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _method = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _flowCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Flow Rate (litres per minute, optional)',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Flow rate is used only to convert logged minutes to litres.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                if (_message != null) ...[
                  Text(_message!, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                ],
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save Settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
