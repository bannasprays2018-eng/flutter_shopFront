import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/banner_slide.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _requestId;
  String? _demoOtp;

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get requestId => _requestId;
  String? get demoOtp => _demoOtp;

  AuthProvider() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken);
    final userRaw = prefs.getString(AppConstants.keyUserData);

    if (token != null && userRaw != null) {
      try {
        final Map<String, dynamic> userMap = jsonDecode(userRaw);
        _user = UserModel.fromJson(userMap);
        notifyListeners();
      } catch (_) {
        await logout();
      }
    }
  }

  // 1. Send OTP to customer phone
  Future<bool> requestOtp(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    _demoOtp = null;
    notifyListeners();

    try {
      final formattedPhone = phone.startsWith('+91') ? phone : '+91$phone';
      final response = await _apiClient.post(AppConstants.requestOtpEndpoint, {
        'phone': formattedPhone,
        'mode': 'login',
      });

      if (response != null && response['requestId'] != null) {
        _requestId = response['requestId'].toString();
        if (response['otp_demo'] != null) {
          _demoOtp = response['otp_demo'].toString();
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
      throw Exception('Failed to receive OTP session ID');
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // 2. Verify 6-digit OTP code
  Future<bool> verifyOtp(String phone, String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final formattedPhone = phone.startsWith('+91') ? phone : '+91$phone';
      final response = await _apiClient.post(AppConstants.verifyOtpEndpoint, {
        'phone': formattedPhone,
        'code': code,
        'requestId': _requestId,
      });

      if (response != null && response['accessToken'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyAccessToken, response['accessToken']);
        if (response['refreshToken'] != null) {
          await prefs.setString(AppConstants.keyRefreshToken, response['refreshToken']);
        }

        if (response['user'] != null) {
          _user = UserModel.fromJson(response['user']);
          await prefs.setString(AppConstants.keyUserData, jsonEncode(_user!.toJson()));
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }
      throw Exception('Verification failed. Invalid code.');
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateLocalUser(UserModel updatedUser) async {
    _user = updatedUser;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.keyUserData,
        jsonEncode(updatedUser.toJson()),
      );
    } catch (_) {}
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAccessToken);
    await prefs.remove(AppConstants.keyRefreshToken);
    await prefs.remove(AppConstants.keyUserData);
    _user = null;
    notifyListeners();
  }
}
