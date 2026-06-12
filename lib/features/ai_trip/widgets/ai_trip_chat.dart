import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// AiChatHistory — stacked list of chat bubbles
// ─────────────────────────────────────────────────────────────

/// Vertical list of chat bubbles for the AI Trip refine-by-chat history.
/// Used by [AiTripView] below the suggestion card.
class AiChatHistory extends StatelessWidget {
  const AiChatHistory({super.key, required this.messages});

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

// ─────────────────────────────────────────────────────────────
// _ChatBubble — single user/assistant message bubble
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// AiChatInput — bottom text field with send button / spinner
// ─────────────────────────────────────────────────────────────

/// Chat input bar pinned to the bottom of the AI Trip page: a text field plus
/// a send button that swaps to a spinner while a request is in flight.
class AiChatInput extends StatelessWidget {
  const AiChatInput({
    super.key,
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

// ─────────────────────────────────────────────────────────────
// AiThinkingIndicator — animated "AI is thinking" bubble
// ─────────────────────────────────────────────────────────────

/// An animated "AI is thinking" bubble: a sparkle, a label, and three dots
/// that bounce in sequence while a suggestion is being generated.
class AiThinkingIndicator extends StatefulWidget {
  const AiThinkingIndicator({super.key});

  @override
  State<AiThinkingIndicator> createState() => _AiThinkingIndicatorState();
}

class _AiThinkingIndicatorState extends State<AiThinkingIndicator>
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

// ─────────────────────────────────────────────────────────────
// AiAnimatedResult — pop-in wrapper replayed on each new revision
// ─────────────────────────────────────────────────────────────

/// Pops the result card in (fade + scale-with-overshoot) on first appearance
/// and every time [revision] changes — so a refined result is visibly new.
class AiAnimatedResult extends StatefulWidget {
  const AiAnimatedResult({
    super.key,
    required this.revision,
    required this.child,
  });

  final int revision;
  final Widget child;

  @override
  State<AiAnimatedResult> createState() => _AiAnimatedResultState();
}

class _AiAnimatedResultState extends State<AiAnimatedResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  )..forward();

  @override
  void didUpdateWidget(covariant AiAnimatedResult oldWidget) {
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

// ─────────────────────────────────────────────────────────────
// AiSourceBadge — live-AI vs offline-fallback indicator pill
// ─────────────────────────────────────────────────────────────

/// Shows whether the visible suggestion came from the live AI (Claude) or the
/// on-device fallback matcher — makes the engine obvious while testing.
class AiSourceBadge extends StatelessWidget {
  const AiSourceBadge({super.key, required this.usedFallback});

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
            usedFallback ? Icons.cloud_off_rounded : Icons.auto_awesome_rounded,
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
