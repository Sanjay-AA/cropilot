import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../crop_doctor/screens/crop_doctor_screen.dart';
import '../farmbrain/providers/farmbrain_provider.dart';
import '../farmbrain/screens/farmbrain_screen.dart';
import '../my_farm/screens/my_farm_overview_screen.dart';
import '../weather/screens/home_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  /// Defaults to Home (index 0) for Phase 6.
  final int initialIndex;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(shellTabIndexProvider.notifier).setTab(widget.initialIndex);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final currentIndex = ref.watch(shellTabIndexProvider);
    final pages = <Widget>[
      HomeScreen(onSwitchTab: (index) => ref.read(shellTabIndexProvider.notifier).setTab(index)),
      const CropDoctorScreen(),
      const FarmBrainScreen(),
      const MyFarmOverviewScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => ref.read(shellTabIndexProvider.notifier).setTab(index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: c.surface,
          elevation: 0,
          selectedItemColor: c.primary,
          unselectedItemColor: c.textMuted,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: l10n?.navHome ?? 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.document_scanner_outlined),
              activeIcon: const Icon(Icons.document_scanner_rounded),
              label: l10n?.navCropDoctor ?? 'Crop Doctor',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.auto_awesome_outlined),
              activeIcon: const Icon(Icons.auto_awesome_rounded),
              label: l10n?.navFarmBrain ?? 'FarmBrain',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.agriculture_outlined),
              activeIcon: const Icon(Icons.agriculture_rounded),
              label: l10n?.navMyFarm ?? 'My Farm',
            ),
          ],
        ),
      ),
    );
  }
}
