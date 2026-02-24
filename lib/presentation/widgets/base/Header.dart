  
  import 'package:flutter/material.dart';
  import 'package:flutter_animate/flutter_animate.dart';
import 'package:liyana_mart/core/theme/app_theme.dart';
  class Header extends StatelessWidget {
  final bool isDark;
  const Header({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            // ignore: deprecated_member_use
            color: AppColors.gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            // ignore: deprecated_member_use
            border: Border.all(color: AppColors.gold.withOpacity(0.3)),
          ),
          child: const Icon(Icons.person_add_alt_1_rounded,
              color: AppColors.gold, size: 26),
        ).animate().scale(
          begin: const Offset(0.7, 0.7),
          end: const Offset(1, 1),
          duration: 400.ms,
          curve: Curves.elasticOut,
        ),
        const SizedBox(height: 20),

        Text(
          'Create Account',
          style: Theme.of(context).textTheme.displayMedium,
        ).animate(delay: 80.ms).fadeIn().slideX(begin: -0.1),

        const SizedBox(height: 8),

        Text(
          'Join Xpensio and take control of\nyour finances today.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.lightSubtext, height: 1.6),
        ).animate(delay: 120.ms).fadeIn(),
      ],
    );
  }
}