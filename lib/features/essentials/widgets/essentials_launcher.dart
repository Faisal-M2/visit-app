import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/localization/l10n.dart';

/// Launches [value] as an external URI (tel: or https:), showing a localized
/// snackbar on failure. Shared by [EssentialsView]'s contact sheets and the
/// link tiles on the essentials detail pages.
Future<void> launchEssentialsUri(BuildContext context, String value) async {
  final uri = Uri.parse(value);
  final messenger = ScaffoldMessenger.of(context);
  final targetLabel = uri.scheme == 'tel'
      ? value.replaceFirst('tel:', '')
      : context.t('common.link');
  final errorMessage = context.t(
    'errors.openLink',
    namedArgs: {'target': targetLabel},
  );
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched) {
    messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
  }
}
