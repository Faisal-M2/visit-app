import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_section_layout.dart';

/// Category ids whose circle shows a bundled brand image instead of a glyph.
const Map<String, String> _categoryIconAssets = {
  'seasons': 'assets/logos/path734.png',
  'history-heritage': 'assets/icons/hestore.png',
};

class HomeCategoryButtonGrid extends StatelessWidget {
  const HomeCategoryButtonGrid({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.isDesktop = false,
  });

  final String title;
  final List<HomeCategoryButton> items;
  final ValueChanged<HomeCategoryButton> onItemTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final labelFontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return SectionShell(
      title: title,
      child: GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 6 : 5,
          crossAxisSpacing: isDesktop ? 20 : 8,
          mainAxisSpacing: isDesktop ? 24 : 18,
          mainAxisExtent: isDesktop ? 110 : 96,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () => onItemTap(item),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                  // Some categories use a bundled brand image instead of a glyph.
                  child: _categoryIconAssets.containsKey(item.id)
                      ? Padding(
                          padding: const EdgeInsets.all(11),
                          child: Image.asset(
                            _categoryIconAssets[item.id]!,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Icon(item.icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ).copyWith(fontFamily: labelFontFamily),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
