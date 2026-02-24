// lib/presentation/screens/auth/forgot_password_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _auth  = Get.find<AuthController>();
  final _email = TextEditingController();

  Future<void> _sendReset() async {
    if (_email.text.isEmpty) {
      Get.snackbar('Error', 'Please enter your email address',
        backgroundColor: AppColors.error, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final ok = await _auth.forgotPassword(_email.text.trim());

    if (ok) {
      Get.snackbar('Success', 'Password reset link sent to your email',
        backgroundColor: AppColors.success, colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      // Navigate to reset password screen with email
      Get.toNamed('/reset-password', arguments: {'email': _email.text.trim()});
    } else {
      Get.snackbar('Failed', _auth.errorMsg.value,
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
              // Back button
              GestureDetector(
                onTap: () => Get.back(),
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Icon(Icons.arrow_back_rounded, size: 24),
                ),
              ),

              const SizedBox(height: 20),

              Text('Forgot Password?',
                style: Theme.of(context).textTheme.headlineLarge)
                  .animate().fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 8),

              Text('Enter your email address and we\'ll send you a link to reset your password',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.lightSubtext))
                  .animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: 32),

              // Email input
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_rounded, color: AppColors.lightSubtext),
                ),
              ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 32),

              // Send button
              Obx(() => ElevatedButton(
                onPressed: _auth.isLoading.value ? null : _sendReset,
                child: _auth.isLoading.value
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                          color: AppColors.navyDeep, strokeWidth: 2.5))
                    : const Text('Send Reset Link'),
              )).animate(delay: 200.ms).fadeIn(),

              const SizedBox(height: 24),

              // Back to login link
              Center(
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Text('Back to login',
                    style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w600,
                      fontFamily: 'Sora')),
                ),
              ).animate(delay: 250.ms).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }
}
