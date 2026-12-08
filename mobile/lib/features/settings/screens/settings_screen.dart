import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/auth/demo_provider.dart';
import '../../../core/preferences/app_preferences_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../my_farm/widgets/my_farm_components.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _appVersion = '1.0.0+1';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final prefsNotifier = ref.read(appPreferencesProvider.notifier);
    final demo = ref.watch(demoProvider);
    final supabase = ref.watch(supabaseClientProvider);
    final email = supabase.auth.currentUser?.email;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // 1. Language
          _SectionHeader(title: l10n.settingsLanguageSection),
          SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: RadioGroup<String>(
              groupValue: prefs.languageCode,
              onChanged: (val) {
                if (val != null) prefsNotifier.setLanguage(val);
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    value: 'ta',
                    title: Text('தமிழ்'),
                    subtitle: Text('Tamil'),
                  ),
                  Divider(height: 1),
                  RadioListTile<String>(
                    value: 'en',
                    title: Text('English'),
                  ),
                  Divider(height: 1),
                  RadioListTile<String>(
                    value: 'hi',
                    title: Text('हिन्दी'),
                    subtitle: Text('Hindi'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Appearance
          _SectionHeader(title: l10n.settingsAppearanceSection),
          SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: RadioGroup<ThemeMode>(
              groupValue: prefs.themeMode,
              onChanged: (val) {
                if (val != null) prefsNotifier.setThemeMode(val);
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.themeSystem),
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.themeLight),
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.themeDark),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 3. Voice
          _SectionHeader(title: l10n.settingsVoiceSection),
          SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  value: prefs.readRepliesAloud,
                  onChanged: prefsNotifier.setReadRepliesAloud,
                  title: Text(l10n.settingsReadRepliesAloud),
                  subtitle: Text(l10n.settingsReadRepliesSubtitle),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.settingsVoiceLanguage),
                  subtitle: Text(
                    prefs.voiceLanguageOverride == null
                        ? l10n.settingsVoiceFollowApp
                        : _labelForCode(prefs.voiceLanguageOverride!),
                  ),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 145),
                    child: DropdownButton<String?>(
                      value: prefs.voiceLanguageOverride,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            l10n.settingsVoiceFollowApp,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const DropdownMenuItem<String?>(value: 'ta', child: Text('தமிழ்')),
                        const DropdownMenuItem<String?>(value: 'en', child: Text('English')),
                        const DropdownMenuItem<String?>(value: 'hi', child: Text('हिन्दी')),
                      ],
                      onChanged: prefsNotifier.setVoiceLanguageOverride,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 4. Notifications (links to existing Weather Alerts screen)
          _SectionHeader(title: l10n.settingsNotificationsSection),
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.notifications_outlined, color: c.primary),
              title: Text(l10n.settingsWeatherAlerts),
              subtitle: Text(l10n.settingsWeatherAlertsSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/notifications'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 5. About
          _SectionHeader(title: l10n.settingsAboutSection),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: c.primary),
                  title: Text(l10n.settingsAppVersion),
                  trailing: Text(
                    _appVersion,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined, color: c.primary),
                  title: Text(l10n.settingsPrivacyPolicy),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.settingsPrivacyPlaceholder)),
                    );
                  },
                ),
                if (demo.isDemo) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.science_outlined, color: c.amber),
                    title: Text(l10n.settingsExitDemo),
                    onTap: () {
                      ref.read(demoProvider.notifier).exitDemo();
                      context.go('/login');
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 6. Account
          _SectionHeader(title: l10n.settingsAccountSection),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline_rounded, color: c.primary),
                  title: Text(l10n.settingsSignedInAs),
                  subtitle: Text(
                    demo.isDemo
                        ? l10n.settingsDemoAccount
                        : (email ?? '—'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout_rounded, color: c.error),
                  title: Text(
                    l10n.settingsLogOut,
                    style: TextStyle(color: c.error, fontWeight: FontWeight.w600),
                  ),
                  onTap: () async {
                    if (demo.isDemo) {
                      ref.read(demoProvider.notifier).exitDemo();
                    } else {
                      await supabase.auth.signOut();
                    }
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
              ],
            ),
          ),

          // 7. Debug-only pseudo-language toggle
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(title: l10n.settingsDebugSection),
            SectionCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                key: const Key('pseudo_language_switch'),
                value: prefs.pseudoLanguageEnabled,
                onChanged: prefsNotifier.setPseudoLanguageEnabled,
                title: Text(l10n.settingsPseudoLanguage),
                subtitle: Text(l10n.settingsPseudoLanguageSubtitle),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  static String _labelForCode(String code) {
    switch (code) {
      case 'ta':
        return 'தமிழ்';
      case 'hi':
        return 'हिन्दी';
      default:
        return 'English';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.xs),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
