// lib/presentation/screens/auth/login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth     = Get.find<AuthController>();
  final _email    = TextEditingController();
  final _password = TextEditingController();
  bool _obscure   = true;

  Future<void> _login() async {
    if (_email.text.isEmpty || _password.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields',
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final ok = await _auth.login(
      email: _email.text.trim(), password: _password.text);

    if (ok) {
      Get.offAllNamed('/dashboard');
    } else {
      Get.snackbar('Login Failed', _auth.errorMsg.value,
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Logo / Brand
              Center(
                child: Column(children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(
                        color: AppColors.gold.withOpacity(0.4),
                        blurRadius: 24, offset: const Offset(0, 8))],
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                      color: AppColors.navyDeep, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(AppConstants.appName,
                    style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w700,
                      fontFamily: 'Sora', color: AppColors.gold,
                      letterSpacing: 1.2)),
                ]).animate().fadeIn(duration: 500.ms).scale(
                  begin: const Offset(0.8, 0.8)),
              ),

              const SizedBox(height: 48),

              Text('Welcome back', style: Theme.of(context).textTheme.headlineLarge)
                  .animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),
              const SizedBox(height: 6),
              Text('Sign in to continue tracking',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.lightSubtext))
                  .animate(delay: 200.ms).fadeIn(),

              const SizedBox(height: 36),

              // Email
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_rounded, color: AppColors.lightSubtext),
                ),
              ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 16),

              // Password
              TextField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.lightSubtext),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      color: AppColors.lightSubtext),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 12),

              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.toNamed('/forgot-password'),
                  child: const Text('Forgot Password?',
                    style: TextStyle(color: AppColors.gold, fontFamily: 'Sora',
                      fontWeight: FontWeight.w600)),
                ),
              ),

              const SizedBox(height: 24),

              // Login button
              Obx(() => ElevatedButton(
                onPressed: _auth.isLoading.value ? null : _login,
                child: _auth.isLoading.value
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                          color: AppColors.navyDeep, strokeWidth: 2.5))
                    : const Text('Sign In'),
              )).animate(delay: 350.ms).fadeIn(),

              const SizedBox(height: 32),

              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account? ",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.lightSubtext)),
                  GestureDetector(
                    onTap: () => Get.toNamed('/register'),
                    child: const Text('Create Account',
                      style: TextStyle(
                        color: AppColors.gold, fontWeight: FontWeight.w700,
                        fontFamily: 'Sora')),
                  ),
                ],
              ).animate(delay: 400.ms).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}
