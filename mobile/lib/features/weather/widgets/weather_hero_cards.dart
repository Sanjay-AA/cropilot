import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/weather_models.dart';

enum WeatherScene { clearDay, partlyCloudy, rain, night }

/// Determine day vs. night from `is_day`, condition text, or local observation time.
bool resolveIsDay(WeatherCurrent? current, {DateTime? now}) {
  if (current?.isDay != null) return current!.isDay!;
  final cond = (current?.condition ?? '').toLowerCase();
  if (cond.contains('night')) return false;
  if (cond.contains('day')) return true;

  final obs = current?.observedAt;
  if (obs != null && obs.isNotEmpty) {
    final dt = DateTime.tryParse(obs);
    if (dt != null) {
      return dt.hour >= 6 && dt.hour < 18;
    }
  }
  final localHour = (now ?? DateTime.now()).hour;
  return localHour >= 6 && localHour < 18;
}

/// Sanitize raw upstream condition strings so compounds like "Partlycloudy" never appear.
String sanitizeWeatherCondition(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 'Unavailable';
  var text = raw.trim().replaceAll('_', ' ');
  const fixes = {
    'partlycloudy': 'Partly cloudy',
    'clearsky': 'Clear sky',
    'heavyrainshowers': 'Heavy rain showers',
    'lightrainshowers': 'Light rain showers',
    'rainshowers': 'Rain showers',
    'heavyrain': 'Heavy rain',
    'lightrain': 'Light rain',
  };
  final lower = text.toLowerCase();
  for (final entry in fixes.entries) {
    if (lower.contains(entry.key)) {
      text = text.replaceAll(RegExp(entry.key, caseSensitive: false), entry.value);
    }
  }
  return text[0].toUpperCase() + text.substring(1);
}

WeatherScene resolveWeatherScene(WeatherCurrent? current, {DateTime? now}) {
  final isDay = resolveIsDay(current, now: now);
  if (!isDay) return WeatherScene.night;

  final cond = (current?.condition ?? '').toLowerCase();
  if (cond.contains('rain') ||
      cond.contains('drizzle') ||
      cond.contains('thunder') ||
      cond.contains('shower') ||
      cond.contains('storm')) {
    return WeatherScene.rain;
  }
  if (cond.contains('cloud') || cond.contains('overcast') || cond.contains('fog')) {
    return WeatherScene.partlyCloudy;
  }
  return WeatherScene.clearDay;
}

String formatWeatherTime(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

String formatWeatherSourceBadge(WeatherPayload weather) {
  final timeStr = formatWeatherTime(weather.fetchedAt);
  final suffix = timeStr.isNotEmpty ? ' · $timeStr' : '';
  if (weather.source.toLowerCase() == 'demo') return 'Demo';
  if (weather.source == 'unavailable') return 'Unavailable';
  if (weather.stale) return 'Stale · Cached$suffix';
  if (weather.source == 'cached') return 'Cached$suffix';
  return 'Live$suffix';
}

/// Shared backdrop supporting Figma's exported clear-day image + gradients for other variants.
class _WeatherCardBackdrop extends StatelessWidget {
  const _WeatherCardBackdrop({
    required this.scene,
    required this.child,
  });

  final WeatherScene scene;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.appColors.isDark;
    final gradient = switch (scene) {
      WeatherScene.clearDay => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF12467A), Color(0xFF1E5D94), Color(0xFF2B76B0)]
              : const [Color(0xFF1B68B2), Color(0xFF3086CD), Color(0xFF5CA8DC)],
        ),
      WeatherScene.partlyCloudy => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1B4B74), Color(0xFF2C638E), Color(0xFF3D7AA8)]
              : const [Color(0xFF2B6FA8), Color(0xFF4F93C6), Color(0xFF7CB4DE)],
        ),
      WeatherScene.rain => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF162232), Color(0xFF24364B), Color(0xFF334A63)]
              : const [Color(0xFF23344A), Color(0xFF374F6B), Color(0xFF4F6B88)],
        ),
      WeatherScene.night => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF070D1F), Color(0xFF121A32), Color(0xFF1E2949)]
              : const [Color(0xFF0B132B), Color(0xFF1C2541), Color(0xFF2D3A60)],
        ),
    };

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: gradient,
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x280F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            if (scene == WeatherScene.clearDay)
              Positioned.fill(
                child: Image.asset(
                  'assets/images/weather_clear_day.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            // Scrim for guaranteed white text contrast across all variants
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: scene == WeatherScene.clearDay
                        ? [
                            const Color(0x33102A43),
                            const Color(0x800B1F35),
                          ]
                        : [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.black.withValues(alpha: 0.28),
                          ],
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 18), child: child),
          ],
        ),
      ),
    );
  }
}

class _SourceBadgePill extends StatelessWidget {
  const _SourceBadgePill({required this.label, required this.isStale, required this.isUnavailable});

  final String label;
  final bool isStale;
  final bool isUnavailable;

  @override
  Widget build(BuildContext context) {
    final dotColor = isUnavailable
        ? const Color(0xFFFCA5A5)
        : isStale
            ? const Color(0xFFFCD34D)
            : const Color(0xFF6EE7B7);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherOrbIcon extends StatelessWidget {
  const _WeatherOrbIcon({required this.scene, required this.isDay, this.size = 44});

  final WeatherScene scene;
  final bool isDay;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!isDay) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF64748B)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF93C5FD).withValues(alpha: 0.45),
              blurRadius: 18,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          scene == WeatherScene.rain ? Icons.cloudy_snowing : Icons.nightlight_round,
          color: const Color(0xFF0F172A),
          size: size * 0.54,
        ),
      );
    }

    if (scene == WeatherScene.rain) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Icon(Icons.umbrella_rounded, color: Colors.white, size: size * 0.54),
      );
    }

    if (scene == WeatherScene.partlyCloudy) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Icon(Icons.wb_cloudy_rounded, color: Colors.white, size: size * 0.54),
      );
    }

    // Golden Glowing 3D Sun (Figma 241:93 / 287:1660)
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [
            Color(0xFFFFF6CC),
            Color(0xFFFFCF40),
            Color(0xFFFF9800),
            Color(0xFFE67E00),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFCD3C).withValues(alpha: 0.55),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
    );
  }
}

/// Home Weather Hero Card (Figma node 210:35 / 241:81).
class HomeWeatherHeroCard extends StatelessWidget {
  const HomeWeatherHeroCard({super.key, required this.weather});

  final WeatherPayload weather;

  String _aqiLabel(double aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Sensitive';
    return 'Unhealthy';
  }

  String _cloudLabel(double pct) {
    if (pct <= 20) return 'Clear';
    if (pct <= 60) return 'Partly Cloudy';
    return 'Overcast';
  }

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    final isDay = resolveIsDay(current);
    final scene = resolveWeatherScene(current);
    final condition = sanitizeWeatherCondition(current?.condition);
    final tempStr =
        current?.temperatureC != null ? '${current!.temperatureC!.toStringAsFixed(0)}°' : '--';
    final hasAqi = current?.airQualityIndex != null;
    final hasCloud = current?.cloudCoverPct != null;

    return _WeatherCardBackdrop(
      scene: scene,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Location + compact source badge
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white, size: 15),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  weather.location ?? weather.farmName ?? 'Your Farm',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Color(0x55000000), blurRadius: 4)],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SourceBadgePill(
                label: formatWeatherSourceBadge(weather),
                isStale: weather.stale,
                isUnavailable: weather.source == 'unavailable',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Orb icon + temperature & condition
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: _WeatherOrbIcon(scene: scene, isDay: isDay, size: 44),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    tempStr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      letterSpacing: -1.0,
                      shadows: [Shadow(color: Color(0x55000000), blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    condition,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(color: Color(0x55000000), blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (hasAqi || hasCloud) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (hasAqi)
                  Expanded(
                    child: _HomeStatTile(
                      title: 'Air Quality\nIndex',
                      icon: Icons.wb_sunny_outlined,
                      value: current!.airQualityIndex!.toStringAsFixed(0),
                      statusLabel: _aqiLabel(current.airQualityIndex!),
                      bar: _AqiGradientBar(aqi: current.airQualityIndex!),
                    ),
                  ),
                if (hasAqi && hasCloud) const SizedBox(width: 12),
                if (hasCloud)
                  Expanded(
                    child: _HomeStatTile(
                      title: 'Cloud Cover',
                      icon: Icons.cloud_outlined,
                      value: '${current!.cloudCoverPct!.toStringAsFixed(0)}%',
                      statusLabel: _cloudLabel(current.cloudCoverPct!),
                      bar: _CloudProgressBar(pct: current.cloudCoverPct!),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeStatTile extends StatelessWidget {
  const _HomeStatTile({
    required this.title,
    required this.icon,
    required this.value,
    required this.statusLabel,
    required this.bar,
  });

  final String title;
  final IconData icon;
  final String value;
  final String statusLabel;
  final Widget bar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E558C),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
              Icon(icon, size: 13, color: const Color(0xFF475569)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: Text(
                  statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(width: 44, child: bar),
            ],
          ),
        ],
      ),
    );
  }
}

class _AqiGradientBar extends StatelessWidget {
  const _AqiGradientBar({required this.aqi});

  final double aqi;

  @override
  Widget build(BuildContext context) {
    final ratio = (aqi / 200.0).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackW = constraints.maxWidth;
        final thumbLeft = (trackW - 9) * ratio;
        return SizedBox(
          height: 10,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 5.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF38EF7D),
                      Color(0xFFA8E063),
                      Color(0xFFFFD166),
                      Color(0xFFF77F00),
                      Color(0xFF9B5DE5),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: thumbLeft,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CloudProgressBar extends StatelessWidget {
  const _CloudProgressBar({required this.pct});

  final double pct;

  @override
  Widget build(BuildContext context) {
    final ratio = (pct / 100.0).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: ratio,
        minHeight: 5.5,
        backgroundColor: const Color(0xFFE2E8F0),
        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3086CD)),
      ),
    );
  }
}

/// Climate Shield Hero Card (Figma node 287:1634 / 287:1650).
class ClimateShieldHeroCard extends StatelessWidget {
  const ClimateShieldHeroCard({super.key, required this.weather});

  final WeatherPayload weather;

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    final isDay = resolveIsDay(current);
    final scene = resolveWeatherScene(current);
    final condition = sanitizeWeatherCondition(current?.condition);
    final tempStr =
        current?.temperatureC != null ? '${current!.temperatureC!.toStringAsFixed(1)}°C' : '--';

    return _WeatherCardBackdrop(
      scene: scene,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white, size: 15),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  weather.location ?? weather.farmName ?? 'Your Farm',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Color(0x55000000), blurRadius: 4)],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SourceBadgePill(
                label: formatWeatherSourceBadge(weather),
                isStale: weather.stale,
                isUnavailable: weather.source == 'unavailable',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tempStr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        shadows: [Shadow(color: Color(0x55000000), blurRadius: 6)],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      condition,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        shadows: [Shadow(color: Color(0x55000000), blurRadius: 4)],
                      ),
                    ),
                  ],
                ),
              ),
              _WeatherOrbIcon(scene: scene, isDay: isDay, size: 44),
            ],
          ),
          const SizedBox(height: 16),

          // Frosted Glass Panel with Humidity, Rainfall, Wind Speed
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _GlassMetric(
                        icon: Icons.water_drop_outlined,
                        label: Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.weatherHumidity ??
                            'Humidity',
                        value: current?.humidityPct != null
                            ? '${current!.humidityPct!.toStringAsFixed(0)}%'
                            : '--',
                      ),
                    ),
                    Expanded(
                      child: _GlassMetric(
                        icon: Icons.grain_rounded,
                        label: Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.weather_rainfall ??
                            'Rainfall',
                        value: current?.precipitationMm != null
                            ? '${current!.precipitationMm!.toStringAsFixed(1)} mm'
                            : '--',
                      ),
                    ),
                    Expanded(
                      child: _GlassMetric(
                        icon: Icons.air_rounded,
                        label: Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.weather_wind_speed ??
                            'Wind Speed',
                        value: current?.windSpeedKmh != null
                            ? '${current!.windSpeedKmh!.toStringAsFixed(0)} km/h'
                            : '--',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassMetric extends StatelessWidget {
  const _GlassMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 17),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  shadows: [Shadow(color: Color(0x44000000), blurRadius: 3)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Loading skeleton matching the hero weather card layout.
class WeatherHeroSkeleton extends StatelessWidget {
  const WeatherHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 218,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SkeletonBox(width: 150, height: 14),
              _SkeletonBox(width: 72, height: 18, radius: 999),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SkeletonBox(width: 44, height: 44, radius: 999),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _SkeletonBox(width: 68, height: 32),
                  const SizedBox(height: 6),
                  _SkeletonBox(width: 90, height: 12),
                ],
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(child: _SkeletonBox(height: 64, radius: 16)),
              const SizedBox(width: 12),
              Expanded(child: _SkeletonBox(height: 64, radius: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({this.width, required this.height, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Unavailable weather card using shared components.
class WeatherUnavailableCard extends StatelessWidget {
  const WeatherUnavailableCard({
    super.key,
    required this.weather,
    required this.onRetry,
  });

  final WeatherPayload weather;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  weather.location ?? weather.farmName ?? 'Your Farm',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
              ),
              const StatusPill(
                label: 'Unavailable',
                backgroundColor: Color(0xFFFEF2F2),
                textColor: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            weather.unavailableReason ?? 'Live weather data is currently unavailable.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
