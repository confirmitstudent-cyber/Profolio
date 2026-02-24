// lib/presentation/screens/profile/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/theme_controller.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth  = Get.find<AuthController>();
    final theme = Get.find<ThemeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Obx(() {
        final user = auth.user.value;
        if (user == null) return const Center(child: CircularProgressIndicator());

        return CustomScrollView(
          slivers: [
            // ── Profile Hero ───────────────────────────────
            SliverToBoxAdapter(
              child: _ProfileHero(
                user: user,
                isDark: isDark,
              ).animate().fadeIn(duration: 400.ms),
            ),

            // ── Verification Status Card ───────────────────
            if (!user.isVerified)
              SliverToBoxAdapter(
                child: _VerificationCard(isDark: isDark)
                    .animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
              ),

            // ── Settings ───────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text('Account', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),

            SliverToBoxAdapter(
              child: _SettingsGroup(
                isDark: isDark,
                items: [
                  _SettingsTile(
                    icon: Icons.person_rounded,
                    title: 'Edit Profile',
                    subtitle: user.isVerified ? null : 'Verification required',
                    locked: !user.isVerified,
                    onTap: user.isVerified
                        ? () => Get.toNamed('/edit-profile')
                        : () => Get.toNamed('/verify-email'),
                    isDark: isDark,
                  ),
                  _SettingsTile(
                    icon: Icons.lock_rounded,
                    title: 'Change Password',
                    locked: !user.isVerified,
                    onTap: user.isVerified
                        ? () => Get.toNamed('/change-password')
                        : () => Get.toNamed('/verify-email'),
                    isDark: isDark,
                  ),
                  _SettingsTile(
                    icon: Icons.currency_exchange_rounded,
                    title: 'Currency: ${user.defaultCurrency}',
                    locked: !user.isVerified,
                    onTap: user.isVerified ? () {} : () => Get.toNamed('/verify-email'),
                    isDark: isDark,
                  ),
                ],
              ).animate(delay: 200.ms).fadeIn(),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text('Preferences', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),

            SliverToBoxAdapter(
              child: _SettingsGroup(
                isDark: isDark,
                items: [
                  // Dark mode toggle (available to all)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.navyCard : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.lavender.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.dark_mode_rounded,
                            color: AppColors.lavender, size: 18),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(child: Text('Dark Mode',
                          style: TextStyle(fontFamily: 'Sora',
                            fontWeight: FontWeight.w500))),
                        Obx(() => Switch(
                          value: theme.isDark.value,
                          onChanged: (_) => theme.toggleTheme(),
                          activeColor: AppColors.gold,
                        )),
                      ],
                    ),
                  ),
                  _SettingsTile(
                    icon: Icons.notifications_rounded,
                    title: 'Notifications',
                    isDark: isDark,
                    onTap: () {},
                  ),
                ],
              ).animate(delay: 300.ms).fadeIn(),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: OutlinedButton(
                  onPressed: () {
                    Get.dialog(AlertDialog(
                      title: const Text('Sign Out'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(onPressed: Get.back, child: const Text('Cancel')),
                        TextButton(
                          onPressed: () { Get.back(); auth.logout(); },
                          child: const Text('Sign Out',
                            style: TextStyle(color: AppColors.error))),
                      ],
                    ));
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Sign Out', style: TextStyle(fontFamily: 'Sora',
                        fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ).animate(delay: 400.ms).fadeIn(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Profile Hero
// ─────────────────────────────────────────────────────────────
class _ProfileHero extends StatelessWidget {
  final dynamic user;
  final bool isDark;
  const _ProfileHero({required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 24, 20, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF111530), const Color(0xFF0A0E27)]
              : [const Color(0xFFE8EDF5), const Color(0xFFF4F6FB)],
        ),
      ),
      child: Column(
        children: [
          // Avatar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.navyCard,
                child: Text(
                  (user.displayName[0]).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.gold, fontSize: 36,
                    fontWeight: FontWeight.w700, fontFamily: 'Sora')),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                  border: Border.all(color: isDark ? AppColors.navyDeep : AppColors.lightBg, width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                  color: AppColors.navyDeep, size: 14),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(user.displayName, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(user.email, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.lightSubtext)),

          const SizedBox(height: 16),

          // Verified badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: user.isVerified
                  ? AppColors.success.withOpacity(0.15)
                  : AppColors.warning.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: user.isVerified
                    ? AppColors.success.withOpacity(0.4)
                    : AppColors.warning.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  user.isVerified
                      ? Icons.verified_rounded
                      : Icons.schedule_rounded,
                  color: user.isVerified ? AppColors.success : AppColors.warning,
                  size: 14),
                const SizedBox(width: 6),
                Text(
                  user.isVerified ? 'Verified Account' : 'Pending Verification',
                  style: TextStyle(
                    color: user.isVerified ? AppColors.success : AppColors.warning,
                    fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Sora')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final bool isDark;
  const _VerificationCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed('/verify-email'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gold.withOpacity(0.15),
              AppColors.goldDark.withOpacity(0.08),
            ]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.mark_email_unread_rounded,
              color: AppColors.gold, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Complete Verification',
                    style: TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w700,
                      fontSize: 14, fontFamily: 'Sora')),
                  Text('Tap to verify and unlock full access',
                    style: TextStyle(
                      color: AppColors.gold.withOpacity(0.7),
                      fontSize: 12, fontFamily: 'Sora')),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
              color: AppColors.gold, size: 14),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final bool isDark;
  final List<Widget> items;
  const _SettingsGroup({required this.isDark, required this.items});

  @override
  Widget build(BuildContext context) => Column(children: items);
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool locked;
  final bool isDark;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon, required this.title, required this.onTap,
    required this.isDark, this.subtitle, this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.navyCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.gold, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                    style: const TextStyle(fontFamily: 'Sora',
                      fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle!,
                      style: const TextStyle(
                        color: AppColors.lightSubtext,
                        fontSize: 11, fontFamily: 'Sora')),
                ],
              ),
            ),
            Icon(
              locked ? Icons.lock_rounded : Icons.arrow_forward_ios_rounded,
              color: locked ? AppColors.lightSubtext : AppColors.lightSubtext,
              size: locked ? 16 : 14),
          ],
        ),
      ),
    );
  }
}
