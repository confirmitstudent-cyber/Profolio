// lib/presentation/screens/main/main_scaffold.dart

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final _screens = const [
    DashboardScreen(),
    _TransactionsScreen(),
    _WalletsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.navyMid : AppColors.lightCard,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.navyBorder : AppColors.lightBorder,
              width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_rounded,        label: 'Home',     index: 0, current: _currentIndex, onTap: _setIndex),
                _NavItem(icon: Icons.receipt_long_rounded,label: 'History',  index: 1, current: _currentIndex, onTap: _setIndex),
                _NavItem(icon: Icons.account_balance_wallet_rounded, label: 'Wallets', index: 2, current: _currentIndex, onTap: _setIndex),
                _NavItem(icon: Icons.person_rounded,      label: 'Profile',  index: 3, current: _currentIndex, onTap: _setIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setIndex(int i) => setState(() => _currentIndex = i);
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, current;
  final void Function(int) onTap;

  const _NavItem({
    required this.icon, required this.label, required this.index,
    required this.current, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
              color: selected ? AppColors.gold : AppColors.lightSubtext,
              size: 22),
            const SizedBox(height: 4),
            Text(label,
              style: TextStyle(
                color: selected ? AppColors.gold : AppColors.lightSubtext,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                fontFamily: 'Sora')),
          ],
        ),
      ),
    );
  }
}

class _TransactionsScreen extends StatelessWidget {
  const _TransactionsScreen();
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Transaction History')),
        body: const Center(child: Text('Full transaction list with filters')));
}

class _WalletsScreen extends StatelessWidget {
  const _WalletsScreen();
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Wallets')),
        body: const Center(child: Text('Wallet management screen')));
}
