// lib/main.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/expense_controller.dart';
import 'controllers/theme_controller.dart';
import 'core/network/api_service.dart';
import 'core/network/storage_service.dart';
import 'core/theme/app_theme.dart';

import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/expense/add_expense_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/verification/otp_screen.dart';
import 'presentation/screens/main/main_scaffold.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Register core services ─────────────────────────────────
  await Get.putAsync(() => StorageService().init());
  Get.put(ApiService());

  // ── Register controllers ───────────────────────────────────
  Get.put(ThemeController());
  Get.put(AuthController());
  Get.lazyPut(() => ExpenseController());

  runApp(const XpensioApp());
}

class XpensioApp extends StatelessWidget {
  const XpensioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    return Obx(() => GetMaterialApp(
      title: 'Xpensio',
      debugShowCheckedModeBanner: false,
      theme:      AppTheme.lightTheme,
      darkTheme:  AppTheme.darkTheme,
      themeMode:  themeCtrl.themeMode,
      initialRoute: _initialRoute(),
      getPages: _pages,
    ));
  }

  String _initialRoute() {
    final auth = Get.find<AuthController>();
    return auth.isLoggedIn ? '/main' : '/login';
  }

  List<GetPage> get _pages => [
    GetPage(name: '/login',      page: () => const LoginScreen()),
    GetPage(name: '/register',   page: () => const RegisterScreen()),
    GetPage(name: '/main',       page: () => const MainScaffold()),
    GetPage(name: '/dashboard',  page: () => const DashboardScreen()),
    GetPage(name: '/add-expense',page: () => const AddExpenseScreen()),
    GetPage(name: '/profile',    page: () => const ProfileScreen()),
    GetPage(name: '/verify-email',page: () => const OtpScreen()),
    GetPage(name: '/forgot-password', page: () => const ForgotPasswordScreen()),
  ];
}
