// lib/controllers/expense_controller.dart

import 'package:get/get.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_service.dart';
import '../data/models/user_model.dart';

class ExpenseController extends GetxController {
  final ApiService _api = Get.find();

  // ── State ─────────────────────────────────────────────────
  final RxList<ExpenseModel>    expenses     = <ExpenseModel>[].obs;
  final RxBool                  isLoading    = false.obs;
  final RxBool                  isSaving     = false.obs;
  final RxString                errorMsg     = ''.obs;
  final Rx<Map<String, dynamic>> summary     = Rx({});
  final RxString                currentMonth = ''.obs;

  @override
  void onInit() {
    super.onInit();
    currentMonth.value = _currentMonth();
    fetchExpenses();
    fetchSummary();
  }

  String _currentMonth() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  // ════════════════════════════════════════════════════════════
  //  FETCH LIST
  // ════════════════════════════════════════════════════════════
  Future<void> fetchExpenses({String? month}) async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final res = await _api.get(AppConstants.endpointExpenses, query: {
        'month': month ?? currentMonth.value,
        'limit': '50',
      });

      if (res.success && res.data != null) {
        final data = res.data as Map<String, dynamic>;
        final list = (data['expenses'] as List<dynamic>? ?? [])
            .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
            .toList();
        expenses.value = list;
      } else {
        errorMsg.value = res.message;
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  FETCH SUMMARY / CHART DATA
  // ════════════════════════════════════════════════════════════
  Future<void> fetchSummary({String? month}) async {
    final res = await _api.get(AppConstants.endpointSummary, query: {
      'month': month ?? currentMonth.value,
    });
    if (res.success && res.data != null) {
      summary.value = res.data as Map<String, dynamic>;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  ADD EXPENSE (verified users only — gate enforced by API)
  // ════════════════════════════════════════════════════════════
  Future<bool> addExpense(ExpenseModel expense) async {
    isSaving.value = true;
    errorMsg.value = '';
    try {
      final res = await _api.post(AppConstants.endpointExpenses, expense.toJson());

      if (res.success) {
        await fetchExpenses();  // Refresh list
        await fetchSummary();
        return true;
      }

      if (res.isVerificationRequired) {
        errorMsg.value = 'VERIFICATION_REQUIRED';
      } else {
        errorMsg.value = res.message;
      }
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  UPDATE EXPENSE
  // ════════════════════════════════════════════════════════════
  Future<bool> updateExpense(int id, ExpenseModel expense) async {
    isSaving.value = true;
    try {
      final res = await _api.put('${AppConstants.endpointExpenses}/$id', expense.toJson());
      if (res.success) {
        await fetchExpenses();
        await fetchSummary();
        return true;
      }
      if (res.isVerificationRequired) errorMsg.value = 'VERIFICATION_REQUIRED';
      else errorMsg.value = res.message;
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  DELETE EXPENSE
  // ════════════════════════════════════════════════════════════
  Future<bool> deleteExpense(int id) async {
    isSaving.value = true;
    try {
      final res = await _api.delete('${AppConstants.endpointExpenses}/$id');
      if (res.success) {
        expenses.removeWhere((e) => e.id == id);
        await fetchSummary();
        return true;
      }
      if (res.isVerificationRequired) errorMsg.value = 'VERIFICATION_REQUIRED';
      else errorMsg.value = res.message;
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Computed helpers ──────────────────────────────────────
  double get totalThisMonth {
    final daily = (summary.value['daily'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return daily.fold(0.0, (sum, d) => sum + (double.tryParse(d['daily_total'].toString()) ?? 0));
  }

  List<Map<String, dynamic>> get categoryBreakdown {
    return ((summary.value['categories'] as List?)?.cast<Map<String, dynamic>>()) ?? [];
  }

  List<Map<String, dynamic>> get dailyData {
    return ((summary.value['daily'] as List?)?.cast<Map<String, dynamic>>()) ?? [];
  }
}
