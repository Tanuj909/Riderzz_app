import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:dio/dio.dart';
import 'package:riderzz_app/core/network/api_constants.dart';
import 'package:riderzz_app/core/models/user_model.dart';
import 'package:riderzz_app/core/models/customer_profile_model.dart';
import 'package:riderzz_app/core/storage/secure_storage_service.dart';
import 'package:riderzz_app/core/utils/jwt_helper.dart';
import 'package:riderzz_app/core/services/firebase_notification_service.dart';
import 'package:riderzz_app/core/services/native_overlay_controller.dart';
import 'package:riderzz_app/core/services/campaign_banner_service.dart';
import 'package:riderzz_app/features/auth/data/repositories/auth_repository.dart';
import 'package:riderzz_app/features/notification/data/repositories/notification_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final SecureStorageService _storageService;
  final NotificationRepository _notificationRepository;

  UserModel? _currentUser;
  CustomerProfileModel? _customerProfile;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isOtpSent = false;

  AuthProvider({
    required AuthRepository authRepository,
    required SecureStorageService storageService,
    required NotificationRepository notificationRepository,
  })  : _authRepository = authRepository,
        _storageService = storageService,
        _notificationRepository = notificationRepository;

  UserModel? get currentUser => _currentUser;
  CustomerProfileModel? get customerProfile => _customerProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isOtpSent => _isOtpSent;

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _isOtpSent = false;
    _customerProfile = null;
    notifyListeners();
  }

  // ── FCM Token Upload Helper ─────────────────────────────────────────────
  // Called after every successful login / registration.
  // Never throws — login must never fail because of this.
  Future<void> _uploadFcmTokenAfterLogin() async {
    try {
      final fcmToken = FirebaseNotificationService.instance.fcmToken;
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('[FCM] No FCM token available, skipping upload.');
        return;
      }
      debugPrint('[FCM] Login successful — uploading device token...');
      await _notificationRepository.registerDeviceToken(fcmToken);
    } catch (e) {
      debugPrint('[FCM] ❌ Post-login token upload failed: $e');
    }
  }

  /// Request registration OTP for a mobile number.
  /// Returns retryAfterSeconds on success, or null on failure.
  Future<int?> sendRegistrationOtp(String mobile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.sendRegistrationOtp(mobile);
      _isOtpSent = true;
      _isLoading = false;
      notifyListeners();
      return result.retryAfterSeconds;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  /// Resend registration OTP via TEXT channel for a mobile number.
  /// Returns ({message, retryAfterSeconds}) on success, or null on failure.
  Future<({String message, int retryAfterSeconds})?> resendRegistrationOtp(String mobile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.resendRegistrationOtp(mobile);
      _isOtpSent = true;
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  /// Complete registration with user inputs and OTP
  Future<bool> registerUser({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String otp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
        otp: otp,
      );

      _currentUser = user;
      await _storageService.saveAuthData(
        token: user.token ?? '',
        refreshToken: user.refreshToken,
        role: user.role,
        userId: user.userId,
      );

      // Phase 2: Upload FCM token after registration
      await _uploadFcmTokenAfterLogin();

      _isLoading = false;
      _isOtpSent = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Try local storage login auto recovery
  Future<bool> tryAutoLogin() async {
    String? token = await _storageService.getToken();
    if (token != null && JwtHelper.isTokenExpired(token)) {
      debugPrint('Token has expired locally during auto-login. Attempting manual refresh.');
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        debugPrint('No refresh token available. Logging out.');
        await logout();
        return false;
      }
      
      try {
        final refreshDio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
        
        final response = await refreshDio.post(
          ApiConstants.refreshToken,
          data: {'refreshToken': refreshToken},
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final resData = response.data;
          final data = resData['data'] != null && resData['data'] is Map ? resData['data'] : resData;
          if (data != null) {
            final newAccessToken = data['accessToken'] as String?;
            final newRefreshToken = data['refreshToken'] as String?;
            
            final existingRole = await _storageService.getRole();
            final existingUserIdStr = await _storageService.getUserId();
            final existingUserId = int.tryParse(existingUserIdStr ?? '') ?? 0;

            final role = data['role']?.toString() ?? existingRole ?? 'CUSTOMER';
            
            final rawUserId = data['userId'];
            int userId = existingUserId;
            if (rawUserId != null) {
              if (rawUserId is int) {
                userId = rawUserId;
              } else {
                userId = int.tryParse(rawUserId.toString()) ?? existingUserId;
              }
            }

            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              debugPrint('Startup Token refresh succeeded.');
              await _storageService.saveAuthData(
                token: newAccessToken,
                refreshToken: newRefreshToken ?? refreshToken,
                role: role,
                userId: userId,
              );
              token = newAccessToken; // Update local variable to proceed
            } else {
               debugPrint('Startup Token refresh failed: newAccessToken is null.');
               await logout();
               return false;
            }
          } else {
            debugPrint('Startup Token refresh failed: data is null.');
            await logout();
            return false;
          }
        } else {
          debugPrint('Startup Token refresh failed: invalid status code.');
          await logout();
          return false;
        }
      } catch (e) {
        debugPrint('Startup Token refresh API error: $e');
        await logout();
        return false;
      }
    }

    final role = await _storageService.getRole();
    final userIdStr = await _storageService.getUserId();
    final refreshToken = await _storageService.getRefreshToken();

    if (token != null && role != null && userIdStr != null) {
      final userId = int.tryParse(userIdStr);
      if (userId != null) {
        _currentUser = UserModel(
          userId: userId,
          role: role,
          token: token,
          refreshToken: refreshToken,
        );
        try {
          fetchUserProfile();
        } catch (_) {}

        // Phase 2: Upload FCM token on auto-login (duplicate check inside)
        _uploadFcmTokenAfterLogin();

        notifyListeners();
        return true;
      }
    }
    return false;
  }

  /// Fetches the full user profile from the server
  Future<void> fetchUserProfile() async {
    try {
      final user = await _authRepository.fetchCurrentUser();
      _currentUser = UserModel(
        userId: user.userId,
        role: user.role,
        token: _currentUser?.token,
        refreshToken: _currentUser?.refreshToken,
        name: user.name,
        phone: user.phone,
        status: user.status,
        profileImage: user.profileImage,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to fetch user profile: $e');
    }
  }

  /// Sign out
  Future<void> logout() async {
    // Hide and clear native floating overlay
    try {
      await NativeOverlayController.hideOverlay();
    } catch (_) {}

    // Stop foreground location service on logout
    try {
      await FlutterForegroundTask.stopService();
    } catch (_) {}

    // Phase 2: Unregister FCM device token before clearing auth
    try {
      final fcmToken = FirebaseNotificationService.instance.fcmToken;
      if (fcmToken != null && fcmToken.isNotEmpty) {
        debugPrint('[FCM] Logout — removing device token...');
        await _notificationRepository.unregisterDeviceToken(fcmToken);
      }
    } catch (e) {
      debugPrint('[FCM] ❌ Logout token removal failed: $e');
    }

    await _storageService.clearAuthData();
    CampaignBannerService.resetSession();
    _currentUser = null;
    resetState();
  }

  /// Verify OTP for login and sign in
  Future<bool> loginVerifyOtp({
    required String phone,
    required String otp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.loginVerifyOtp(
        phone: phone,
        otp: otp,
      );

      _currentUser = user;
      await _storageService.saveAuthData(
        token: user.token ?? '',
        refreshToken: user.refreshToken,
        role: user.role,
        userId: user.userId,
      );

      // Phase 2: Upload FCM token after OTP login
      await _uploadFcmTokenAfterLogin();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Login with Password
  Future<bool> loginWithPassword({
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.loginWithPassword(
        phone: phone,
        password: password,
      );

      _currentUser = user;
      await _storageService.saveAuthData(
        token: user.token ?? '',
        refreshToken: user.refreshToken,
        role: user.role,
        userId: user.userId,
      );

      // Phase 2: Upload FCM token after password login
      await _uploadFcmTokenAfterLogin();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Request OTP for Forgot Password
  Future<({String message, int retryAfterSeconds})?> forgotPasswordSendOtp(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.sendForgotPasswordOtp(phone);
      _isOtpSent = true;
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  /// Resend OTP for Forgot Password via TEXT channel
  Future<({String message, int retryAfterSeconds})?> forgotPasswordResendOtp(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.resendForgotPasswordOtp(phone);
      _isOtpSent = true;
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  /// Reset Password using OTP
  Future<bool> forgotPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.forgotPassword(
        phone: phone,
        otp: otp,
        newPassword: newPassword,
      );
      _isLoading = false;
      _isOtpSent = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Update current user's role and save to secure storage
  Future<bool> updateUserRole(String newRole) async {
    if (_currentUser == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _storageService.saveAuthData(
        token: _currentUser!.token ?? '',
        refreshToken: _currentUser!.refreshToken,
        role: newRole,
        userId: _currentUser!.userId,
      );

      _currentUser = UserModel(
        userId: _currentUser!.userId,
        role: newRole,
        token: _currentUser!.token,
        refreshToken: _currentUser!.refreshToken,
        name: _currentUser!.name,
        phone: _currentUser!.phone,
        status: _currentUser!.status,
        profileImage: _currentUser!.profileImage,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Fetch customer profile details
  Future<bool> fetchCustomerProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = await _authRepository.getCustomerProfile();
      _customerProfile = profile;
      if (_currentUser != null) {
        _currentUser = UserModel(
          userId: _currentUser!.userId,
          role: _currentUser!.role,
          token: _currentUser!.token,
          refreshToken: _currentUser!.refreshToken,
          name: profile.fullName.isNotEmpty ? profile.fullName : _currentUser!.name,
          phone: profile.phone.isNotEmpty ? profile.phone : _currentUser!.phone,
          status: _currentUser!.status,
          profileImage: profile.profileImage ?? _currentUser!.profileImage,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Update customer profile details
  Future<bool> updateCustomerProfile({
    String? dob,
    String? gender,
    String? bio,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedProfile = await _authRepository.updateCustomerProfile(
        dob: dob,
        gender: gender,
        bio: bio,
        emergencyContactName: emergencyContactName,
        emergencyContactPhone: emergencyContactPhone,
      );
      _customerProfile = updatedProfile;
      if (_currentUser != null) {
        _currentUser = UserModel(
          userId: _currentUser!.userId,
          role: _currentUser!.role,
          token: _currentUser!.token,
          refreshToken: _currentUser!.refreshToken,
          name: updatedProfile.fullName.isNotEmpty ? updatedProfile.fullName : _currentUser!.name,
          phone: updatedProfile.phone.isNotEmpty ? updatedProfile.phone : _currentUser!.phone,
          status: _currentUser!.status,
          profileImage: updatedProfile.profileImage ?? _currentUser!.profileImage,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  String? _lastUploadedImageUrl;
  String? get lastUploadedImageUrl => _lastUploadedImageUrl;

  /// Upload customer profile image and update local state
  Future<bool> updateProfileImage(String filePath, String fileName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate file size client-side (Must not exceed 1 MB)
      final file = File(filePath);
      if (await file.exists()) {
        final fileSize = await file.length();
        if (fileSize > 1024 * 1024) {
          _isLoading = false;
          _errorMessage = "Image size must not exceed 1 MB";
          notifyListeners();
          return false;
        }
      }

      final imageUrl = await _authRepository.uploadProfileImage(filePath, fileName);
      _lastUploadedImageUrl = imageUrl;
      
      // Update local customer profile if loaded
      if (_customerProfile != null) {
        _customerProfile = CustomerProfileModel(
          userId: _customerProfile!.userId,
          fullName: _customerProfile!.fullName,
          phone: _customerProfile!.phone,
          email: _customerProfile!.email,
          profileImage: imageUrl,
          role: _customerProfile!.role,
          rating: _customerProfile!.rating,
          totalBookings: _customerProfile!.totalBookings,
          gender: _customerProfile!.gender,
          dob: _customerProfile!.dob,
          bio: _customerProfile!.bio,
          emergencyContactName: _customerProfile!.emergencyContactName,
          emergencyContactPhone: _customerProfile!.emergencyContactPhone,
        );
      }

      // Update local current user
      if (_currentUser != null) {
        _currentUser = UserModel(
          userId: _currentUser!.userId,
          role: _currentUser!.role,
          token: _currentUser!.token,
          refreshToken: _currentUser!.refreshToken,
          name: _currentUser!.name,
          phone: _currentUser!.phone,
          status: _currentUser!.status,
          profileImage: imageUrl,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
