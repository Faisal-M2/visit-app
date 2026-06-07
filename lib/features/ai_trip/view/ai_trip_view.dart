import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/model/trip.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/view/trip_l10n.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// Full-screen AI Trip Agent page.
///
/// Provides a guided form (areas, budget, interests, location) and a
/// chat-to-refine interface below the results cards.
class AiTripView extends StatelessWidget {
  const AiTripView({super.key, this.showBackButton = true});

  /// Whether to show the back arrow in the header. False when embedded as a
  /// bottom-nav tab (there's nothing to pop), true when pushed as a page.
  final bool showBackButton;

  /// Pushes the AI Trip page onto the navigator.
  static Future<void> push(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AiTripView()));
  }

  @override
  Widget build(BuildContext context) {
    // The view model is a GLOBAL provider (registered in app.dart) so the chat
    // and current suggestion persist when the user navigates away and back.
    return _AiTripBody(showBackButton: showBackButton);
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _AiTripBody extends StatefulWidget {
  const _AiTripBody({required this.showBackButton});

  final bool showBackButton;

  @override
  State<_AiTripBody> createState() => _AiTripBodyState();
}

class _AiTripBodyState extends State<_AiTripBody> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _player = AudioPlayer();
  int _seenRevision = 0;

  /// Scrolls to the bottom so the latest message + the thinking indicator are
  /// always in view (the indicator otherwise sits above the fold during chat).
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  /// Plays a short chime + haptic the moment a new suggestion appears, so the
  /// user notices the result changed (especially after a chat refinement).
  Future<void> _notifyResultChanged() async {
    HapticFeedback.mediumImpact();
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/result.wav'));
    } catch (_) {
      // Audio is best-effort; ignore platforms/devices that can't play it.
    }
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the global view model's locale in sync with the app locale, without
    // notifying during build.
    final locale = context.locale.languageCode;
    final vm = context.read<AiTripViewModel>();
    if (vm.locale != locale) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) vm.setLocale(locale);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AiTripViewModel>();

    // Fire feedback once per new result, and scroll it into view.
    if (vm.suggestionRevision != _seenRevision) {
      _seenRevision = vm.suggestionRevision;
      if (vm.suggestion != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _notifyResultChanged();
        });
      }
      _scrollToBottom();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _Header(showBackButton: widget.showBackButton),
            // Main scrollable content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormSection(vm: vm),
                    const SizedBox(height: 20),
                    _PrimaryButton(
                      label: context.t('aiTrip.suggest'),
                      loading: vm.isLoading,
                      onTap: vm.isLoading ? null : vm.suggestTrips,
                    ),
                    if (vm.locationError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        vm.locationError!,
                        style: const TextStyle(
                          color: AppColors.categoryCoral,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (vm.suggestion != null) ...[
                      const SizedBox(height: 24),
                      _SourceBadge(usedFallback: vm.usedFallback),
                      const SizedBox(height: 10),
                      _AnimatedResult(
                        revision: vm.suggestionRevision,
                        child: _SuggestionCard(suggestion: vm.suggestion!),
                      ),
                    ] else if (!vm.isLoading &&
                        vm.messages.isEmpty &&
                        vm.suggestion == null) ...[
                      const SizedBox(height: 24),
                      _EmptyHint(),
                    ],
                    if (vm.messages.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _ChatHistory(messages: vm.messages),
                    ],
                    // Thinking indicator sits at the bottom (where the chat is)
                    // so it's visible on every request, not just the first.
                    if (vm.isLoading) ...[
                      const SizedBox(height: 16),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _ThinkingIndicator(),
                      ),
                    ],
                    // Extra bottom padding so the chat input isn't hidden.
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            // Chat input (always visible at the bottom)
            _ChatInput(
              controller: _chatController,
              loading: vm.isLoading,
              onSend: () {
                final text = _chatController.text.trim();
                if (text.isEmpty) return;
                _chatController.clear();
                context.read<AiTripViewModel>().sendMessage(text);
                _scrollToBottom();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({this.showBackButton = true});

  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
      child: Row(
        children: [
          if (showBackButton)
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.primaryText,
              ),
            )
          else
            const SizedBox(width: 16),
          const SizedBox(width: 4),
          Text(
            context.t('aiTrip.title'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.smart_toy_rounded,
            color: AppColors.fuchsia,
            size: 22,
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ── Form section ──────────────────────────────────────────────────────────────

class _FormSection extends StatelessWidget {
  const _FormSection({required this.vm});

  final AiTripViewModel vm;

  @override
  Widget build(BuildContext context) {
    final availableRegions = vm.availableRegions();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Areas
        if (availableRegions.isNotEmpty) ...[
          _SectionLabel(context.t('aiTrip.areas')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: availableRegions.map((r) {
              return _Chip(
                label: regionChipLabel(context, r),
                selected: vm.regions.contains(r),
                onTap: () => vm.toggleRegion(r),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
        // Budget
        _SectionLabel(context.t('aiTrip.budget')),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BudgetTier.values.map((b) {
            return _Chip(
              label: budgetLabel(context, b),
              selected: vm.budget == b,
              onTap: () => vm.setBudget(vm.budget == b ? null : b),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Interests
        _SectionLabel(context.t('aiTrip.interests')),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TripVibe.values.map((v) {
            return _Chip(
              label: vibeLabel(context, v),
              selected: vm.interests.contains(v),
              onTap: () => vm.toggleInterest(v),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Use my location toggle
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: SwitchListTile(
            value: vm.useMyLocation,
            onChanged: vm.setUseMyLocation,
            title: Text(
              context.t('aiTrip.useLocation'),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            secondary: const Icon(
              Icons.my_location_rounded,
              color: AppColors.fuchsia,
              size: 20,
            ),
            activeThumbColor: AppColors.fuchsia,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Suggestion card ───────────────────────────────────────────────────────────

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});

  final TripSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    // Prefer AI-provided title over the generic pattern.
    final title = suggestion.aiTitle?.isNotEmpty == true
        ? suggestion.aiTitle!
        : suggestionTitle(context, suggestion);
    final subtitle = suggestion.aiSubtitle?.isNotEmpty == true
        ? suggestion.aiSubtitle!
        : variantSubtitle(context, suggestion.kind);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon header (replaces the hero image).
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final p in suggestion.stops) ...[
                  _StopRow(place: p),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MetaPill(
                      icon: Icons.place_rounded,
                      text: context.t(
                        'trip.results.stops',
                        namedArgs: {'count': '${suggestion.stops.length}'},
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MetaPill(
                      icon: Icons.payments_outlined,
                      text: suggestion.budget <= 0
                          ? context.t('map.free')
                          : '~${suggestion.budget.toStringAsFixed(0)} SAR',
                    ),
                    const SizedBox(width: 8),
                    _MetaPill(
                      icon: Icons.schedule_rounded,
                      text: formatVisitDuration(context, suggestion.minutes),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _applyTrip(context, title, subtitle),
                    icon: const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(context.t('aiTrip.addToTrip')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _applyTrip(BuildContext context, String title, String subtitle) {
    context.read<TripViewModel>().applyTrip(
      Trip(
        title: title,
        subtitle: subtitle,
        stops: suggestion.stops,
        source: TripSource.ai,
      ),
    );
    // Open the My-trip itinerary page. The AI page stays underneath (its chat
    // is preserved by the global view model), so Back returns to refine more.
    TripItineraryView.push(context);
  }
}

// ── Chat history ──────────────────────────────────────────────────────────────

class _ChatHistory extends StatelessWidget {
  const _ChatHistory({required this.messages});

  final List<AiChatMessage> messages;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in messages) ...[
          _ChatBubble(message: m),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser
              ? AppColors.fuchsia.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUser ? AppColors.fuchsia : AppColors.border,
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isUser ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

// ── Chat input ────────────────────────────────────────────────────────────────

class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.loading,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !loading,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: context.t('aiTrip.inputHint'),
                hintStyle: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.fuchsia),
                ),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: loading
                ? const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.fuchsia,
                        ),
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: onSend,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.fuchsia,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Shared primitives ─────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.primaryText,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

/// Chip widget matching the visual style of `_ChoiceChip` in trip_builder_view.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.fuchsia.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppColors.fuchsia : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.fuchsia,
          disabledBackgroundColor: AppColors.surface,
          foregroundColor: Colors.white,
          disabledForegroundColor: AppColors.mutedText,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}

/// An animated "AI is thinking" bubble: a sparkle, a label, and three dots
/// that bounce in sequence while a suggestion is being generated.
class _ThinkingIndicator extends StatefulWidget {
  const _ThinkingIndicator();

  @override
  State<_ThinkingIndicator> createState() => _ThinkingIndicatorState();
}

class _ThinkingIndicatorState extends State<_ThinkingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.fuchsia.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fuchsia.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: AppColors.fuchsia,
            ),
            const SizedBox(width: 10),
            Text(
              context.t('aiTrip.thinking'),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    // Each dot bounces with a staggered phase.
                    final phase = (_controller.value + i * 0.18) % 1.0;
                    final lift = math.sin(phase * math.pi).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Transform.translate(
                        offset: Offset(0, -4 * lift),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.fuchsia.withValues(
                              alpha: 0.5 + 0.5 * lift,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Pops the result card in (fade + scale-with-overshoot) on first appearance
/// and every time [revision] changes — so a refined result is visibly new.
class _AnimatedResult extends StatefulWidget {
  const _AnimatedResult({required this.revision, required this.child});

  final int revision;
  final Widget child;

  @override
  State<_AnimatedResult> createState() => _AnimatedResultState();
}

class _AnimatedResultState extends State<_AnimatedResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  )..forward();

  @override
  void didUpdateWidget(covariant _AnimatedResult oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Shows whether the visible suggestion came from the live AI (Claude) or the
/// on-device fallback matcher — makes the engine obvious while testing.
class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.usedFallback});

  final bool usedFallback;

  @override
  Widget build(BuildContext context) {
    final color = usedFallback ? AppColors.mutedText : AppColors.fuchsia;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            usedFallback
                ? Icons.cloud_off_rounded
                : Icons.auto_awesome_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            usedFallback ? 'Offline suggestion' : 'AI suggestion',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.t('aiTrip.emptyHint'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

// ── Card sub-widgets ──────────────────────────────────────────────────────────

class _StopRow extends StatelessWidget {
  const _StopRow({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final category = mapCategoryLabel(context, place.category);
    return Row(
      children: [
        const Icon(Icons.circle, size: 6, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: place.name,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: '  ·  $category',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 10),
        _StopThumb(place: place),
      ],
    );
  }
}

/// Small rounded thumbnail shown on the trailing side of each stop row. Falls
/// back to the category icon when the place has no usable photo.
class _StopThumb extends StatelessWidget {
  const _StopThumb({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage =
        place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;

    Widget fallback() => Container(
      color: style.color.withValues(alpha: 0.18),
      child: Icon(style.icon, color: style.color, size: 18),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 38,
        height: 38,
        child: hasImage
            ? Image.network(
                place.imageUrl!.trim(),
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.low,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => fallback(),
              )
            : fallback(),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.secondaryText),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
