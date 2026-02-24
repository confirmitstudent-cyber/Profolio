// lib/presentation/widgets/dialogs/verification_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_theme.dart';

class VerificationBottomSheet extends StatelessWidget {
  const VerificationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.navyCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.navyBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                // Lock icon with gold glow
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withOpacity(0.12),
                      ),
                    ),
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withOpacity(0.2),
                      ),
                    ),
                    const Icon(Icons.lock_rounded, color: AppColors.gold, size: 30),
                  ],
                ),

                const SizedBox(height: 24),

                Text(
                  'Premium Feature Locked',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Verify your email address to unlock the ability to add, edit and delete expenses. It only takes 30 seconds!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.lightSubtext, height: 1.6),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Verify now button
                ElevatedButton(
                  onPressed: () {
                    Get.back();
                    Get.toNamed('/verify-email');
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_rounded, size: 18),
                      const SizedBox(width: 8),
                      const Text('Verify Email Now'),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Cancel
                TextButton(
                  onPressed: Get.back,
                  child: Text('Maybe Later',
                    style: TextStyle(
                      color: AppColors.lightSubtext,
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
