import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../providers/weather_provider.dart';

/// Notifications & Weather Alerts screen (Figma node 292:5335).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(weatherAlertsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
        elevation: 0,
      ),
      body: alertsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) {
          final msg = err is ApiException ? err.message : 'Unable to load alerts.';
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorRetryCard(
              message: msg,
              onRetry: () => ref.read(weatherAlertsProvider.notifier).refresh(),
            ),
          );
        },
        data: (data) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Farm weather alerts', style: textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(data.thresholdNotice, style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            if (data.alerts.isEmpty)
              SectionCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    const Icon(Icons.notifications_off_outlined, color: AppColors.textLight, size: 28),
                    const SizedBox(height: 8),
                    Text('No active weather alerts', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Active alerts appear only when live weather thresholds are crossed.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            else
              for (final alert in data.alerts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(alert.title, style: textTheme.titleMedium),
                            ),
                            StatusPill(
                              label: alert.severity.toUpperCase(),
                              backgroundColor: const Color(0xFFFFFBEB),
                              textColor: AppColors.amber,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(alert.message, style: textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => ref
                                .read(weatherAlertsProvider.notifier)
                                .dismissAlert(alert.alertKey),
                            child: const Text('Dismiss'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
