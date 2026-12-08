import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../network/api_client.dart';
import '../preferences/app_preferences_provider.dart';
import 'demo_provider.dart';

/// Exposes the Supabase client once `Supabase.initialize` has run in `main()`.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Emits whenever the user signs in, signs out, or refreshes their session.
final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

/// Shared API client configured with `--dart-define=API_BASE_URL`
/// and the current Supabase access token.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ApiClient(
    baseUrl: AppConfig.normalizedApiBaseUrl,
    getAccessToken: () {
      final demo = ref.read(demoProvider);
      return demo.isDemo ? demo.accessToken : client.auth.currentSession?.accessToken;
    },
    getLanguageCode: () => ref.read(appPreferencesProvider).languageCode,
  );
});

/// Notifier used by GoRouter's `refreshListenable` so redirects run
/// immediately when Supabase auth state changes.
class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(SupabaseClient client) {
    _subscription = client.auth.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
