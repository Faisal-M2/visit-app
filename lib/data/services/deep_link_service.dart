/// Resolves an inbound "open this event" deep link from the app launch URL.
///
/// Used by [MainTabsView] on startup to jump straight to a destination/event
/// detail page when the web app is opened with a link such as
/// `https://visitapp.sa/?event=test-1` (canonical) or the hash form
/// `https://visitapp.sa/#/event/test-1`.
///
/// The slug is read once from [Uri.base] and then consumed, so a single launch
/// triggers at most one deep-link navigation.
class DeepLinkService {
  DeepLinkService._();

  static final DeepLinkService instance = DeepLinkService._();

  bool _consumed = false;

  /// Returns the event slug from the launch URL the first time it is called,
  /// then `null` on every subsequent call so the link opens only once.
  String? consumeInitialEventSlug() {
    if (_consumed) return null;
    _consumed = true;
    return parseEventSlug(Uri.base);
  }

  /// Extracts an `event` slug from [uri]. Prefers the `?event=<slug>` query
  /// parameter and falls back to a hash-routed `/event/<slug>` path. Returns
  /// `null` when neither is present. Exposed for unit testing.
  static String? parseEventSlug(Uri uri) {
    final fromQuery = uri.queryParameters['event']?.trim();
    if (fromQuery != null && fromQuery.isNotEmpty) return fromQuery;

    final match = RegExp(r'(?:^|/)event/([^/?#]+)').firstMatch(uri.fragment);
    final fromHash = match?.group(1)?.trim();
    if (fromHash != null && fromHash.isNotEmpty) {
      return Uri.decodeComponent(fromHash);
    }
    return null;
  }
}
