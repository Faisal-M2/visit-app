import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/view/trip_l10n.dart';
import 'package:visit_app/features/trip/view/trip_results_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_builder_viewmodel.dart';

/// Entry point for the Trip Builder. Owns the quiz view model so the intro,
/// the questions, and the results all share one state without re-pushing routes.
class TripBuilderView extends StatelessWidget {
  const TripBuilderView({super.key, this.startAtQuiz = false});

  /// When true, skips the intro screen and starts directly at the questions.
  final bool startAtQuiz;

  /// Pushes the Trip Builder onto the navigator.
  static Future<void> push(BuildContext context, {bool startAtQuiz = false}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripBuilderView(startAtQuiz: startAtQuiz),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read the locale here (in build, where listening is fine) and close over
    // it — reading context.locale inside `create` would listen to an
    // InheritedWidget in a lifecycle that never updates.
    final locale = context.locale.languageCode;
    return ChangeNotifierProvider(
      create: (_) => TripBuilderViewModel(locale: locale),
      child: _TripBuilderBody(startAtQuiz: startAtQuiz),
    );
  }
}

enum _Phase { intro, quiz, results }

class _TripBuilderBody extends StatefulWidget {
  const _TripBuilderBody({this.startAtQuiz = false});

  final bool startAtQuiz;

  @override
  State<_TripBuilderBody> createState() => _TripBuilderBodyState();
}

class _TripBuilderBodyState extends State<_TripBuilderBody> {
  late _Phase _phase = widget.startAtQuiz ? _Phase.quiz : _Phase.intro;

  Future<void> _finish() async {
    final vm = context.read<TripBuilderViewModel>();
    await vm.generate();
    if (!mounted) return;
    setState(() => _phase = _Phase.results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (_phase) {
            _Phase.intro => _IntroScreen(
              key: const ValueKey('intro'),
              onStart: () => setState(() => _phase = _Phase.quiz),
              onClose: () => Navigator.of(context).maybePop(),
            ),
            _Phase.quiz => _QuizScreen(
              key: const ValueKey('quiz'),
              onFinish: _finish,
              // When we started straight at the quiz (from the chooser), there
              // is no intro to go back to — pop to the chooser instead.
              onExit: widget.startAtQuiz
                  ? () => Navigator.of(context).maybePop()
                  : () => setState(() => _phase = _Phase.intro),
            ),
            _Phase.results => TripResultsScreen(
              key: const ValueKey('results'),
              onEditAnswers: () => setState(() => _phase = _Phase.quiz),
            ),
          },
        ),
      ),
    );
  }
}

// ── Intro ─────────────────────────────────────────────────────────────────

class _IntroScreen extends StatelessWidget {
  const _IntroScreen({super.key, required this.onStart, required this.onClose});

  final VoidCallback onStart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: onClose,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          const Spacer(),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            context.t('trip.intro.title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.t('trip.intro.subtitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const Spacer(),
          _PrimaryButton(label: context.t('trip.intro.start'), onTap: onStart),
        ],
      ),
    );
  }
}

// ── Quiz (single-page compact layout) ────────────────────────────────────────

class _QuizScreen extends StatelessWidget {
  const _QuizScreen({super.key, required this.onFinish, required this.onExit});

  final Future<void> Function() onFinish;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripBuilderViewModel>();

    return Column(
      children: [
        // Top bar: back/close + title.
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: onExit,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                context.t('trip.quiz.title'),
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        // All questions stacked in a single scroll.
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Companions (single-select)
                _QuizSection(
                  title: context.t('trip.q.companions.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TripCompanions.values.map((c) {
                      return _ChoiceChip(
                        label: companionsLabel(context, c),
                        selected: vm.answers.companions == c,
                        onTap: () => vm.setCompanions(c),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                // 2. Vibes (multi-select)
                _QuizSection(
                  title: context.t('trip.q.vibes.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TripVibe.values.map((v) {
                      return _ChoiceChip(
                        label: vibeLabel(context, v),
                        selected: vm.answers.vibes.contains(v),
                        onTap: () => vm.toggleVibe(v),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                // 3. Regions (multi-select, optional)
                _QuizSection(
                  title: context.t('trip.q.regions.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: vm.availableRegions().map((r) {
                      return _ChoiceChip(
                        label: regionChipLabel(context, r),
                        selected: vm.answers.regions.contains(r),
                        onTap: () => vm.toggleRegion(r),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                // 4. Budget (single-select)
                _QuizSection(
                  title: context.t('trip.q.budget.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BudgetTier.values.map((b) {
                      return _ChoiceChip(
                        label: budgetLabel(context, b),
                        selected: vm.answers.budget == b,
                        onTap: () => vm.setBudget(b),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                // 5. Duration (single-select)
                _QuizSection(
                  title: context.t('trip.q.duration.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TripDuration.values.map((d) {
                      return _ChoiceChip(
                        label: durationLabel(context, d),
                        selected: vm.answers.duration == d,
                        onTap: () => vm.setDuration(d),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                // 6. Timing (single-select)
                _QuizSection(
                  title: context.t('trip.q.timing.title'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TripTiming.values.map((t) {
                      return _ChoiceChip(
                        label: timingLabel(context, t),
                        selected: vm.answers.timing == t,
                        onTap: () => vm.setTiming(t),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Bottom "See my trips" button.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: _PrimaryButton(
            label: context.t('trip.quiz.seeResults'),
            enabled: vm.isComplete,
            onTap: () async => onFinish(),
          ),
        ),
      ],
    );
  }
}

/// A bold section title followed by its chip [child].
class _QuizSection extends StatelessWidget {
  const _QuizSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

// ── Shared building blocks ──────────────────────────────────────────────────

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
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
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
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
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
