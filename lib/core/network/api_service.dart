// lib/core/network/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;
  final int statusCode;
  final String? errorCode;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
    required this.statusCode,
    this.errorCode,
  });

  bool get isVerificationRequired => errorCode == 'VERIFICATION_REQUIRED';
}

class ApiService extends GetxService {
  final StorageService _storage = Get.find();

  // ── Headers ───────────────────────────────────────────────
  Future<Map<String, String>> get _headers async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String endpoint) => Uri.parse('${AppConstants.baseUrl}$endpoint');

  // ── Core methods ──────────────────────────────────────────
  Future<ApiResponse> get(String endpoint, {Map<String, String>? query}) async {
    try {
      final uri = query != null
          ? _uri(endpoint).replace(queryParameters: query)
          : _uri(endpoint);
      final res = await http
          .get(uri, headers: await _headers)
          .timeout(const Duration(seconds: 20));
      return _parse(res);
    } catch (e) {
      return _networkError(e);
    }
  }

  Future<ApiResponse> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(
            _uri(endpoint),
            headers: await _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      return _parse(res);
    } catch (e) {
      return _networkError(e);
    }
  }

  Future<ApiResponse> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await http
          .put(
            _uri(endpoint),
            headers: await _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      return _parse(res);
    } catch (e) {
      return _networkError(e);
    }
  }

  Future<ApiResponse> delete(String endpoint) async {
    try {
      final res = await http
          .delete(_uri(endpoint), headers: await _headers)
          .timeout(const Duration(seconds: 20));
      return _parse(res);
    } catch (e) {
      return _networkError(e);
    }
  }

  // ── Response parser ───────────────────────────────────────
  // ✅ FIX: PHP "status":"success" এবং "success":true দুটোই handle করে
  ApiResponse _parse(http.Response res) {
    try {
      final json = jsonDecode(res.body) as Map<String, dynamic>;

      // ── success নির্ণয় করার logic ──────────────────────────
      // Priority 1: "success": true/false  (standard)
      // Priority 2: "status": "success"    (PHP style)
      final bool isSuccess = json['success'] is bool
          ? json['success'] as bool
          : (json['status'] as String?)?.toLowerCase() == 'success';

      return ApiResponse(
        success:    isSuccess,
        message:    json['message'] as String? ?? '',
        data:       json['data'],
        errors:     json['errors'] as Map<String, dynamic>?,
        statusCode: res.statusCode,
        errorCode:  json['error_code'] as String?,
      );
    } catch (_) {
      return ApiResponse(
        success:    false,
        message:    'Invalid server response',
        statusCode: res.statusCode,
      );
    }
  }

  ApiResponse _networkError(dynamic e) => ApiResponse(
        success:    false,
        message:    'Network error. Please check your connection.',
        statusCode: 0,
      );
}