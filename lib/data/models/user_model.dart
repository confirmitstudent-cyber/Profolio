// lib/data/models/user_model.dart

class UserModel {
  final int id;
  final String username;
  final String email;
  final String? fullName;
  final String? phoneNumber;
  final String profileImageUrl;
  final String coverImageUrl;
  final bool isVerified;
  final bool isActive;
  final String subscriptionStatus;
  final String defaultCurrency;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.fullName,
    this.phoneNumber,
    this.profileImageUrl = 'default_avatar.png',
    this.coverImageUrl   = 'default_cover.png',
    required this.isVerified,
    this.isActive        = true,
    this.subscriptionStatus = 'free',
    this.defaultCurrency = 'BDT',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:                  json['id'] as int,
    username:            json['username'] as String,
    email:               json['email'] as String,
    fullName:            json['full_name'] as String?,
    phoneNumber:         json['phone_number'] as String?,
    profileImageUrl:     json['profile_image_url'] ?? 'default_avatar.png',
    coverImageUrl:       json['cover_image_url'] ?? 'default_cover.png',
    isVerified:          json['is_verified'] == true || json['is_verified'] == 1,
    isActive:            json['is_active']   == true || json['is_active']   == 1,
    subscriptionStatus:  json['subscription_status'] ?? 'free',
    defaultCurrency:     json['default_currency'] ?? 'BDT',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'username': username, 'email': email, 'full_name': fullName,
    'phone_number': phoneNumber, 'profile_image_url': profileImageUrl,
    'cover_image_url': coverImageUrl, 'is_verified': isVerified,
    'is_active': isActive, 'subscription_status': subscriptionStatus,
    'default_currency': defaultCurrency,
  };

  UserModel copyWith({
    bool?   isVerified,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? subscriptionStatus,
  }) => UserModel(
    id:                 id,
    username:           username,
    email:              email,
    fullName:           fullName ?? this.fullName,
    phoneNumber:        phoneNumber ?? this.phoneNumber,
    profileImageUrl:    profileImageUrl ?? this.profileImageUrl,
    coverImageUrl:      coverImageUrl,
    isVerified:         isVerified ?? this.isVerified,
    isActive:           isActive,
    subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
    defaultCurrency:    defaultCurrency,
  );

  bool get isPremium  => subscriptionStatus == 'premium' || subscriptionStatus == 'pro';
  String get displayName => fullName?.isNotEmpty == true ? fullName! : username;
}

// ─────────────────────────────────────────────────────────────
class ExpenseModel {
  final int?    id;
  final double  amount;
  final String? note;
  final String  expenseDate;
  final int     categoryId;
  final int     walletId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? walletName;

  const ExpenseModel({
    this.id,
    required this.amount,
    this.note,
    required this.expenseDate,
    required this.categoryId,
    required this.walletId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.walletName,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
    id:            json['id'] as int?,
    amount:        double.tryParse(json['amount'].toString()) ?? 0,
    note:          json['note'] as String?,
    expenseDate:   json['expense_date'] as String,
    categoryId:    json['category_id'] as int? ?? 0,
    walletId:      json['wallet_id'] as int? ?? 0,
    categoryName:  json['category_name'] as String?,
    categoryIcon:  json['category_icon'] as String?,
    categoryColor: json['category_color'] as String?,
    walletName:    json['wallet_name'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'amount': amount, 'note': note, 'expense_date': expenseDate,
    'category_id': categoryId, 'wallet_id': walletId,
  };
}
