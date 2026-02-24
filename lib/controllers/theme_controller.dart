// lib/controllers/theme_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/network/storage_service.dart';
import '../core/theme/app_theme.dart';

class ThemeController extends GetxController {
  final StorageService _storage = Get.find();
  final RxBool isDark = true.obs;   // Defaults to dark (premium feel)

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    isDark.value = await _storage.getDarkMode();
    _applyTheme();
  }

  void toggleTheme() {
    isDark.value = !isDark.value;
    _storage.saveDarkMode(isDark.value);
    _applyTheme();
  }

  void _applyTheme() {
    Get.changeTheme(isDark.value ? AppTheme.darkTheme : AppTheme.lightTheme);
  }

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;
}
