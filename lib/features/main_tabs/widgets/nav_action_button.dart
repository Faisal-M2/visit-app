import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Hover-aware circular icon button used in the desktop nav bar's right-hand
/// action cluster (favorites, tickets, search, language).
///
/// Used by [DesktopNavBar] in
/// `lib/features/main_tabs/widgets/desktop_nav_bar.dart`.
class NavActionButton extends StatefulWidget {
  const NavActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<NavActionButton> createState() => _NavActionButtonState();
}

class _NavActionButtonState extends State<NavActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: _hovered
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(
              widget.icon,
              size: 20,
              color: _hovered ? AppColors.primaryText : AppColors.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}
