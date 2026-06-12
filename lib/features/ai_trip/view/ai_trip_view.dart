import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/empty_state.dart';
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';
import 'package:visit_app/features/ai_trip/widgets/ai_suggestion_card.dart';
import 'package:visit_app/features/ai_trip/widgets/ai_trip_chat.dart';
import 'package:visit_app/features/ai_trip/widgets/ai_trip_form.dart';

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
                    AiFormSection(vm: vm),
                    const SizedBox(height: 20),
                    AiPrimaryButton(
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
                      AiSourceBadge(usedFallback: vm.usedFallback),
                      const SizedBox(height: 10),
                      AiAnimatedResult(
                        revision: vm.suggestionRevision,
                        child: AiSuggestionCard(suggestion: vm.suggestion!),
                      ),
                    ] else if (!vm.isLoading &&
                        vm.messages.isEmpty &&
                        vm.suggestion == null) ...[
                      const SizedBox(height: 24),
                      EmptyState(
                        padding: const EdgeInsets.all(16),
                        title: context.t('aiTrip.emptyHint'),
                        titleStyle: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                    if (vm.messages.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      AiChatHistory(messages: vm.messages),
                    ],
                    // Thinking indicator sits at the bottom (where the chat is)
                    // so it's visible on every request, not just the first.
                    if (vm.isLoading) ...[
                      const SizedBox(height: 16),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AiThinkingIndicator(),
                      ),
                    ],
                    // Extra bottom padding so the chat input isn't hidden.
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            // Chat input (always visible at the bottom)
            AiChatInput(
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
