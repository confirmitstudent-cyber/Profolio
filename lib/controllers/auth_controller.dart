// lib/controllers/auth_controller.dart

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_service.dart';
import '../core/network/storage_service.dart';
import '../data/models/user_model.dart';

class AuthController extends GetxController {
  final ApiService     _api     = Get.find();
  final StorageService _storage = Get.find();

  // ── Reactive state ────────────────────────────────────────
  final Rx<UserModel?> user        = Rx(null);
  final RxBool         isLoading   = false.obs;
  final RxString       errorMsg    = ''.obs;

  // Computed from user
  bool get isLoggedIn    => user.value != null;
  bool get isVerified    => user.value?.isVerified ?? false;
  bool get isPremium     => user.value?.isPremium ?? false;

  @override
  void onInit() {
    super.onInit();
    _restoreSession();
  }

  // ── Restore session from secure storage ───────────────────
  Future<void> _restoreSession() async {
    final token  = await _storage.getToken();
    final cached = await _storage.getUser();
    if (token != null && cached != null) {
      user.value = cached;
      await fetchProfile(); // Refresh from server
    }
  }

  // ── Get or create device ID ───────────────────────────────
  Future<String> _getDeviceId() async {
    String? existing = await _storage.getDeviceId();
    if (existing != null) return existing;

    String id;
    try {
      final info = DeviceInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = await info.androidInfo;
        id = android.id;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = await info.iosInfo;
        id = ios.identifierForVendor ?? const Uuid().v4();
      } else {
        id = const Uuid().v4();
      }
    } catch (_) {
      id = const Uuid().v4();
    }

    await _storage.saveDeviceId(id);
    return id;
  }

  String _getOsType() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return 'android';
      case TargetPlatform.iOS:     return 'ios';
      default:                      return 'web';
    }
  }

  // ════════════════════════════════════════════════════════════
  //  REGISTER
  // ════════════════════════════════════════════════════════════
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
  }) async {
    isLoading.value = true;
    errorMsg.value  = '';

    try {
      final deviceId = await _getDeviceId();
      final res = await _api.post(AppConstants.endpointRegister, {
        'username':     username,
        'email':        email,
        'password':     password,
        'full_name':    fullName ?? '',
        'phone_number': phoneNumber ?? '',
        'device_id':    deviceId,
        'os_type':      _getOsType(),
        'device_name':  'Flutter App',
      });

      if (res.success && res.data != null) {
        final data = res.data as Map<String, dynamic>;
        await _storage.saveToken(data['access_token']);
        user.value = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        await _storage.saveUser(user.value!);
        return true;
      }

      errorMsg.value = res.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  LOGIN
  // ════════════════════════════════════════════════════════════
  Future<bool> login({required String email, required String password}) async {
    isLoading.value = true;
    errorMsg.value  = '';

    try {
      final deviceId = await _getDeviceId();
      final res = await _api.post(AppConstants.endpointLogin, {
        'email':       email,
        'password':    password,
        'device_id':   deviceId,
        'os_type':     _getOsType(),
        'device_name': 'Flutter App',
      });

      if (res.success && res.data != null) {
        final data = res.data as Map<String, dynamic>;
        await _storage.saveToken(data['access_token']);
        user.value = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        await _storage.saveUser(user.value!);
        return true;
      }

      errorMsg.value = res.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  LOGOUT
  // ════════════════════════════════════════════════════════════
  Future<void> logout() async {
    await _api.post(AppConstants.endpointLogout, {});
    await _storage.clearAll();
    user.value = null;
    Get.offAllNamed('/login');
  }

  // ════════════════════════════════════════════════════════════
  //  VERIFY EMAIL
  // ════════════════════════════════════════════════════════════
  Future<bool> verifyEmail(String otpCode) async {
    isLoading.value = true;
    errorMsg.value  = '';

    try {
      final res = await _api.post(AppConstants.endpointVerifyEmail, {'otp_code': otpCode});

      if (res.success) {
        // Update local state — user is now verified
        user.value = user.value?.copyWith(isVerified: true);
        if (user.value != null) await _storage.saveUser(user.value!);
        return true;
      }

      errorMsg.value = res.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  RESEND OTP
  // ════════════════════════════════════════════════════════════
  Future<bool> resendOtp({String type = 'email_verify'}) async {
    isLoading.value = true;
    try {
      final res = await _api.post(AppConstants.endpointResendOtp, {'type': type});
      if (!res.success) errorMsg.value = res.message;
      return res.success;
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  //  FETCH PROFILE
  // ════════════════════════════════════════════════════════════
  Future<void> fetchProfile() async {
    final res = await _api.get(AppConstants.endpointProfile);
    if (res.success && res.data != null) {
      user.value = UserModel.fromJson(res.data as Map<String, dynamic>);
      await _storage.saveUser(user.value!);
    }
  }

  // ════════════════════════════════════════════════════════════
  //  FORGOT / RESET PASSWORD
  // ════════════════════════════════════════════════════════════
  Future<bool> forgotPassword(String email) async {
    isLoading.value = true;
    try {
      final res = await _api.post(AppConstants.endpointForgotPassword, {'email': email});
      if (!res.success) errorMsg.value = res.message;
      return res.success;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    isLoading.value = true;
    try {
      final res = await _api.post(AppConstants.endpointResetPassword, {
        'email': email, 'otp_code': otpCode, 'new_password': newPassword,
      });
      if (!res.success) errorMsg.value = res.message;
      return res.success;
    } finally {
      isLoading.value = false;
    }
  }
}
