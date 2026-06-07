import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/service/calendar_service.dart';
import 'package:visit_app/features/trip/view/trip_map_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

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
            _SummaryRow(trip: trip),
            _StartTimeRow(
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
                  : _EmptyState(),
            ),
            if (trip.hasSelection) ...[
              _AddAllToCalendarButton(onTap: () => _addAllToCalendar(stops)),
              _ViewOnMapButton(onTap: () => TripMapView.push(context)),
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

// ── Summary row ────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.trip});

  final TripViewModel trip;

  @override
  Widget build(BuildContext context) {
    final budgetLabel = trip.tripBudget <= 0
        ? context.t('map.free')
        : '~${trip.tripBudget.toStringAsFixed(0)} SAR';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _SummaryItem(
            icon: Icons.place_rounded,
            value: '${trip.selectedCount}',
            label: context.t('map.estPlaces'),
          ),
          _divider(),
          _SummaryItem(
            icon: Icons.payments_outlined,
            value: budgetLabel,
            label: context.t('map.estBudget'),
          ),
          _divider(),
          _SummaryItem(
            icon: Icons.schedule_rounded,
            value: formatVisitDuration(context, trip.tripMinutes),
            label: context.t('map.estTime'),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 32,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.border,
  );
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: AppColors.secondaryText),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Start-time row ─────────────────────────────────────────────────────────

class _StartTimeRow extends StatelessWidget {
  const _StartTimeRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: AppColors.fuchsia,
              ),
              const SizedBox(width: 10),
              Text(
                context.t('trip.itinerary.startTime'),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.edit_rounded,
                size: 15,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ),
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
        return _StopCard(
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

class _StopCard extends StatelessWidget {
  const _StopCard({
    super.key,
    required this.stop,
    required this.index,
    required this.scheduledTime,
    required this.onRemove,
    required this.onCalendar,
  });

  final MapPlace stop;
  final int index;
  final DateTime scheduledTime;
  final VoidCallback onRemove;
  final VoidCallback onCalendar;

  String _formatTime(DateTime dt) {
    final tod = TimeOfDay(hour: dt.hour, minute: dt.minute);
    final h = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final m = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(stop.category);
    final hasImage = stop.imageUrl != null && stop.imageUrl!.trim().isNotEmpty;
    final categoryLabel = mapCategoryLabel(context, stop.category);
    final region = regionLabel(context, stop.region);
    final duration = formatVisitDuration(context, stop.avgVisitMinutes);
    final priceLabel = stop.priceFrom <= 0
        ? context.t('map.free')
        : '${stop.priceFrom.toStringAsFixed(0)} SAR';
    final timeLabel = _formatTime(scheduledTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Thumbnail or number badge
          Padding(
            padding: const EdgeInsets.all(12),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: Image.network(
                        stop.imageUrl!,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            _CategoryFallback(style: style, size: 54),
                      ),
                    ),
                  )
                : _NumberBadge(
                    number: index + 1,
                    color: style.color,
                    icon: style.icon,
                  ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$categoryLabel · $region · $timeLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _MiniChip(
                        icon: Icons.payments_outlined,
                        label: priceLabel,
                      ),
                      const SizedBox(width: 6),
                      _MiniChip(icon: Icons.schedule_rounded, label: duration),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Action buttons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CalendarAddButton(onTap: onCalendar),
              IconButton(
                onPressed: onRemove,
                tooltip: context.t('trip.itinerary.remove'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
          // Drag handle (ReorderableListView uses this for reorder on mobile)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ReorderableDragStartListener(
              index: index,
              child: const Icon(
                Icons.drag_handle_rounded,
                color: AppColors.mutedText,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({
    required this.number,
    required this.color,
    required this.icon,
  });

  final int number;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          Positioned(
            bottom: 3,
            right: 5,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFallback extends StatelessWidget {
  const _CategoryFallback({required this.style, required this.size});

  final MapCategoryStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: style.color.withValues(alpha: 0.25),
      child: Icon(style.icon, color: style.color, size: size * 0.45),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.mutedText),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_outlined, size: 56, color: AppColors.border),
            const SizedBox(height: 16),
            Text(
              context.t('trip.itinerary.empty'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Per-stop "add to calendar" button (clearly tappable) ─────────────────────

class _CalendarAddButton extends StatelessWidget {
  const _CalendarAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.t('trip.itinerary.addToCalendar'),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, right: 2),
        child: Material(
          color: AppColors.fuchsia,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Bottom buttons ───────────────────────────────────────────────────────────

class _AddAllToCalendarButton extends StatelessWidget {
  const _AddAllToCalendarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.fuchsia,
            side: const BorderSide(color: AppColors.fuchsia, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.event_available_rounded, size: 20),
          label: Text(
            context.t('trip.itinerary.addAllToCalendar'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _ViewOnMapButton extends StatelessWidget {
  const _ViewOnMapButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.fuchsia,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.map_rounded, size: 20),
          label: Text(
            context.t('trip.itinerary.viewOnMap'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
