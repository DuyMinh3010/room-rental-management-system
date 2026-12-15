import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  GoogleAuthService._();

  // Web OAuth Client ID (client_type: 3) từ Firebase project quan-li-phong.
  static const String serverClientId =
      '744238998639-krci5o2vka5gnjfiagmkdv23ismp461q.apps.googleusercontent.com';

  static bool _initialized = false;
  static Future<void>? _initFuture;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    try {
      await (_initFuture ??= GoogleSignIn.instance.initialize(
        serverClientId: serverClientId,
      )).timeout(const Duration(seconds: 10));
      _initialized = true;
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  static bool _looksLikeOAuthConfigError(String text) {
    final lower = text.toLowerCase();
    return lower.contains('reauth') ||
        lower.contains('developer') ||
        lower.contains('12500') ||
        lower.contains('10:') ||
        lower.contains('[16]') ||
        lower.contains('oauth') ||
        lower.contains('sha') ||
        lower.contains('client') ||
        lower.contains('config') ||
        lower.contains('mismatch');
  }

  /// Mở hộp thoại chọn tài khoản Google và đăng nhập Firebase Auth.
  /// Trả về `null` nếu người dùng chủ động đóng hộp thoại / hủy đăng nhập.
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      await ensureInitialized();
    } on TimeoutException {
      throw StateError(
        'Không khởi tạo được Google Play Services kịp thời. Vui lòng thử lại.',
      );
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('GoogleSignIn init PlatformException: ${e.code} ${e.message}');
      }
      throw StateError(
        'Không khởi tạo được dịch vụ đăng nhập Google. Vui lòng thử lại.',
      );
    }

    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw StateError(
        'Nền tảng này chưa hỗ trợ đăng nhập Google trực tiếp.',
      );
    }

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance
          .authenticate()
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw StateError(
        'Google Play Services phản hồi quá lâu. '
        'Hãy đóng hộp thoại Google (nếu còn mở) rồi thử đăng nhập lại.',
      );
    } on GoogleSignInException catch (e) {
      final detail = e.description?.trim() ?? '';
      if (kDebugMode) {
        debugPrint(
          'GoogleSignInException: code=${e.code.name}, description=$detail, details=${e.details}',
        );
      }

      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          final lower = detail.toLowerCase();
          if (lower.contains('28436') || lower.contains('blocked')) {
            throw StateError(
              'Google tạm khóa hộp thoại đăng nhập do hủy nhiều lần liên tiếp. '
              'Vui lòng thử lại sau ít phút hoặc đăng nhập bằng Email.',
            );
          }
          if (detail.isNotEmpty && _looksLikeOAuthConfigError(detail)) {
            throw StateError(
              'Xác thực Google chưa thành công do cấu hình OAuth chưa khớp. '
              'Vui lòng thử lại hoặc đăng nhập bằng Email.',
            );
          }
          return null;
        case GoogleSignInExceptionCode.interrupted:
          throw StateError(
            'Quá trình đăng nhập Google bị gián đoạn. Vui lòng thử lại.',
          );
        case GoogleSignInExceptionCode.clientConfigurationError:
          throw StateError(
            'Cấu hình đăng nhập Google chưa khớp trên thiết bị này. Vui lòng thử lại sau.',
          );
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw StateError(
            'Thiết bị chưa sẵn sàng dịch vụ Google Play Services. Vui lòng cập nhật và thử lại.',
          );
        case GoogleSignInExceptionCode.uiUnavailable:
          throw StateError(
            'Không thể hiển thị hộp thoại đăng nhập Google lúc này. Vui lòng thử lại.',
          );
        case GoogleSignInExceptionCode.userMismatch:
          throw StateError(
            'Tài khoản Google không khớp với phiên đăng nhập hiện tại. Vui lòng thử lại.',
          );
        case GoogleSignInExceptionCode.unknownError:
          final lower = detail.toLowerCase();
          if (lower.contains('no credential') ||
              lower.contains('no_credential') ||
              lower.contains('cannot find a matching credential')) {
            throw StateError(
              'Không tìm thấy tài khoản Google khả dụng trên thiết bị. '
              'Hãy kiểm tra đã đăng nhập tài khoản Google trên máy và thử lại.',
            );
          }
          if (_looksLikeOAuthConfigError(detail)) {
            throw StateError(
              'Xác thực Google chưa thành công. Vui lòng kiểm tra mạng hoặc đăng nhập bằng Email.',
            );
          }
          throw StateError(
            'Đăng nhập Google không thành công. Vui lòng kiểm tra kết nối mạng và thử lại.',
          );
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('GoogleSignIn PlatformException: ${e.code} ${e.message}');
      }
      throw StateError(
        'Không thể kết nối dịch vụ đăng nhập Google. Vui lòng thử lại.',
      );
    }

    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Không lấy được ID Token từ Google. Kiểm tra cấu hình Web Client ID và thử lại.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    try {
      return await FirebaseAuth.instance
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw StateError(
        'Kết nối xác thực Firebase quá thời gian chờ. Vui lòng kiểm tra mạng và thử lại.',
      );
    }
  }

  /// Đăng xuất khỏi cả Firebase Auth và phiên Google Sign-In.
  static Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Đảm bảo vẫn dọn phiên Google Sign-In bên dưới.
    } finally {
      try {
        await ensureInitialized();
        await GoogleSignIn.instance
            .signOut()
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Bỏ qua nếu thiết bị không có Google Play Services hoặc chưa đăng nhập Google.
      }
    }
  }
}
