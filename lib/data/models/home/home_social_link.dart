import 'package:flutter/material.dart';

/// A social-media link (platform, handle, URL, icon) in the Home follow section.
class HomeSocialLink {
  const HomeSocialLink({
    required this.id,
    required this.platform,
    required this.handle,
    required this.url,
    required this.icon,
    this.followers = '',
  });

  final String id;
  final String platform;
  final String handle;
  final String url;
  final IconData icon;

  /// Follower count label shown under the handle (e.g. "90.3K Followers").
  final String followers;
}
