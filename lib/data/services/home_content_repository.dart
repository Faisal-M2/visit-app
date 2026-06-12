import 'package:visit_app/data/models/home/home_content.dart';

/// Source of the Home page content for a given locale.
///
/// Implemented by `MockHomeContentRepository` (translation-asset backed);
/// swap in a remote implementation here when the backend serves home content.
abstract class HomeContentRepository {
  Future<HomeContent> getHomeContent({String locale = 'en'});
}
