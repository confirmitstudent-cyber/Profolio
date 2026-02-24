// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._(); // prevent instantiation

  // ════════════════════════════════════════════════════════════
  //  API BASE URL
  // ════════════════════════════════════════════════════════════
  static const String baseUrl = 'https://www.mdkalam.xyz/liyana/backend/';

  // ════════════════════════════════════════════════════════════
  //  AUTH ENDPOINTS
  //  ✅ FIX 1: 'Verify email.php' → 'verify_email.php'  (space ছিল!)
  //  ✅ FIX 2: 'Resend_otp.php'  → 'resend_otp.php'    (Capital R ছিল!)
  //  ✅ FIX 3: 'Profile.php'     → 'profile.php'        (Capital P ছিল!)
  // ════════════════════════════════════════════════════════════
  static const String endpointRegister       = 'register.php';
  static const String endpointLogin          = 'login.php';
  static const String endpointLogout         = 'logout.php';
  static const String endpointVerifyEmail    = 'verify_email.php';   // ✅ fixed
  static const String endpointResendOtp      = 'resend_otp.php';     // ✅ fixed
  static const String endpointProfile        = 'profile.php';        // ✅ fixed
  static const String endpointForgotPassword = 'forgot_password.php';
  static const String endpointResetPassword  = 'reset_password.php';

  // ════════════════════════════════════════════════════════════
  //  PROFILE ENDPOINTS
  // ════════════════════════════════════════════════════════════
  static const String endpointProfileSettings = '/profile/settings';

  // ════════════════════════════════════════════════════════════
  //  EXPENSE ENDPOINTS
  // ════════════════════════════════════════════════════════════
  static const String endpointExpenses = '/expenses';
  static const String endpointSummary  = '/expenses/summary';
  // Dynamic: endpointExpenses + '/$id'  →  /expenses/42

  // ════════════════════════════════════════════════════════════
  //  SECURE STORAGE KEYS
  // ════════════════════════════════════════════════════════════
  static const String keyToken    = 'access_token';
  static const String keyUser     = 'user_data';
  static const String keyDeviceId = 'device_id';
  static const String keyDarkMode = 'dark_mode';

  // ════════════════════════════════════════════════════════════
  //  APP CONFIG
  // ════════════════════════════════════════════════════════════
  static const String appName         = 'Xpensio';
  static const String defaultCurrency = 'BDT';
  static const String defaultTimezone = 'Asia/Dhaka';

  // ── OTP ───────────────────────────────────────────────────
  static const int    otpLength                = 6;
  static const int    otpExpireMinutes         = 15;
  static const int    otpResendCooldownSeconds = 60;
  static const int    otpMaxAttemptsPerHour    = 3;

  // ── Token ─────────────────────────────────────────────────
  static const int    tokenExpiryDays = 30;

  // ── HTTP timeouts ─────────────────────────────────────────
  static const int    connectTimeoutMs = 10000;
  static const int    receiveTimeoutMs = 20000;

  // ── Pagination ────────────────────────────────────────────
  static const int    defaultPageSize = 20;
  static const int    maxPageSize     = 50;

  // ── OTP type constants (matches backend ENUM) ─────────────
  static const String otpTypeEmailVerify   = 'email_verify';
  static const String otpTypePasswordReset = 'password_reset';
  static const String otpTypeDeviceAuth    = 'device_authorize';

  // ── Subscription tiers (matches backend ENUM) ─────────────
  static const String subFree    = 'free';
  static const String subPremium = 'premium';
  static const String subPro     = 'pro';

  // ── Supported currencies ──────────────────────────────────
  static const List<Map<String, String>> currencies = [
    {'code': 'BDT', 'symbol': '৳',  'name': 'Bangladeshi Taka'},
    {'code': 'USD', 'symbol': '\$',  'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€',   'name': 'Euro'},
    {'code': 'GBP', 'symbol': '£',   'name': 'British Pound'},
    {'code': 'INR', 'symbol': '₹',   'name': 'Indian Rupee'},
    {'code': 'SAR', 'symbol': '﷼',  'name': 'Saudi Riyal'},
    {'code': 'AED', 'symbol': 'د.إ', 'name': 'UAE Dirham'},
  ];

  // ── Helper: get currency symbol from code ─────────────────
  static String currencySymbol(String code) {
    return currencies
        .firstWhere(
          (c) => c['code'] == code,
          orElse: () => {'symbol': code},
        )['symbol']!;
  }
}