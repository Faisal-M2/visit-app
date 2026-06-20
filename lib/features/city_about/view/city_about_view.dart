import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/localization/translation_assets.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/core/widgets/section_label.dart';
import 'package:visit_app/features/city_about/widgets/place_row.dart';
import 'package:visit_app/features/city_about/widgets/tips_list.dart';
import 'package:visit_app/features/city_about/widgets/weather_panel.dart';

class CityAboutView extends StatefulWidget {
  const CityAboutView({super.key, required this.region});

  final SharqiaRegion region;

  @override
  State<CityAboutView> createState() => _CityAboutViewState();
}

class _CityAboutViewState extends State<CityAboutView> {
  // Cached so a rebuild (button tap, ancestor rebuild) does not create a new
  // future and flash the page back to its spinner. Recomputed only when the
  // active locale actually changes, so language switches still refresh it.
  Future<_CityAboutContent>? _contentFuture;
  String? _loadedLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeCode = context.localeCode;
    if (localeCode != _loadedLocale) {
      _loadedLocale = localeCode;
      _contentFuture = _loadContent(localeCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cityName = context.t(widget.region.translationKey);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.t('cityAbout.title', namedArgs: {'city': cityName}),
        ),
      ),
      body: FutureBuilder<_CityAboutContent>(
        future: _contentFuture,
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
                      SectionLabel(
                        context.t('cityAbout.overview'),
                        icon: Icons.article_outlined,
                        style: cityAboutSectionLabelStyle,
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
                      CityWeatherPanel(
                        weather: content.weather,
                        temperature: content.temperature,
                        bestSeason: content.bestSeason,
                      ),
                      const SizedBox(height: 30),
                      SectionLabel(
                        context.t('cityAbout.importantPlaces'),
                        icon: Icons.place_outlined,
                        style: cityAboutSectionLabelStyle,
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < content.places.length; i++) ...[
                        CityPlaceRow(
                          index: i + 1,
                          title: content.places[i].title,
                          body: content.places[i].body,
                        ),
                        if (i != content.places.length - 1)
                          const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 30),
                      SectionLabel(
                        context.t('cityAbout.practicalInfo'),
                        icon: Icons.tips_and_updates_outlined,
                        style: cityAboutSectionLabelStyle,
                      ),
                      const SizedBox(height: 12),
                      CityTipsList(tips: content.tips),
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

  Future<_CityAboutContent> _loadContent(String localeCode) async {
    final data = await TranslationAssets.load(localeCode);
    final cityData = TranslationAssets.valueAt(
      data,
      'cityAbout.cities.${widget.region.name}',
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
