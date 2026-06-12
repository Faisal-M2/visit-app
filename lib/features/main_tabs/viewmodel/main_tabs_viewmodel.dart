import 'package:flutter/material.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class MainTabsViewModel extends BaseViewModel {
  MainTabsViewModel({
    VisitContentService? contentService,
    String initialLocale = 'en',
  }) : _contentService = contentService ?? VisitContentService.instance,
       _locale = initialLocale {
    loadContent();
  }

  final VisitContentService _contentService;
  final PageController pageController = PageController();
  static const Duration refreshDebounce = Duration(seconds: 2);

  List<NavigationItem> _navigationItems = [];
  Map<String, String> _copy = {};
  int _currentIndex = 0;
  DateTime? _lastRefreshRequest;
  SharqiaRegion _selectedRegion = SharqiaRegion.khobar;
  String _locale;

  List<NavigationItem> get navigationItems => _navigationItems;
  Map<String, String> get copy => _copy;
  int get currentIndex => _currentIndex;
  SharqiaRegion get selectedRegion => _selectedRegion;
  String get locale => _locale;
  String text(String key) => _copy[key] ?? '';

  /// Renews a Supabase session that may have expired while the app/tab was
  /// backgrounded. Safe to call on every resume — a no-op while the token is
  /// still valid, and it never throws.
  Future<void> refreshSession() =>
      SupabaseService.instance.refreshExpiredSession();

  Future<void> loadContent({bool force = false}) async {
    if (isLoading) return;

    if (force && _lastRefreshRequest != null) {
      final elapsed = DateTime.now().difference(_lastRefreshRequest!);
      if (elapsed < refreshDebounce) return;
    }
    if (force) _lastRefreshRequest = DateTime.now();

    if (!force) {
      _loadFromCache();
    }

    if (_navigationItems.isEmpty) {
      setLoading();
    }

    try {
      final results = await Future.wait([
        _contentService.getNavigationItems(locale: _locale),
        _contentService.getCopy(locale: _locale),
      ]);
      _navigationItems = results[0] as List<NavigationItem>;
      _copy = results[1] as Map<String, String>;
      setSuccess();
    } catch (e) {
      if (_navigationItems.isEmpty) {
        setError(text('errors.genericTryAgain'));
      }
    }
  }

  Future<void> refreshData() => loadContent(force: true);

  void _loadFromCache() {
    try {
      final cachedNavigation = _contentService.getCachedNavigationItems(
        locale: _locale,
      );
      final cachedCopy = _contentService.getCachedCopy(locale: _locale);

      if (cachedNavigation.isNotEmpty) _navigationItems = cachedNavigation;
      if (cachedCopy.isNotEmpty) _copy = cachedCopy;

      if (_navigationItems.isNotEmpty || _copy.isNotEmpty) {
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupted cache and allow the network fetch to repair it.
    }
  }

  void setRegion(SharqiaRegion region) {
    _selectedRegion = region;
    notifyListeners();
  }

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    _navigationItems = [];
    _copy = {};
    _lastRefreshRequest = null;
    notifyListeners();
    await loadContent(force: true);
  }

  void onTabTap(int index) {
    if (index < 0) return;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void openRoute(String routeKey) {
    final normalizedRouteKey = routeKey.toLowerCase();
    final items = _navigationItems.reversed.toList();
    final hasTickets = items.any((item) {
      final itemKey = item.routeKey.toLowerCase();
      return itemKey == 'tickets' ||
          itemKey == 'ticket' ||
          itemKey == 'booking' ||
          itemKey == 'my_tickets' ||
          itemKey == 'my-tickets';
    });
    if (!hasTickets) {
      items.add(
        NavigationItem(
          icon: Icons.confirmation_number_outlined,
          routeKey: 'tickets',
          label: text('nav.tickets'),
          title: text('nav.ticketsTitle'),
          subtitle: '',
        ),
      );
    }

    final hasProfile = items.any((item) {
      final itemKey = item.routeKey.toLowerCase();
      return itemKey == 'profile' ||
          itemKey == 'essentials' ||
          itemKey == 'account';
    });
    if (!hasProfile) {
      items.add(
        NavigationItem(
          icon: Icons.person_outline_rounded,
          routeKey: 'profile',
          label: text('nav.profile'),
          title: text('nav.profile'),
          subtitle: '',
        ),
      );
    }

    final index = items.indexWhere((item) {
      final itemKey = item.routeKey.toLowerCase();
      return itemKey == normalizedRouteKey ||
          (normalizedRouteKey == 'tickets' &&
              (itemKey == 'booking' ||
                  itemKey == 'my_tickets' ||
                  itemKey == 'my-tickets')) ||
          (normalizedRouteKey == 'essentials' && itemKey == 'profile') ||
          (normalizedRouteKey == 'profile' && itemKey == 'essentials') ||
          (normalizedRouteKey == 'account' &&
              (itemKey == 'essentials' || itemKey == 'profile'));
    });
    if (index == -1) return;
    onTabTap(index);
  }

  void onPageChanged(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
