import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/demo_provider.dart';
import '../theme/app_theme.dart';

/// Permanent banner rendered on every screen when Demo Mode is active.
class DemoModeBanner extends ConsumerWidget {
  const DemoModeBanner({super.key});

  static const _scenarios = [
    (id: 'dry_spell', label: 'Dry spell'),
    (id: 'rainy_week', label: 'Rainy week'),
    (id: 'normal', label: 'Normal'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoProvider);
    if (!demo.isDemo) return const SizedBox.shrink();

    return Material(
      color: const Color(0xFFFEF3C7),
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFF59E0B))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.science_outlined, size: 15, color: Color(0xFF92400E)),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'DEMO MODE. Simulated data, not real sensors',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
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
                    child: const Text(
                      'Reset demo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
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
                    child: const Text(
                      'Exit demo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _scenarios.map((s) {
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
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : const Color(0xFF78350F),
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
