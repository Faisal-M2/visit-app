import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';
import 'package:visit_app/features/gamification/viewmodel/gamification_viewmodel.dart';

class GamificationGlobalListener extends StatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  const GamificationGlobalListener({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  @override
  State<GamificationGlobalListener> createState() =>
      _GamificationGlobalListenerState();
}

class _GamificationGlobalListenerState extends State<GamificationGlobalListener> {
  final List<GamificationUnlock> _queue = [];
  bool _isShowing = false;
  OverlayEntry? _overlayEntry;

  @override
  Widget build(BuildContext context) {
    // Watch the dependencies so this re-builds when they change
    final favs = context.watch<FavoritesViewModel>();
    final trips = context.watch<TripViewModel>();
    
    // Defer the evaluation so we don't block the build phase
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final gamification = context.read<GamificationViewModel>();
      final unlockedKeys = await gamification.evaluateProgress(
        favoritesCount: favs.favoriteDestinations.length + favs.favoriteEvents.length,
        tripsCount: trips.selectedCount,
      );

      if (unlockedKeys.isNotEmpty && mounted) {
        _queue.addAll(unlockedKeys);
        _showNext();
      }
    });

    return widget.child;
  }

  void _showNext() {
    if (_queue.isEmpty || _isShowing) return;
    
    final overlayState = widget.navigatorKey.currentState?.overlay;
    if (overlayState == null) return;

    _isShowing = true;
    final unlock = _queue.removeAt(0);

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return _RadiantPopup(
          unlock: unlock,
          onClose: () {
            _overlayEntry?.remove();
            _overlayEntry = null;
            _isShowing = false;
            // Check for next in queue
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showNext();
            });
          },
        );
      },
    );

    overlayState.insert(_overlayEntry!);
  }
}

class _RadiantPopup extends StatefulWidget {
  final GamificationUnlock unlock;
  final VoidCallback onClose;

  const _RadiantPopup({required this.unlock, required this.onClose});

  @override
  State<_RadiantPopup> createState() => _RadiantPopupState();
}

class _RadiantPopupState extends State<_RadiantPopup> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5)),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final headerText = widget.unlock.isAchievement
        ? 'gamification.newAchievement'.tr()
        : 'gamification.missionCompleted'.tr();
        
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.8), // Dark blurred background
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Glowing Circle Icon
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5D3BE8), Color(0xFF3F8CFF)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5D3BE8).withValues(alpha: 0.6),
                        blurRadius: 50,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      widget.unlock.icon,
                      size: 70,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                
                // Header
                Text(
                  headerText,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: const Color(0xFF3F8CFF),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3.0,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Title
                Text(
                  widget.unlock.titleKey.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Subtitle
                Text(
                  widget.unlock.subtitleKey.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 50),
                
                // Awesome Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: widget.onClose,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A4B82),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'gamification.awesome'.tr(),
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
