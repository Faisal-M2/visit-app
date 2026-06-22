import 'dart:io';

void main() {
  final files = [
    'lib/features/gamification/view/gamification_view.dart',
    'lib/features/gamification/widgets/achievement_badge.dart',
    'lib/features/gamification/widgets/mission_card.dart',
    'lib/features/gamification/widgets/reward_card.dart',
  ];

  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    
    var content = file.readAsStringSync();
    
    // Fix imports
    content = content.replaceAll(
      "import 'package:visit_app/core/constants/text_styles.dart';",
      ""
    );
    content = content.replaceAll(
      "import 'package:visit_app/core/widgets/app_bar_buttons.dart';",
      "import 'package:visit_app/core/widgets/app_bar_icon.dart';"
    );
    
    // Fix Colors
    content = content.replaceAll('AppColors.white', 'Colors.white');
    content = content.replaceAll('AppColors.black', 'Colors.black');
    content = content.replaceAll('AppColors.grey100', 'Colors.grey.shade100');
    content = content.replaceAll('AppColors.grey200', 'Colors.grey.shade200');
    content = content.replaceAll('AppColors.grey400', 'Colors.grey.shade400');
    content = content.replaceAll('AppColors.grey500', 'AppColors.secondaryText');
    content = content.replaceAll('AppColors.grey50', 'Colors.grey.shade50');
    content = content.replaceAll('AppColors.grey900', 'AppColors.primaryText');
    content = content.replaceAll('AppColors.green', 'AppColors.brandGreen');
    content = content.replaceAll('.withOpacity(', '.withValues(alpha: ');
    
    // Fix Widget References
    content = content.replaceAll('AppBarBackButton()', 'BackButton()');
    
    // Fix TextStyles
    content = content.replaceAll('TextStyles.h1', 'const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)');
    content = content.replaceAll('TextStyles.h3', 'const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)');
    content = content.replaceAll('TextStyles.h4', 'const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)');
    content = content.replaceAll('TextStyles.bodyMediumBold', 'const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)');
    content = content.replaceAll('TextStyles.bodyMedium', 'const TextStyle(fontSize: 14)');
    content = content.replaceAll('TextStyles.bodySmallBold', 'const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)');
    content = content.replaceAll('TextStyles.bodySmall', 'const TextStyle(fontSize: 12)');

    file.writeAsStringSync(content);
  }
}
