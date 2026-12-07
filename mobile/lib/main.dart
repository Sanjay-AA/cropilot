import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/demo_banner.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  if (!AppConfig.hasSupabaseConfig || !AppConfig.hasApiConfig) {
    FlutterNativeSplash.remove();
    runApp(const _MissingConfigApp());
    return;
  }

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

  runApp(const ProviderScope(child: CropilotApp()));
}

class CropilotApp extends ConsumerWidget {
  const CropilotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'CROPILOT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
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
