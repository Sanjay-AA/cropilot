import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';

/// Defensive model for `GET /me` response.
class MeResult {
  const MeResult({
    required this.userId,
    this.email,
    this.role,
  });

  final String? userId;
  final String? email;
  final String? role;

  bool get isEmpty => userId == null || userId!.isEmpty;

  factory MeResult.fromJson(Map<String, dynamic> json) {
    return MeResult(
      userId: asNullableString(json['user_id']),
      email: asNullableString(json['email']),
      role: asNullableString(json['role']),
    );
  }
}

/// Temporary Phase 2 verification screen that calls `GET /me` on the deployed
/// Render backend using the Supabase access token.
class AuthVerifyHomeScreen extends ConsumerStatefulWidget {
  const AuthVerifyHomeScreen({super.key});

  @override
  ConsumerState<AuthVerifyHomeScreen> createState() => _AuthVerifyHomeScreenState();
}

class _AuthVerifyHomeScreenState extends ConsumerState<AuthVerifyHomeScreen> {
  bool _loading = true;
  MeResult? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchMe();
  }

  Future<void> _fetchMe() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final json = await api.getJson('/me');
      if (!mounted) return;
      setState(() {
        _data = MeResult.fromJson(json);
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '${e.message} (${e.code})';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unexpected error while calling /me.';
        _loading = false;
      });
    }
  }

  Future<void> _signOut() async {
    await ref.read(supabaseClientProvider).auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('CROPILOT · Connection Check', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _signOut,
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Backend GET /me Verification', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'API: ${AppConfig.hasApiConfig ? AppConfig.normalizedApiBaseUrl : 'Not set'}',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildStateBody(textTheme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateBody(TextTheme textTheme) {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.errorTint,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Text(
              _error!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: _fetchMe,
            child: const Text('Retry'),
          ),
        ],
      );
    }

    final data = _data;
    if (data == null || data.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('No user details returned from /me.', style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: _fetchMe,
            child: const Text('Retry'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: const Text(
            'Supabase + Render Verified',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(label: 'User ID', value: data.userId ?? '—'),
        _InfoRow(label: 'Email', value: data.email ?? '—'),
        _InfoRow(label: 'Role', value: data.role ?? '—'),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: _fetchMe,
          child: const Text('Re-verify /me'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
