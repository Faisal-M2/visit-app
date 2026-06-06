import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:visit_app/data/models/map_place.dart';

/// Adds a single [stop] to the device calendar (mobile) or opens the Google
/// Calendar template URL (web).  Context-free by design so callers can invoke
/// it from any layer.
Future<void> addStopToCalendar(MapPlace stop, {required DateTime start}) async {
  final int durationMinutes = stop.avgVisitMinutes == 0
      ? 60
      : stop.avgVisitMinutes;
  final DateTime end = start.add(Duration(minutes: durationMinutes));

  final String title = stop.name;
  final String description = stop.description;
  final String location = stop.address ?? stop.name;

  if (kIsWeb) {
    final String startStr = _toGcalUtc(start);
    final String endStr = _toGcalUtc(end);
    final uri = Uri.parse(
      'https://calendar.google.com/calendar/render'
      '?action=TEMPLATE'
      '&text=${Uri.encodeComponent(title)}'
      '&dates=$startStr/$endStr'
      '&details=${Uri.encodeComponent(description)}'
      '&location=${Uri.encodeComponent(location)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    await Add2Calendar.addEvent2Cal(
      Event(
        title: title,
        description: description,
        location: location,
        startDate: start,
        endDate: end,
      ),
    );
  }
}

/// Formats a [DateTime] to the UTC basic format required by Google Calendar:
/// `yyyyMMddTHHmmssZ`.  Pure Dart — no intl dependency.
String _toGcalUtc(DateTime dt) {
  final u = dt.toUtc();
  final buf = StringBuffer()
    ..write(u.year.toString().padLeft(4, '0'))
    ..write(u.month.toString().padLeft(2, '0'))
    ..write(u.day.toString().padLeft(2, '0'))
    ..write('T')
    ..write(u.hour.toString().padLeft(2, '0'))
    ..write(u.minute.toString().padLeft(2, '0'))
    ..write(u.second.toString().padLeft(2, '0'))
    ..write('Z');
  return buf.toString();
}
