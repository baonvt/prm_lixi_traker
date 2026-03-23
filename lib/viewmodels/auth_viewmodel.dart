import 'dart:async';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path_provider/path_provider.dart';

/// ViewModel cho Authentication
/// Sử dụng Firebase Auth: Google Sign-In (v7.x API) + Email/Password với xác minh email
class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool _googleSignInInitialized = false;
  String? _googleInitError;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  String get displayName =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@').first ??
      'Khách';
  String get email => _auth.currentUser?.email ?? '';
  String? get photoURL => _auth.currentUser?.photoURL;
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  bool get isPasswordProvider {
    if (_auth.currentUser == null) return false;
    return _auth.currentUser!.providerData.any(
      (info) => info.providerId == 'password',
    );
  }

  AuthViewModel() {
    // Lắng nghe thay đổi trạng thái auth từ Firebase
    _auth.authStateChanges().listen((user) {
      notifyListeners();
    });
    // Khởi tạo Google Sign In (v7.x: phải gọi initialize() đúng 1 lần)
    _initGoogleSignIn();
  }

  /// Khởi tạo Google Sign-In (v7.x API)
  Future<void> _initGoogleSignIn() async {
    try {
      await _googleSignIn.initialize();
      _googleSignInInitialized = true;
      _googleInitError = null;
      debugPrint('✅ Google Sign-In initialized successfully');
    } catch (e) {
      _googleInitError = e.toString();
      _googleSignInInitialized = false;
      debugPrint('❌ Google Sign-In initialization error: $e');
    }
  }

  // ══════════════════════════════════
  //  ĐĂNG NHẬP BẰNG GOOGLE
  // ══════════════════════════════════

  /// Đăng nhập bằng tài khoản Google (Gmail)
  Future<bool> signInWithGoogle() async {
    // Nếu chưa khởi tạo, thử lại một lần
    if (!_googleSignInInitialized) {
      await _initGoogleSignIn();
    }

    if (!_googleSignInInitialized) {
      _errorMessage =
          'Google Sign-In chưa sẵn sàng. Lỗi: ${_googleInitError ?? "Không xác định"}';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // v7.x: Dùng authenticate() để hiển thị dialog chọn tài khoản Google
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Lấy idToken từ authentication
      final String? idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        _isLoading = false;
        _errorMessage =
            'Không lấy được idToken từ Google. Vui lòng kiểm tra cấu hình SHA-1 trên Firebase Console.';
        notifyListeners();
        return false;
      }

      // Lấy accessToken qua authorizationClient
      String? accessToken;
      try {
        final clientAuth = await googleUser.authorizationClient.authorizeScopes(
          ['email', 'profile'],
        );
        accessToken = clientAuth.accessToken;
      } catch (e) {
        // accessToken không bắt buộc cho Firebase, chỉ cần idToken
        debugPrint('Authorization scopes failed (non-critical): $e');
      }

      // Tạo credential cho Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      // Đăng nhập vào Firebase
      await _auth.signInWithCredential(credential);

      _isLoading = false;
      notifyListeners();
      return true;
    } on GoogleSignInException catch (e) {
      _isLoading = false;
      if (e.code == GoogleSignInExceptionCode.canceled) {
        _errorMessage = 'Đã hủy đăng nhập Google.';
      } else {
        _errorMessage =
            'Lỗi Google Sign-In (${e.code}): ${e.description ?? ""}';
      }
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getFirebaseErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Đăng nhập Google thất bại: $e';
      notifyListeners();
      return false;
    }
  }

  // ══════════════════════════════════
  //  ĐĂNG KÝ BẰNG EMAIL + XÁC MINH
  // ══════════════════════════════════

  /// Đăng ký tài khoản mới bằng email và password
  /// Sau khi đăng ký thành công sẽ gửi email xác minh
  Future<bool> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        password.trim().isEmpty) {
      _errorMessage = 'Vui lòng nhập đầy đủ thông tin';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      // Tạo tài khoản mới
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Cập nhật tên hiển thị
      await userCredential.user?.updateDisplayName(name.trim());

      // Gửi email xác minh
      await userCredential.user?.sendEmailVerification();

      // Đăng xuất ngay sau khi đăng ký để yêu cầu xác minh email trước
      await _auth.signOut();

      _isLoading = false;
      _successMessage =
          'Đăng ký thành công! Vui lòng kiểm tra email "$email" (kể cả thư mục Spam) để xác minh tài khoản.';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getFirebaseErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Có lỗi xảy ra: $e';
      notifyListeners();
      return false;
    }
  }

  // ══════════════════════════════════
  //  ĐĂNG NHẬP BẰNG EMAIL
  // ══════════════════════════════════

  /// Đăng nhập bằng email và password
  /// Kiểm tra email đã xác minh chưa
  Future<bool> signInWithEmail(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      _errorMessage = 'Vui lòng nhập đầy đủ thông tin';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Kiểm tra email đã xác minh chưa
      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        // Gửi lại email xác minh
        await userCredential.user!.sendEmailVerification();
        await _auth.signOut();

        _isLoading = false;
        _errorMessage =
            'Email chưa được xác minh. Chúng tôi đã gửi lại email xác minh. Vui lòng kiểm tra hộp thư (kể cả Spam).';
        notifyListeners();
        return false;
      }

      _isLoading = false;
      _successMessage = 'Đăng nhập thành công!';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getFirebaseErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Đăng nhập thất bại. Vui lòng thử lại.';
      notifyListeners();
      return false;
    }
  }

  // ══════════════════════════════════
  //  QUÊN MẬT KHẨU
  // ══════════════════════════════════

  /// Gửi email đặt lại mật khẩu
  Future<bool> sendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      _errorMessage = 'Vui lòng nhập email';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      _isLoading = false;
      _successMessage =
          'Đã gửi email đặt lại mật khẩu đến "$email". Vui lòng kiểm tra hộp thư (kể cả Spam).';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getFirebaseErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Có lỗi xảy ra. Vui lòng thử lại.';
      notifyListeners();
      return false;
    }
  }

  // ══════════════════════════════════
  //  GỬI LẠI EMAIL XÁC MINH
  // ══════════════════════════════════

  /// Gửi lại email xác minh cho user hiện tại
  Future<bool> resendVerificationEmail() async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _auth.currentUser?.sendEmailVerification();
      _isLoading = false;
      _successMessage =
          'Đã gửi lại email xác minh. Vui lòng kiểm tra hộp thư (kể cả Spam).';
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Không thể gửi email. Vui lòng thử lại sau.';
      notifyListeners();
      return false;
    }
  }

  // ══════════════════════════════════
  //  ĐĂNG XUẤT
  // ══════════════════════════════════

  Future<void> logout() async {
    try {
      await _googleSignIn.disconnect();
    } catch (_) {
      // Nếu disconnect fail (chưa sign in bằng Google), bỏ qua
    }
    await _auth.signOut();
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // ══════════════════════════════════
  //  ĐỔI MẬT KHẨU & ẢNH ĐẠI DIỆN
  // ══════════════════════════════════

  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (_auth.currentUser == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final email = _auth.currentUser!.email;
      if (email == null) {
        throw Exception('Không có email liên kết để đổi mật khẩu.');
      }

      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      await _auth.currentUser!.reauthenticateWithCredential(credential);
      await _auth.currentUser!.updatePassword(newPassword);

      _isLoading = false;
      _successMessage = 'Đổi mật khẩu thành công!';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getFirebaseErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Lỗi đổi mật khẩu: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfilePhoto(File imageFile) async {
    if (_auth.currentUser == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final String uid = _auth.currentUser!.uid;
    // Thêm timestamp để ép Flutter không dùng nhầm ảnh cũ trong Cache
    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      final Reference storageRef = FirebaseStorage.instance.ref().child(
        'avatars/${uid}_$timestamp.jpg',
      );
      await storageRef.putFile(imageFile);
      final String downloadUrl = await storageRef.getDownloadURL();
      await _auth.currentUser!.updatePhotoURL(downloadUrl);

      _isLoading = false;
      _successMessage = 'Cập nhật ảnh đại diện thành công';
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Firebase Storage failed: $e, using local storage fallback');
      try {
        final directory = await getApplicationDocumentsDirectory();
        final String localPath =
            '${directory.path}/avatar_${uid}_$timestamp.jpg';
        await imageFile.copy(localPath);
        await _auth.currentUser!.updatePhotoURL(localPath);

        _isLoading = false;
        _successMessage = 'Cập nhật ảnh (lưu trên máy) thành công!';
        notifyListeners();
        return true;
      } catch (localErr) {
        _isLoading = false;
        _errorMessage = 'Lỗi cập nhật ảnh: $localErr';
        notifyListeners();
        return false;
      }
    }
  }

  // ══════════════════════════════════
  //  TIỆN ÍCH
  // ══════════════════════════════════

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  /// Chuyển mã lỗi Firebase thành thông báo tiếng Việt
  String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
        return 'Mật khẩu không đúng.';
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng.';
      case 'email-already-in-use':
        return 'Email này đã được sử dụng. Vui lòng dùng email khác.';
      case 'weak-password':
        return 'Mật khẩu quá yếu. Vui lòng dùng ít nhất 6 ký tự.';
      case 'invalid-email':
        return 'Định dạng email không hợp lệ.';
      case 'too-many-requests':
        return 'Quá nhiều lần thử. Vui lòng đợi một lúc rồi thử lại.';
      case 'network-request-failed':
        return 'Lỗi mạng. Vui lòng kiểm tra kết nối internet.';
      case 'operation-not-allowed':
        return 'Phương thức đăng nhập này chưa được bật. Vui lòng vào Firebase Console > Authentication > Sign-in method để bật.';
      case 'account-exists-with-different-credential':
        return 'Tài khoản đã tồn tại với phương thức đăng nhập khác.';
      default:
        return 'Đã xảy ra lỗi ($code). Vui lòng thử lại.';
    }
  }
}
