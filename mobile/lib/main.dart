import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/l10n/pseudo_localizations.dart';
import 'core/preferences/app_preferences_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/demo_banner.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  if (!AppConfig.hasSupabaseConfig || !AppConfig.hasApiConfig) {
    FlutterNativeSplash.remove();
    runApp(const _MissingConfigApp());
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final supabaseUrl = AppConfig.normalizedSupabaseUrl;
  if (kDebugMode) {
    debugPrint('SUPABASE_URL=$supabaseUrl');
  }

  // Supabase Flutter persists the user's session automatically across restarts.
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey.trim(),
  );
  FlutterNativeSplash.remove();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const CropilotApp(),
    ),
  );
}

class CropilotApp extends ConsumerStatefulWidget {
  const CropilotApp({super.key});

  @override
  ConsumerState<CropilotApp> createState() => _CropilotAppState();
}

class _CropilotAppState extends ConsumerState<CropilotApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appPreferencesProvider.notifier).syncFromProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final locale = prefs.locale;
    final usePseudo = kDebugMode && prefs.pseudoLanguageEnabled;

    return MaterialApp.router(
      key: ValueKey('cropilot_${locale.languageCode}_$usePseudo'),
      title: 'CROPILOT',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        if (usePseudo) PseudoAppLocalizations.delegate else AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightFor(locale),
      darkTheme: AppTheme.darkFor(locale),
      themeMode: prefs.themeMode,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          const DemoModeBanner(),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Text(
              'Missing configuration. Run Flutter with:\n'
              '--dart-define=SUPABASE_URL=...\n'
              '--dart-define=SUPABASE_ANON_KEY=...\n'
              '--dart-define=API_BASE_URL=...',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
