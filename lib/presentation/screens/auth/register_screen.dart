
// lib/presentation/screens/auth/register_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:liyana_mart/presentation/widgets/base/Header.dart';
import 'package:liyana_mart/presentation/widgets/base/PasswordStrengthBar.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth         = Get.find<AuthController>();
  final _formKey      = GlobalKey<FormState>();

  final _username     = TextEditingController();
  final _email        = TextEditingController();
  final _fullName     = TextEditingController();
  final _phone        = TextEditingController();
  final _password     = TextEditingController();
  final _confirmPass  = TextEditingController();

  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms  = false;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _fullName.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      Get.snackbar(
        'Terms Required',
        'Please accept the Terms & Conditions to continue.',
        backgroundColor: AppColors.warning,
        colorText: AppColors.navyDeep,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    final ok = await _auth.register(
      username:    _username.text.trim(),
      email:       _email.text.trim(),
      password:    _password.text,
      fullName:    _fullName.text.trim(),
      phoneNumber: _phone.text.trim(),
    );

    if (ok) {
      // Go directly to OTP screen to verify email
      Get.offAllNamed('/verify-email');
    } else {
      Get.snackbar(
        'Registration Failed',
        _auth.errorMsg.value,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Top bar ───────────────────────────────
                Row(
                  children: [
                    BackButton(color: isDark ? AppColors.white : AppColors.navyDeep),
                    const Spacer(),
                    _StepIndicator(isDark: isDark),
                  ],
                ).animate().fadeIn(duration: 300.ms),

                const SizedBox(height: 28),

                // ── Header ────────────────────────────────
                Header(isDark: isDark),

                const SizedBox(height: 32),

                // ── Full Name ─────────────────────────────
                _FieldLabel(label: 'Full Name'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _fullName,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    hint: 'Rahim Uddin',
                    icon: Icons.badge_rounded,
                    isDark: isDark,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
                ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 16),

                // ── Username ──────────────────────────────
                _FieldLabel(label: 'Username'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _username,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'rahim_123',
                    icon: Icons.alternate_email_rounded,
                    isDark: isDark,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Username is required';
                    if (v.trim().length < 3) return 'At least 3 characters';
                    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v.trim()))
                      return 'Only letters, numbers and _';
                    return null;
                  },
                ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 16),

                // ── Email ─────────────────────────────────
                _FieldLabel(label: 'Email Address'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'rahim@example.com',
                    icon: Icons.email_rounded,
                    isDark: isDark,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!GetUtils.isEmail(v.trim())) return 'Enter a valid email';
                    return null;
                  },
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 16),

                // ── Phone ─────────────────────────────────
                _FieldLabel(label: 'Phone Number (optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: '+880 1XXX-XXXXXX',
                    icon: Icons.phone_rounded,
                    isDark: isDark,
                  ),
                ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 16),

                // ── Password ──────────────────────────────
                _FieldLabel(label: 'Password'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _password,
                  obscureText: _obscurePass,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'Min. 8 characters',
                    icon: Icons.lock_rounded,
                    isDark: isDark,
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePass
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        color: AppColors.lightSubtext,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 8) return 'Must be at least 8 characters';
                    return null;
                  },
                ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 8),
                PasswordStrengthBar(password: _password).animate(delay: 320.ms).fadeIn(),

                const SizedBox(height: 16),

                // ── Confirm Password ──────────────────────
                _FieldLabel(label: 'Confirm Password'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPass,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _register(),
                  decoration: _inputDecoration(
                    hint: 'Re-enter password',
                    icon: Icons.lock_outline_rounded,
                    isDark: isDark,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        color: AppColors.lightSubtext,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Please confirm your password';
                    if (v != _password.text) return 'Passwords do not match';
                    return null;
                  },
                ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.15),

                const SizedBox(height: 24),

                // ── Terms checkbox ────────────────────────
                GestureDetector(
                  onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: _agreedToTerms
                              ? AppColors.gold
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _agreedToTerms
                                ? AppColors.gold
                                : AppColors.lightSubtext,
                            width: 1.5,
                          ),
                        ),
                        child: _agreedToTerms
                            ? const Icon(Icons.check_rounded,
                                color: AppColors.navyDeep, size: 14)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.lightSubtext
                                  : AppColors.lightSubtext,
                              height: 1.5,
                            ),
                            children: const [
                              TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn(),

                const SizedBox(height: 32),

                // ── Register Button ───────────────────────
                Obx(() => ElevatedButton(
                  onPressed: _auth.isLoading.value ? null : _register,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 58),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.navyDeep,
                    disabledBackgroundColor: AppColors.gold.withOpacity(0.5),
                    shadowColor: AppColors.gold.withOpacity(0.4),
                    elevation: 8,
                  ),
                  child: _auth.isLoading.value
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.navyDeep, strokeWidth: 2.5),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_add_rounded, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Create Account',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                )).animate(delay: 450.ms).fadeIn(),

                const SizedBox(height: 28),

                // ── Login link ────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        color: isDark
                            ? AppColors.lightSubtext
                            : AppColors.lightSubtext,
                      ),
                    ),
                    GestureDetector(
                      onTap: Get.back,
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ],
                ).animate(delay: 500.ms).fadeIn(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    required bool isDark,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.lightSubtext, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDark ? AppColors.navyCard : AppColors.lightCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            BorderSide(color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            BorderSide(color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Sub-widgets
// ─────────────────────────────────────────────────────────────



class _StepIndicator extends StatelessWidget {
  final bool isDark;
  const _StepIndicator({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.3)),
      ),
      child: const Text(
        'Step 1 of 2',
        style: TextStyle(
          color: AppColors.gold,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          fontFamily: 'Sora',
        ),
      ),
    );
  }
}



class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.lightSubtext,
      ),
    );
  }
}

