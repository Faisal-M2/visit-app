import 'package:flutter/foundation.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';
import 'package:visit_app/data/models/home/home_content.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel({required this.homeViewModel}) {
    _compileSearchableItems();
  }

  final HomeViewModel homeViewModel;
  String _query = '';
  List<Destination> _results = [];
  List<Destination> _allItems = [];

  String get query => _query;
  List<Destination> get results => _results;

  void _compileSearchableItems() {
    final Map<String, Destination> uniqueItems = {};

    // 1. Add all destinations
    for (final dest in homeViewModel.destinations) {
      uniqueItems[dest.id] = dest;
    }

    // 2. Add events (convert to Destination)
    final whatsNew = homeViewModel.homeContent?.whatsNew ?? [];
    final eventsForYou = homeViewModel.homeContent?.eventsForYou ?? [];

    for (final eventCard in [...whatsNew, ...eventsForYou]) {
      final detail = HomeEventDetail.fromEvent(eventCard);
      final dest = homeViewModel.detailDestinationFor(detail);
      uniqueItems[dest.id] = dest;
    }

    // 3. Add attractions
    final attractions = homeViewModel.homeContent?.attractions ?? [];
    for (final attraction in attractions) {
      if (!uniqueItems.containsKey(attraction.id)) {
        uniqueItems[attraction.id] = Destination(
          id: attraction.id,
          slug: attraction.id,
          category: attraction.category,
          title: attraction.title,
          subtitle: attraction.badge,
          summary: attraction.description,
          description: attraction.description,
          imageUrl: attraction.imageUrl,
          price: '',
          priceFrom: null,
          currencyCode: 'SAR',
          rating: 0.0,
          bookingUrl: null,
          websiteUrl: null,
        );
      }
    }

    // 4. Add experiences
    final experiences = homeViewModel.homeContent?.experiences ?? [];
    for (final exp in experiences) {
      if (!uniqueItems.containsKey(exp.id)) {
        uniqueItems[exp.id] = Destination(
          id: exp.id,
          slug: exp.id,
          category: 'experiences',
          title: exp.title,
          subtitle: '',
          summary: '',
          description: '',
          imageUrl: exp.imageUrl,
          price: '',
          priceFrom: null,
          currencyCode: 'SAR',
          rating: 0.0,
          bookingUrl: null,
          websiteUrl: null,
        );
      }
    }

    // 5. Add deals / offers (now sourced from the CMS-backed offers list)
    final offers = homeViewModel.offers;
    for (final offer in offers) {
      if (!uniqueItems.containsKey(offer.id)) {
        uniqueItems[offer.id] = Destination(
          id: offer.id,
          slug: offer.id,
          category: offer.category,
          title: offer.title,
          subtitle: offer.category,
          summary: offer.description,
          description: offer.description,
          imageUrl: offer.imageUrl,
          price: offer.priceLabel,
          priceFrom: null,
          currencyCode: 'SAR',
          rating: 0.0,
          bookingUrl: null,
          websiteUrl: null,
        );
      }
    }

    _allItems = uniqueItems.values.toList();
  }

  // Keywords mapping for category-based discovery
  static const Map<String, List<String>> _categoryKeywords = {
    'food': [
      'restaurant',
      'restaurants',
      'cafe',
      'cafes',
      'café',
      'cafés',
      'dining',
      'food',
      'مطعم',
      'مطاعم',
      'مقهى',
      'كافيه',
      'طعام',
    ],
    'stay': [
      'hotel',
      'hotels',
      'resort',
      'resorts',
      'stay',
      'فندق',
      'فنادق',
      'منتجع',
      'إقامة',
      'شقة',
      'شقق',
    ],
    'events': [
      'event',
      'events',
      'festival',
      'festivals',
      'فعالية',
      'فعاليات',
      'مهرجان',
      'مهرجانات',
      'حفل',
      'حفلات',
    ],
    'shopping': [
      'shop',
      'shopping',
      'mall',
      'market',
      'souq',
      'تسوق',
      'سوق',
      'مول',
      'مجمع',
    ],
    'nature-outdoor': [
      'park',
      'nature',
      'outdoor',
      'beach',
      'حديقة',
      'منتزه',
      'طبيعة',
      'شاطئ',
      'بحر',
      'كورنيش',
    ],
    'history-heritage': [
      'museum',
      'history',
      'heritage',
      'متحف',
      'تراث',
      'تاريخ',
      'تاريخي',
      'قلعة',
    ],
    'activities': [
      'activity',
      'activities',
      'نشاط',
      'نشاطات',
      'أنشطة',
      'تجربة',
      'تجارب',
    ],
    'wellness': [
      'spa',
      'wellness',
      'relax',
      'massage',
      'سبا',
      'مساج',
      'عناية',
      'استرخاء',
    ],
    'sports': [
      'sport',
      'sports',
      'football',
      'gym',
      'رياضة',
      'رياضات',
      'نادي',
      'جيم',
      'كرة',
    ],
  };

  void search(String query) {
    _query = query;
    if (query.trim().isEmpty) {
      _results = [];
      notifyListeners();
      return;
    }

    final q = query.toLowerCase().trim();
    final resultsWithScores = <_ScoredDestination>[];

    for (final item in _allItems) {
      int score = _calculateScore(item, q);
      if (score > 0) {
        resultsWithScores.add(_ScoredDestination(item, score));
      }
    }

    // Sort by score descending
    resultsWithScores.sort((a, b) => b.score.compareTo(a.score));
    _results = resultsWithScores.map((s) => s.destination).toList();

    notifyListeners();
  }

  int _calculateScore(Destination item, String query) {
    int score = 0;
    final title = item.title.toLowerCase();
    final subtitle = item.subtitle.toLowerCase();
    final summary = item.summary.toLowerCase();
    final category = item.category.toLowerCase();
    final tags = item.infoItems.map((e) => e.value.toLowerCase()).join(' ');

    // 1. Exact matches
    if (title == query) {
      score += 100;
    } else if (title.contains(query)) {
      score += 50;
      if (title.startsWith(query)) score += 20; // Bonus for starting with query
    }

    // 2. Partial / other fields
    if (subtitle.contains(query)) score += 30;
    if (summary.contains(query)) score += 20;
    if (category.contains(query)) score += 40;
    if (tags.contains(query)) score += 10;

    // 3. Category discovery mapping
    for (final entry in _categoryKeywords.entries) {
      // Check if the query matches a keyword exactly or is a significant substring
      if (entry.value.any(
        (kw) => query == kw || (query.length > 3 && kw.startsWith(query)),
      )) {
        if (category == entry.key || category.contains(entry.key)) {
          score += 80;
        }
      }
    }

    return score;
  }
}

class _ScoredDestination {
  _ScoredDestination(this.destination, this.score);
  final Destination destination;
  final int score;
}
