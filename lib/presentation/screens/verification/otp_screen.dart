// lib/presentation/screens/verification/otp_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final AuthController _auth = Get.find();
  final _otpController = TextEditingController();
  String _otp = '';
  int _resendSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _resendSeconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds == 0) {
        t.cancel();
      } else {
        if (mounted) setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _verify() async {
    if (_otp.length != 6) {
      Get.snackbar('Error', 'Enter the 6-digit code',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final ok = await _auth.verifyEmail(_otp);
    if (ok) {
      Get.snackbar('🎉 Verified!', 'All features unlocked',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
      Get.offAllNamed('/dashboard');
    } else {
      Get.snackbar('Invalid OTP', _auth.errorMsg.value,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _resend() async {
    await _auth.resendOtp();
    _startTimer();
    Get.snackbar('OTP Sent', 'Check your email',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final email  = _auth.user.value?.email ?? 'your email';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: Get.back,
                padding: EdgeInsets.zero,
              ).animate().fadeIn(duration: 300.ms),

              const SizedBox(height: 32),

              // Shield icon
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withOpacity(0.1),
                      ),
                    ),
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withOpacity(0.15),
                      ),
                    ),
                    const Icon(Icons.shield_rounded,
                      color: AppColors.gold, size: 36),
                  ],
                ).animate().scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1, 1),
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Center(
                child: Text('Verify Your Email',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center),
              ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 12),

              Center(
                child: Text(
                  'We sent a 6-digit code to\n$email',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.lightSubtext, height: 1.6),
                  textAlign: TextAlign.center,
                ),
              ).animate(delay: 150.ms).fadeIn(),

              const SizedBox(height: 40),

              // OTP input
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpController,
                onChanged: (v) => setState(() => _otp = v),
                onCompleted: (_) => _verify(),
                keyboardType: TextInputType.number,
                animationType: AnimationType.scale,
                animationDuration: const Duration(milliseconds: 200),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(14),
                  fieldHeight: 58,
                  fieldWidth: 48,
                  activeColor: AppColors.gold,
                  activeFillColor: AppColors.gold.withOpacity(0.1),
                  inactiveColor: isDark ? AppColors.navyBorder : AppColors.lightBorder,
                  inactiveFillColor: isDark ? AppColors.navyCard : AppColors.lightCard,
                  selectedColor: AppColors.gold,
                  selectedFillColor: AppColors.gold.withOpacity(0.12),
                ),
                enableActiveFill: true,
                textStyle: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.white : AppColors.lightText,
                  fontFamily: 'Sora',
                ),
                cursorColor: AppColors.gold,
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 32),

              // Verify button
              Obx(() => ElevatedButton(
                onPressed: _auth.isLoading.value ? null : _verify,
                child: _auth.isLoading.value
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                          color: AppColors.navyDeep, strokeWidth: 2),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, size: 20),
                          SizedBox(width: 8),
                          Text('Verify Email'),
                        ],
                      ),
              )).animate(delay: 250.ms).fadeIn(),

              const SizedBox(height: 24),

              // Resend
              Center(
                child: _resendSeconds > 0
                    ? Text(
                        'Resend code in ${_resendSeconds}s',
                        style: const TextStyle(
                          color: AppColors.lightSubtext,
                          fontFamily: 'Sora', fontSize: 14),
                      )
                    : TextButton(
                        onPressed: _resend,
                        child: const Text('Resend OTP',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w600)),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
