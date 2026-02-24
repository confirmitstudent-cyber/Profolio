// lib/core/network/storage_service.dart

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../../data/models/user_model.dart';

class StorageService extends GetxService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<StorageService> init() async => this;

  // ── Token ─────────────────────────────────────────────────
  Future<void>    saveToken(String token) => _storage.write(key: AppConstants.keyToken, value: token);
  Future<String?> getToken()              => _storage.read(key: AppConstants.keyToken);
  Future<void>    deleteToken()           => _storage.delete(key: AppConstants.keyToken);

  // ── User ──────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) =>
      _storage.write(key: AppConstants.keyUser, value: jsonEncode(user.toJson()));

  Future<UserModel?> getUser() async {
    final raw = await _storage.read(key: AppConstants.keyUser);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteUser() => _storage.delete(key: AppConstants.keyUser);

  // ── Device ID ─────────────────────────────────────────────
  Future<void> saveDeviceId(String id) =>
      _storage.write(key: AppConstants.keyDeviceId, value: id);
  Future<String?> getDeviceId() => _storage.read(key: AppConstants.keyDeviceId);

  // ── Dark Mode ─────────────────────────────────────────────
  Future<void> saveDarkMode(bool v) =>
      _storage.write(key: AppConstants.keyDarkMode, value: v.toString());
  Future<bool> getDarkMode() async {
    final v = await _storage.read(key: AppConstants.keyDarkMode);
    return v == 'true';
  }

  // ── Clear all ─────────────────────────────────────────────
  Future<void> clearAll() => _storage.deleteAll();
}
