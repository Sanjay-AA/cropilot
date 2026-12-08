import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../auth/demo_provider.dart';
import '../theme/app_theme.dart';

/// Permanent banner rendered on every screen when Demo Mode is active.
class DemoModeBanner extends ConsumerWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoProvider);
    if (!demo.isDemo) return const SizedBox.shrink();

    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final scenarios = [
      (id: 'dry_spell', label: l10n?.demo_scenario_dry ?? 'Dry spell'),
      (id: 'rainy_week', label: l10n?.demo_scenario_rainy ?? 'Rainy week'),
      (id: 'normal', label: l10n?.demo_scenario_normal ?? 'Normal'),
    ];

    final c = context.appColors;
    final bgColor = c.isDark ? const Color(0xFF33270B) : const Color(0xFFFEF3C7);
    final fgColor = c.isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);
    final borderColor = c.isDark ? const Color(0xFFB45309) : const Color(0xFFF59E0B);

    return Material(
      color: bgColor,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.science_outlined, size: 15, color: fgColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n?.demo_banner_text ??
                          'DEMO MODE. Simulated data, not real sensors',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: demo.isBusy
                        ? null
                        : () => ref.read(demoProvider.notifier).resetDemo(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n?.demo_reset ?? 'Reset demo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: () => ref.read(demoProvider.notifier).exitDemo(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n?.demo_exit ?? 'Exit demo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: c.error,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: scenarios.map((s) {
                    final selected = demo.scenario == s.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(s.label),
                        selected: selected,
                        onSelected: demo.isBusy
                            ? null
                            : (_) => ref.read(demoProvider.notifier).setScenario(s.id),
                        visualDensity: VisualDensity.compact,
                        selectedColor: const Color(0xFFD97706),
                        backgroundColor: c.surface,
                        labelStyle: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.white : fgColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
