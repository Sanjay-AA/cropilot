import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/preferences/app_preferences_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Full-screen first-launch language picker shown before login.
class LanguagePickerScreen extends ConsumerStatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  ConsumerState<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends ConsumerState<LanguagePickerScreen> {
  late String _selectedCode;

  static const _options = [
    (code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    (code: 'en', nativeName: 'English', englishName: 'English'),
    (code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCode = ref.read(appPreferencesProvider).languageCode;
  }

  Future<void> _onContinue() async {
    await ref.read(appPreferencesProvider.notifier).setLanguage(_selectedCode, markSelected: true);
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.primaryTint,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.primaryBorder),
                  ),
                  child: Icon(Icons.translate_rounded, color: c.primary, size: 30),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.languagePickerTitle,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _options.map((opt) {
                        final selected = _selectedCode == opt.code;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: InkWell(
                            onTap: () {
                              setState(() => _selectedCode = opt.code);
                              ref
                                  .read(appPreferencesProvider.notifier)
                                  .setLanguage(opt.code, markSelected: false);
                            },
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.lg,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? c.primaryTint : c.surface,
                                borderRadius: BorderRadius.circular(AppRadii.xl),
                                border: Border.all(
                                  color: selected ? c.primary : c.borderInput,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          opt.nativeName,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            height: 1.4,
                                            color: selected ? c.primaryDark : c.textPrimary,
                                          ),
                                        ),
                                        if (opt.nativeName != opt.englishName)
                                          Text(
                                            opt.englishName,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: c.textMuted,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: selected ? c.primary : c.textLight,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              Text(
                l10n.languagePickerSubtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: _onContinue,
                child: Text(l10n.continueBtn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
