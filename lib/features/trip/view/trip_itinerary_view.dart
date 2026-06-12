import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/empty_state.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/service/calendar_service.dart';
import 'package:visit_app/features/trip/view/trip_map_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';
import 'package:visit_app/features/trip/widgets/trip_action_buttons.dart';
import 'package:visit_app/features/trip/widgets/trip_stop_card.dart';
import 'package:visit_app/features/trip/widgets/trip_summary_section.dart';

/// Full-screen itinerary for the user's current trip.
///
/// Shows all stops in order, lets the user reorder them with drag-and-drop,
/// remove individual stops, and add each stop to the device (or web) calendar.
class TripItineraryView extends StatefulWidget {
  const TripItineraryView({super.key});

  /// Pushes the itinerary onto the navigator as a full-screen route.
  static Future<void> push(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TripItineraryView()));
  }

  @override
  State<TripItineraryView> createState() => _TripItineraryViewState();
}

class _TripItineraryViewState extends State<TripItineraryView> {
  /// The trip's planned start time; defaults to today at 16:00.
  late DateTime _start = _defaultStart();

  static DateTime _defaultStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 16, 0);
  }

  /// Computes the scheduled time for stop at [index] by summing the
  /// [MapPlace.avgVisitMinutes] of all stops before it.
  DateTime _scheduledTime(List<MapPlace> stops, int index) {
    int accumulated = 0;
    for (int i = 0; i < index; i++) {
      accumulated += stops[i].avgVisitMinutes;
    }
    return _start.add(Duration(minutes: accumulated));
  }

  Future<void> _pickStartTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.fuchsia,
            onPrimary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.primaryText,
          ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start.hour, minute: _start.minute),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.fuchsia,
            onPrimary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.primaryText,
          ),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _formatStartLabel(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDay = DateTime(_start.year, _start.month, _start.day);
    final time = TimeOfDay(hour: _start.hour, minute: _start.minute);
    final timeStr = time.format(context);

    if (startDay == today) return 'Today  $timeStr';
    final tomorrow = today.add(const Duration(days: 1));
    if (startDay == tomorrow) return 'Tomorrow  $timeStr';

    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${_start.day} ${months[_start.month - 1]}  $timeStr';
  }

  Future<void> _addToCalendar(MapPlace stop, DateTime scheduledTime) async {
    try {
      await addStopToCalendar(stop, start: scheduledTime);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('trip.itinerary.addedToCalendar')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      // Swallow — on mobile the native picker handles its own errors.
    }
  }

  Future<void> _addAllToCalendar(List<MapPlace> stops) async {
    if (stops.isEmpty) return;
    try {
      await addAllStopsToCalendar(stops, start: _start);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('trip.itinerary.addedAllToCalendar')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      // Sharing/calendar errors are surfaced by the OS share sheet.
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>();
    final stops = trip.selectedPlaces;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AppBar(trip: trip),
            TripSummaryRow(trip: trip),
            TripStartTimeRow(
              label: _formatStartLabel(context),
              onTap: _pickStartTime,
            ),
            Expanded(
              child: trip.hasSelection
                  ? _StopsList(
                      stops: stops,
                      scheduledTime: (i) => _scheduledTime(stops, i),
                      onReorder: trip.reorder,
                      onRemove: (id) => trip.removeById(id),
                      onCalendar: _addToCalendar,
                    )
                  : EmptyState(
                      icon: Icons.map_outlined,
                      iconSize: 56,
                      title: context.t('trip.itinerary.empty'),
                    ),
            ),
            if (trip.hasSelection) ...[
              TripAddAllToCalendarButton(onTap: () => _addAllToCalendar(stops)),
              TripViewOnMapButton(onTap: () => TripMapView.push(context)),
            ],
          ],
        ),
      ),
    );
  }
}

// ── App bar ────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  const _AppBar({required this.trip});

  final TripViewModel trip;

  @override
  Widget build(BuildContext context) {
    final hasTitle = trip.title != null && trip.title!.trim().isNotEmpty;
    final hasSubtitle =
        trip.subtitle != null && trip.subtitle!.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasTitle ? trip.title! : context.t('trip.itinerary.title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (hasSubtitle)
                  Text(
                    trip.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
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

// ── Stops list ─────────────────────────────────────────────────────────────

class _StopsList extends StatelessWidget {
  const _StopsList({
    required this.stops,
    required this.scheduledTime,
    required this.onReorder,
    required this.onRemove,
    required this.onCalendar,
  });

  final List<MapPlace> stops;
  final DateTime Function(int index) scheduledTime;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(String id) onRemove;
  final Future<void> Function(MapPlace stop, DateTime scheduledTime) onCalendar;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      itemCount: stops.length,
      onReorder: onReorder,
      proxyDecorator: (child, index, animation) =>
          Material(color: Colors.transparent, child: child),
      itemBuilder: (context, index) {
        final stop = stops[index];
        final time = scheduledTime(index);
        return TripStopCard(
          key: ValueKey(stop.id),
          stop: stop,
          index: index,
          scheduledTime: time,
          onRemove: () => onRemove(stop.id),
          onCalendar: () => onCalendar(stop, time),
        );
      },
    );
  }
}
