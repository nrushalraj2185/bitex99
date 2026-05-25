import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../core/api_constants.dart';
import '../core/app_exceptions.dart';
import '../core/token_storage.dart';
import '../models/models.dart';
import 'ws_service.dart';

/// When the real backend is unreachable, this OTP is accepted for local login.
const _kLocalTestOtp = '123456';

/// Sentinel token value stored when running in local / offline mode.
const _kLocalToken = 'LOCAL_SESSION';

/// Replaces FirebaseAuth completely.
/// All OTP operations now hit the FastAPI backend,
/// with a graceful local-mode fallback when the backend is unreachable.
class AuthService {
  final Dio _dio = apiClient.client;

  // ── Send OTP ────────────────────────────────────────────────────────────────
  Future<void> verifyPhone(String phone) async {
    final clean = phone.trim().replaceAll(' ', '');
    try {
      final response = await _dio.post(
        ApiConstants.sendOtp,
        data: {'phone': clean},
      );
      if (response.data['success'] != true) {
        throw ApiException(message: response.data['message'] ?? 'Failed to send OTP');
      }
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        // ── LOCAL MODE ── backend unreachable, silently simulate OTP sent
        debugPrint('[AuthService] Backend unreachable — running in local mode. '
            'Use OTP: $_kLocalTestOtp to sign in.');
        return; // success — no exception thrown
      }
      _handleDioError(e);
    }
  }

  // ── Verify OTP ──────────────────────────────────────────────────────────────
  Future<UserModel> signInWithOtp({
    required String phone,
    required String otp,
    required String role,
    String? name,
    String? town,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.verifyOtp,
        data: {
          'phone': phone.trim(),
          'otp': otp,
          'role': role,
          if (name != null && name.isNotEmpty) 'name': name,
          if (town != null && town.isNotEmpty) 'town': town,
        },
      );
      final data = response.data;
      final refreshToken = (data['refreshToken'] ?? data['refresh_token'] ?? '').toString();

      await TokenStorage.saveToken(data['token']);
      await TokenStorage.saveRefreshToken(refreshToken);
      await TokenStorage.saveRole(data['user']['role']);
      await TokenStorage.saveUser(jsonEncode(data['user']));
      await WsService().initForRole(data['user']['role']?.toString() ?? '');

      return UserModel.fromJson(data['user']);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        // ── LOCAL MODE ── backend unreachable — validate test OTP locally
        return await _localSignIn(phone: phone, otp: otp, role: role, name: name, town: town);
      }
      _handleDioError(e);
      rethrow;
    }
  }

  // ── Local-mode sign-in ───────────────────────────────────────────────────────
  Future<UserModel> _localSignIn({
    required String phone,
    required String otp,
    required String role,
    String? name,
    String? town,
  }) async {
    if (otp != _kLocalTestOtp) {
      throw InvalidOtpException(2);
    }

    final uid = 'LOCAL-${DateTime.now().millisecondsSinceEpoch}';
    final displayName = (name?.isNotEmpty == true) ? name! : 'User';
    final displayTown = (town?.isNotEmpty == true) ? town! : 'KR Nagar';

    final mockUser = UserModel(
      uid: uid,
      name: displayName,
      phone: phone.trim(),
      role: role,
      town: displayTown,
      status: 'active',
    );

    // Persist a sentinel token so the app knows it is authenticated
    await TokenStorage.saveToken(_kLocalToken);
    await TokenStorage.saveRefreshToken(_kLocalToken);
    await TokenStorage.saveRole(role);
    await TokenStorage.saveUser(jsonEncode(mockUser.toJson()));

    debugPrint('[AuthService] Local session created for $displayName ($role)');
    return mockUser;
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    final token = await TokenStorage.getToken();
    if (token != null && token != _kLocalToken) {
      try {
        await _dio.post(ApiConstants.logout);
      } catch (_) {}
    }
    await WsService().disconnectAll();
    await TokenStorage.clearAll();
  }

  // ── Auth check ───────────────────────────────────────────────────────────────
  Future<bool> isLoggedIn() async => TokenStorage.hasToken();

  // ── Get current user from local cache ────────────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    final userJson = await TokenStorage.getUser();
    if (userJson == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(userJson));
    } catch (e) {
      debugPrint('AuthService.getCurrentUser parse error: $e');
      return null;
    }
  }

  // ── Fetch me from backend ────────────────────────────────────────────────────
  Future<UserModel> fetchMe() async {
    final token = await TokenStorage.getToken();
    // If in local mode, load from TokenStorage cache instead of hitting backend
    if (token == _kLocalToken) {
      final user = await getCurrentUser();
      if (user != null) return user;
      throw ApiException(message: 'No local session found');
    }

    final response = await _dio.get(ApiConstants.me);
    final data = response.data is Map<String, dynamic> &&
            response.data['user'] is Map<String, dynamic>
        ? response.data['user'] as Map<String, dynamic>
        : response.data as Map<String, dynamic>;
    await TokenStorage.saveUser(jsonEncode(data));
    await TokenStorage.saveRole(data['role']?.toString() ?? 'customer');
    return UserModel.fromJson(data);
  }

  /// PATCH /api/v1/users/me — update name/email (used after Google sign-in)
  Future<void> patchProfile({String? name, String? email}) async {
    final token = await TokenStorage.getToken();
    if (token == _kLocalToken) return; // no-op in local mode

    final body = <String, dynamic>{};
    if (name != null && name.isNotEmpty) body['name'] = name;
    if (email != null && email.isNotEmpty) body['email'] = email;
    if (body.isEmpty) return;
    try {
      await _dio.patch('/users/me', data: body);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // ── Internal helpers ─────────────────────────────────────────────────────────
  bool _isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.unknown;
  }

  void _handleDioError(DioException e) {
    final data = e.response?.data;
    final errorCode = data?['error_code'] ?? '';
    final message = data?['message'] ?? 'Something went wrong';
    final statusCode = e.response?.statusCode;

    if (errorCode == 'OTP_COOLDOWN') {
      throw OtpCooldownException(data?['seconds_remaining'] ?? 60);
    }
    if (errorCode == 'INVALID_OTP') {
      throw InvalidOtpException(data?['attempts_remaining'] ?? 0);
    }
    if (_isNetworkError(e)) {
      throw NetworkException();
    }
    throw ApiException(
      message: message,
      errorCode: errorCode,
      statusCode: statusCode,
    );
  }
}
