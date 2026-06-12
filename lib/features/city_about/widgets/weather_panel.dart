import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/section_label.dart';

// ---------------------------------------------------------------------------
// Section label style
// ---------------------------------------------------------------------------

/// Style for the large icon+title section headers on the City About page.
const TextStyle cityAboutSectionLabelStyle = TextStyle(
  color: AppColors.primaryText,
  fontSize: 18,
  fontWeight: FontWeight.w900,
);

// ---------------------------------------------------------------------------
// Weather panel
// ---------------------------------------------------------------------------

/// Surface card on the City About page summarising the city's weather,
/// typical temperature, and the best season to visit.
class CityWeatherPanel extends StatelessWidget {
  const CityWeatherPanel({
    super.key,
    required this.weather,
    required this.temperature,
    required this.bestSeason,
  });

  final String weather;
  final String temperature;
  final String bestSeason;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.78)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(
            context.t('cityAbout.weather'),
            icon: Icons.wb_sunny_outlined,
            style: cityAboutSectionLabelStyle,
          ),
          const SizedBox(height: 14),
          Text(
            weather,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          _WeatherFact(
            icon: Icons.thermostat_outlined,
            label: context.t('cityAbout.temperature'),
            value: temperature,
          ),
          const SizedBox(height: 10),
          _WeatherFact(
            icon: Icons.event_available_outlined,
            label: context.t('cityAbout.bestSeason'),
            value: bestSeason,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Weather fact row
// ---------------------------------------------------------------------------

class _WeatherFact extends StatelessWidget {
  const _WeatherFact({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.gold, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
