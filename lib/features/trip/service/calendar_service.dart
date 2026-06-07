import 'dart:convert';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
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

/// Adds ALL [stops] to the calendar in one action by generating a single
/// multi-event `.ics` file and opening the share sheet — the user picks their
/// Calendar app to import every stop at once. Stops are scheduled back-to-back
/// starting at [start] (each stop's [MapPlace.avgVisitMinutes] is its length).
Future<void> addAllStopsToCalendar(
  List<MapPlace> stops, {
  required DateTime start,
}) async {
  if (stops.isEmpty) return;

  final stamp = _toGcalUtc(DateTime.now());
  final buffer = StringBuffer()
    ..write('BEGIN:VCALENDAR\r\n')
    ..write('VERSION:2.0\r\n')
    ..write('PRODID:-//Visit Sharqia//Trip//EN\r\n')
    ..write('CALSCALE:GREGORIAN\r\n');

  var cursor = start;
  for (var i = 0; i < stops.length; i++) {
    final stop = stops[i];
    final minutes = stop.avgVisitMinutes == 0 ? 60 : stop.avgVisitMinutes;
    final end = cursor.add(Duration(minutes: minutes));
    buffer
      ..write('BEGIN:VEVENT\r\n')
      ..write('UID:trip-$i-$stamp@visitsharqia\r\n')
      ..write('DTSTAMP:$stamp\r\n')
      ..write('DTSTART:${_toGcalUtc(cursor)}\r\n')
      ..write('DTEND:${_toGcalUtc(end)}\r\n')
      ..write('SUMMARY:${_icsEscape(stop.name)}\r\n')
      ..write('DESCRIPTION:${_icsEscape(stop.description)}\r\n')
      ..write('LOCATION:${_icsEscape(stop.address ?? stop.name)}\r\n')
      ..write('END:VEVENT\r\n');
    cursor = end;
  }
  buffer.write('END:VCALENDAR\r\n');

  final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
  await Share.shareXFiles([
    XFile.fromData(bytes, mimeType: 'text/calendar', name: 'my_trip.ics'),
  ], subject: 'My Trip');
}

/// Escapes the special characters reserved by the iCalendar text format.
String _icsEscape(String input) => input
    .replaceAll('\\', '\\\\')
    .replaceAll('\n', '\\n')
    .replaceAll(',', '\\,')
    .replaceAll(';', '\\;');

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
