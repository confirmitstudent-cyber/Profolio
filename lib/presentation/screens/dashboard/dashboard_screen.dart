// lib/presentation/screens/dashboard/dashboard_screen.dart

import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:liyana_mart/data/models/user_model.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/expense_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/cards/glass_card.dart';
import '../../widgets/dialogs/verification_bottom_sheet.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth    = Get.find<AuthController>();
    final expense = Get.find<ExpenseController>();
    final isDark  = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.navyDeep : AppColors.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Sliver App Bar ──────────────────────────────────
          SliverToBoxAdapter(
            child: _DashboardHeader(auth: auth, isDark: isDark),
          ),

          // ── Balance Hero Card ────────────────────────────────
          SliverToBoxAdapter(
            child: Obx(() => _BalanceHeroCard(
              total: expense.totalThisMonth,
              currency: auth.user.value?.defaultCurrency ?? 'BDT',
              isDark: isDark,
            )).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          ),

          // ── Verification Banner ──────────────────────────────
          SliverToBoxAdapter(
            child: Obx(() {
              if (auth.isVerified) return const SizedBox.shrink();
              return _VerificationBanner(isDark: isDark);
            }),
          ),

          // ── Weekly Chart ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Obx(() => _WeeklyChart(
              data: expense.dailyData,
              isDark: isDark,
            )).animate(delay: 200.ms).fadeIn(duration: 400.ms),
          ),

          // ── Category Breakdown ───────────────────────────────
          SliverToBoxAdapter(
            child: Obx(() => _CategoryList(
              categories: expense.categoryBreakdown,
              currency: auth.user.value?.defaultCurrency ?? 'BDT',
              isDark: isDark,
            )).animate(delay: 300.ms).fadeIn(duration: 400.ms),
          ),

          // ── Recent Expenses ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text('Recent Expenses',
                style: Theme.of(context).textTheme.titleLarge),
            ),
          ),

          Obx(() {
            if (expense.isLoading.value) {
              return const SliverToBoxAdapter(child: _ShimmerList());
            }
            if (expense.expenses.isEmpty) {
              return const SliverToBoxAdapter(child: _EmptyState());
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _ExpenseListTile(
                  expense: expense.expenses[i],
                  currency: auth.user.value?.defaultCurrency ?? 'BDT',
                  isDark: isDark,
                ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideX(begin: 0.1),
                childCount: expense.expenses.take(10).length,
              ),
            );
          }),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ════════════════════════════════════════════════════════
      //  FAB — locked for unverified users
      // ════════════════════════════════════════════════════════
      floatingActionButton: Obx(() => _AddExpenseFAB(
        isVerified: auth.isVerified,
        isDark: isDark,
      )),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Dashboard Header
// ─────────────────────────────────────────────────────────────
class _DashboardHeader extends StatelessWidget {
  final AuthController auth;
  final bool isDark;
  const _DashboardHeader({required this.auth, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good ${_greeting()}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.lightSubtext : AppColors.lightSubtext)),
                const SizedBox(height: 4),
                Text(auth.user.value?.displayName ?? 'User',
                  style: Theme.of(context).textTheme.headlineMedium),
              ],
            )),
          ),

          // Theme toggle
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: AppColors.gold),
            onPressed: () {},
          ),

          // Avatar
          Obx(() => CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.navyCard,
            backgroundImage: auth.user.value?.profileImageUrl != 'default_avatar.png'
                ? NetworkImage(auth.user.value?.profileImageUrl ?? '')
                : null,
            child: auth.user.value?.profileImageUrl == 'default_avatar.png'
                ? Text(
                    (auth.user.value?.displayName ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 16),
                  )
                : null,
          )),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning ☀️';
    if (h < 17) return 'Afternoon 🌤️';
    return 'Evening 🌙';
  }
}

// ─────────────────────────────────────────────────────────────
//  Balance Hero Card — glassmorphic premium style
// ─────────────────────────────────────────────────────────────
class _BalanceHeroCard extends StatelessWidget {
  final double total;
  final String currency;
  final bool isDark;
  const _BalanceHeroCard({required this.total, required this.currency, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      height: 180,
      child: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A2150), Color(0xFF0D1235)],
              ),
              border: Border.all(color: AppColors.navyBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),

          // Decorative gold circle
          Positioned(
            right: -30, top: -30,
            child: Container(
              width: 150, height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            right: 20, bottom: -20,
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withOpacity(0.04),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.account_balance_wallet_rounded,
                    color: AppColors.gold, size: 18),
                  const SizedBox(width: 8),
                  Text('Total Spent This Month',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.gold.withOpacity(0.8))),
                ]),
                const Spacer(),
                Text(
                  '${_symbol(currency)} ${NumberFormat('#,##0.00').format(total)}',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                    fontFamily: 'Sora',
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.glassDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Text(
                    DateFormat('MMMM yyyy').format(DateTime.now()),
                    style: const TextStyle(
                      color: AppColors.white, fontSize: 12,
                      fontFamily: 'Sora', fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _symbol(String code) {
    const map = {'BDT': '৳', 'USD': '\$', 'EUR': '€', 'GBP': '£', 'INR': '₹'};
    return map[code] ?? code;
  }
}

// ─────────────────────────────────────────────────────────────
//  Verification Banner
// ─────────────────────────────────────────────────────────────
class _VerificationBanner extends StatelessWidget {
  final bool isDark;
  const _VerificationBanner({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed('/verify-email'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.warning.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warning.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_outlined, color: AppColors.warning, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Email not verified',
                    style: const TextStyle(
                      color: AppColors.warning, fontWeight: FontWeight.w600,
                      fontSize: 13, fontFamily: 'Sora')),
                  Text('Verify to add, edit & delete expenses',
                    style: TextStyle(
                      color: AppColors.warning.withOpacity(0.7),
                      fontSize: 11, fontFamily: 'Sora')),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
              color: AppColors.warning, size: 14),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Weekly Spending Chart
// ─────────────────────────────────────────────────────────────
class _WeeklyChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final bool isDark;
  const _WeeklyChart({required this.data, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.navyCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spending Trend', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: data.isEmpty
                ? const Center(child: Text('No data yet',
                    style: TextStyle(color: AppColors.lightSubtext)))
                : LineChart(_buildChart()),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChart() {
    final spots = data.asMap().entries.map((e) {
      final amount = double.tryParse(e.value['daily_total']?.toString() ?? '0') ?? 0;
      return FlSpot(e.key.toDouble(), amount);
    }).toList();

    final maxY = spots.isEmpty ? 1000.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.3;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(
          color: AppColors.navyBorder.withOpacity(0.5),
          strokeWidth: 1,
          dashArray: [4, 4],
        ),
      ),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: data.length > 7 ? (data.length / 7).ceilToDouble() : 1,
            getTitlesWidget: (v, _) {
              final idx = v.toInt();
              if (idx >= 0 && idx < data.length) {
                final day = data[idx]['day']?.toString() ?? '';
                if (day.length >= 10) {
                  return Text(day.substring(8),
                    style: const TextStyle(color: AppColors.lightSubtext, fontSize: 10));
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (data.length - 1).toDouble().clamp(0, double.infinity),
      minY: 0,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.4,
          color: AppColors.gold,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
              radius: 4,
              color: AppColors.gold,
              strokeWidth: 2,
              strokeColor: AppColors.navyDeep,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.gold.withOpacity(0.25),
                AppColors.gold.withOpacity(0.0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Category Breakdown
// ─────────────────────────────────────────────────────────────
class _CategoryList extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final String currency;
  final bool isDark;
  const _CategoryList({required this.categories, required this.currency, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text('By Category', style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (ctx, i) {
              final cat    = categories[i];
              final color  = _hexToColor(cat['color'] ?? '#FFB81C');
              final total  = double.tryParse(cat['total'].toString()) ?? 0;
              return _CategoryChip(
                icon: cat['icon'] ?? '💰',
                name: cat['name'] ?? '',
                amount: total,
                color: color,
                currency: currency,
                isDark: isDark,
              );
            },
          ),
        ),
      ],
    );
  }

  Color _hexToColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.gold;
    }
  }
}

class _CategoryChip extends StatelessWidget {
  final String icon, name, currency;
  final double amount;
  final Color color;
  final bool isDark;
  const _CategoryChip({
    required this.icon, required this.name, required this.amount,
    required this.color, required this.currency, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const Spacer(),
          Text(name,
            style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w500,
              color: isDark ? AppColors.white : AppColors.lightText,
              fontFamily: 'Sora'),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${NumberFormat('#,##0').format(amount)}',
            style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: color, fontFamily: 'Sora')),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Expense List Tile
// ─────────────────────────────────────────────────────────────
class _ExpenseListTile extends StatelessWidget {
  final ExpenseModel expense;
  final String currency;
  final bool isDark;
  const _ExpenseListTile({required this.expense, required this.currency, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.navyCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.navyMid,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(expense.categoryIcon ?? '💸',
                style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.categoryName ?? 'Expense',
                  style: Theme.of(context).textTheme.titleMedium),
                if (expense.note?.isNotEmpty == true)
                  Text(expense.note!,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '- ${_sym(currency)}${NumberFormat('#,##0.00').format(expense.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.rose,
                  fontFamily: 'Sora',
                ),
              ),
              Text(expense.expenseDate.length >= 10
                  ? expense.expenseDate.substring(5, 10) : expense.expenseDate,
                style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  String _sym(String c) =>
      {'BDT':'৳','USD':'\$','EUR':'€','GBP':'£','INR':'₹'}[c] ?? c;
}

// ─────────────────────────────────────────────────────────────
//  FAB — locked for unverified users
// ─────────────────────────────────────────────────────────────
class _AddExpenseFAB extends StatelessWidget {
  final bool isVerified;
  final bool isDark;
  const _AddExpenseFAB({required this.isVerified, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!isVerified) {
          // ── Show beautiful verification prompt ────────────
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => const VerificationBottomSheet(),
          );
        } else {
          Get.toNamed('/add-expense');
        }
      },
      child: Container(
        width: 60, height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isVerified ? AppColors.gold : AppColors.lightSubtext.withOpacity(0.4),
          boxShadow: isVerified ? [
            BoxShadow(
              color: AppColors.gold.withOpacity(0.4),
              blurRadius: 20, offset: const Offset(0, 6),
            ),
          ] : [],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isVerified ? Icons.add_rounded : Icons.lock_rounded,
              color: isVerified ? AppColors.navyDeep : AppColors.white,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Empty State
// ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: AppColors.navyCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.navyBorder),
            ),
            child: const Icon(Icons.receipt_long_rounded,
              size: 44, color: AppColors.lightSubtext),
          ),
          const SizedBox(height: 20),
          Text('No expenses yet',
            style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Tap + to record your first expense',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Shimmer loading placeholder
// ─────────────────────────────────────────────────────────────
class _ShimmerList extends StatelessWidget {
  const _ShimmerList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(4, (i) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        height: 68,
        decoration: BoxDecoration(
          color: AppColors.navyCard,
          borderRadius: BorderRadius.circular(16),
        ),
      )),
    );
  }
}
