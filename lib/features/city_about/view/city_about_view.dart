import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/localization/translation_assets.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';

class CityAboutView extends StatelessWidget {
  const CityAboutView({super.key, required this.region});

  final SharqiaRegion region;

  @override
  Widget build(BuildContext context) {
    final cityName = context.t(region.translationKey);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.t('cityAbout.title', namedArgs: {'city': cityName}),
        ),
      ),
      body: FutureBuilder<_CityAboutContent>(
        future: _loadContent(context),
        builder: (context, snapshot) {
          final content = snapshot.data;
          if (content == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            );
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _CityHero(cityName: cityName, content: content),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    20,
                    22,
                    20,
                    120,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                        icon: Icons.article_outlined,
                        title: context.t('cityAbout.overview'),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        content.description,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          height: 1.58,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _WeatherPanel(content: content),
                      const SizedBox(height: 30),
                      _SectionHeader(
                        icon: Icons.place_outlined,
                        title: context.t('cityAbout.importantPlaces'),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < content.places.length; i++) ...[
                        _PlaceRow(index: i + 1, place: content.places[i]),
                        if (i != content.places.length - 1)
                          const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 30),
                      _SectionHeader(
                        icon: Icons.tips_and_updates_outlined,
                        title: context.t('cityAbout.practicalInfo'),
                      ),
                      const SizedBox(height: 12),
                      _TipsList(tips: content.tips),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_CityAboutContent> _loadContent(BuildContext context) async {
    final data = await TranslationAssets.load(context.localeCode);
    final cityData = TranslationAssets.valueAt(
      data,
      'cityAbout.cities.${region.name}',
    );
    if (cityData is Map) {
      return _CityAboutContent.fromMap(Map<String, dynamic>.from(cityData));
    }
    return _CityAboutContent.empty();
  }
}

class _CityHero extends StatelessWidget {
  const _CityHero({required this.cityName, required this.content});

  final String cityName;
  final _CityAboutContent content;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 314,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkImageFill(url: content.imageUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Color(0x22000000),
                  AppColors.background,
                ],
              ),
            ),
          ),
          PositionedDirectional(
            start: 20,
            end: 20,
            bottom: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content.kicker,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cityName,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 42,
                    height: 0.98,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  content.shortSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 15,
                    height: 1.42,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherPanel extends StatelessWidget {
  const _WeatherPanel({required this.content});

  final _CityAboutContent content;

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
          _SectionHeader(
            icon: Icons.wb_sunny_outlined,
            title: context.t('cityAbout.weather'),
          ),
          const SizedBox(height: 14),
          Text(
            content.weather,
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
            value: content.temperature,
          ),
          const SizedBox(height: 10),
          _WeatherFact(
            icon: Icons.event_available_outlined,
            label: context.t('cityAbout.bestSeason'),
            value: content.bestSeason,
          ),
        ],
      ),
    );
  }
}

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

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.index, required this.place});

  final int index;
  final _CityPlace place;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              index.toString().padLeft(2, '0'),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  place.body,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                    height: 1.42,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsList extends StatelessWidget {
  const _TipsList({required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < tips.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.categoryGreen,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tips[i],
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (i != tips.length - 1) const SizedBox(height: 11),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.gold, size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _CityAboutContent {
  const _CityAboutContent({
    required this.kicker,
    required this.shortSummary,
    required this.description,
    required this.weather,
    required this.temperature,
    required this.bestSeason,
    required this.imageUrl,
    required this.places,
    required this.tips,
  });

  final String kicker;
  final String shortSummary;
  final String description;
  final String weather;
  final String temperature;
  final String bestSeason;
  final String imageUrl;
  final List<_CityPlace> places;
  final List<String> tips;

  factory _CityAboutContent.fromMap(Map<String, dynamic> data) {
    final rawPlaces = data['places'];
    final rawTips = data['tips'];
    return _CityAboutContent(
      kicker: data['kicker'] as String? ?? '',
      shortSummary: data['shortSummary'] as String? ?? '',
      description: data['description'] as String? ?? '',
      weather: data['weather'] as String? ?? '',
      temperature: data['temperature'] as String? ?? '',
      bestSeason: data['bestSeason'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      places: rawPlaces is List
          ? rawPlaces
                .whereType<Map>()
                .map(
                  (item) => _CityPlace.fromMap(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      tips: rawTips is List ? rawTips.whereType<String>().toList() : const [],
    );
  }

  factory _CityAboutContent.empty() {
    return const _CityAboutContent(
      kicker: '',
      shortSummary: '',
      description: '',
      weather: '',
      temperature: '',
      bestSeason: '',
      imageUrl: '',
      places: [],
      tips: [],
    );
  }
}

class _CityPlace {
  const _CityPlace({required this.title, required this.body});

  final String title;
  final String body;

  factory _CityPlace.fromMap(Map<String, dynamic> data) {
    return _CityPlace(
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
    );
  }
}
