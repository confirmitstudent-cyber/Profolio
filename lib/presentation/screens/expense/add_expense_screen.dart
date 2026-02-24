// lib/presentation/screens/expense/add_expense_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/expense_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/user_model.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _expense   = Get.find<ExpenseController>();
  final _auth      = Get.find<AuthController>();

  final _amount    = TextEditingController();
  final _note      = TextEditingController();

  int?     _categoryId;
  int?     _walletId;
  DateTime _date = DateTime.now();

  // Hardcoded for demo – fetch from API in production
  final _categories = [
    {'id': 1, 'name': 'Food',       'icon': '🍔', 'color': '#FF6B6B'},
    {'id': 2, 'name': 'Transport',  'icon': '🚗', 'color': '#4ECDC4'},
    {'id': 3, 'name': 'Shopping',   'icon': '🛍️', 'color': '#FFB81C'},
    {'id': 4, 'name': 'Health',     'icon': '💊', 'color': '#95E1D3'},
    {'id': 5, 'name': 'Bills',      'icon': '💡', 'color': '#A8E6CF'},
    {'id': 6, 'name': 'Other',      'icon': '💸', 'color': '#8B7FFF'},
  ];

  final _wallets = [
    {'id': 1, 'name': 'Cash'},
    {'id': 2, 'name': 'Bank Account'},
    {'id': 3, 'name': 'Credit Card'},
  ];

  Future<void> _save() async {
    if (_amount.text.isEmpty) {
      Get.snackbar('Error', 'Enter amount',
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_categoryId == null || _walletId == null) {
      Get.snackbar('Error', 'Select category and wallet',
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final exp = ExpenseModel(
      amount:      double.tryParse(_amount.text) ?? 0,
      note:        _note.text.trim(),
      expenseDate: DateFormat('yyyy-MM-dd').format(_date),
      categoryId:  _categoryId!,
      walletId:    _walletId!,
    );

    final ok = await _expense.addExpense(exp);

    if (ok) {
      Get.back();
      Get.snackbar('✅ Saved', 'Expense recorded',
        backgroundColor: AppColors.success, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
    } else if (_expense.errorMsg.value == 'VERIFICATION_REQUIRED') {
      Get.back(); // Shouldn't reach here via UI, but handle defensively
    } else {
      Get.snackbar('Error', _expense.errorMsg.value,
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: Get.back),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A2150), Color(0xFF0D1235)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Amount',
                    style: TextStyle(color: AppColors.gold.withOpacity(0.8),
                      fontSize: 13, fontFamily: 'Sora')),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _auth.user.value?.defaultCurrency == 'BDT' ? '৳' : '\$',
                        style: const TextStyle(
                          color: AppColors.gold, fontSize: 28,
                          fontWeight: FontWeight.w700, fontFamily: 'Sora')),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _amount,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            fontSize: 38, fontWeight: FontWeight.w700,
                            color: AppColors.white, fontFamily: 'Sora'),
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            hintStyle: TextStyle(color: AppColors.navyBorder,
                              fontSize: 38, fontFamily: 'Sora'),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Category selector
            Text('Category', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
                childAspectRatio: 1.1),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final isSelected = _categoryId == cat['id'];
                return GestureDetector(
                  onTap: () => setState(() => _categoryId = cat['id'] as int),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.gold.withOpacity(0.15)
                          : (isDark ? AppColors.navyCard : AppColors.lightCard),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.gold : (isDark ? AppColors.navyBorder : AppColors.lightBorder),
                        width: isSelected ? 2 : 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(cat['icon'] as String, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 6),
                        Text(cat['name'] as String,
                          style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500,
                            color: isSelected ? AppColors.gold
                                : (isDark ? AppColors.white : AppColors.lightText),
                            fontFamily: 'Sora')),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Wallet dropdown
            Text('Wallet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
              ),
              child: DropdownButton<int>(
                value: _walletId,
                hint: const Text('Select wallet'),
                isExpanded: true,
                underline: const SizedBox.shrink(),
                dropdownColor: isDark ? AppColors.navyCard : AppColors.lightCard,
                items: _wallets.map((w) => DropdownMenuItem<int>(
                  value: w['id'] as int,
                  child: Text(w['name'] as String,
                    style: const TextStyle(fontFamily: 'Sora')),
                )).toList(),
                onChanged: (v) => setState(() => _walletId = v),
              ),
            ),

            const SizedBox(height: 24),

            // Date picker
            Text('Date', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.dark(primary: AppColors.gold)),
                    child: child!));
                if (d != null) setState(() => _date = d);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.navyCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                      color: AppColors.gold, size: 20),
                    const SizedBox(width: 12),
                    Text(DateFormat('MMMM dd, yyyy').format(_date),
                      style: const TextStyle(fontFamily: 'Sora', fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Note
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.note_rounded, color: AppColors.lightSubtext),
              ),
            ),

            const SizedBox(height: 32),

            // Save button
            Obx(() => ElevatedButton(
              onPressed: _expense.isSaving.value ? null : _save,
              child: _expense.isSaving.value
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(
                        color: AppColors.navyDeep, strokeWidth: 2.5))
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Save Expense'),
                      ],
                    ),
            )),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
