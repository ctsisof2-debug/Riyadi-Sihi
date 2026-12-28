import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthResult {
  final bool success;
  final String email;
  final String provider;
  final String displayName;
  final String? errorArabic;

  const AuthResult({
    required this.success,
    this.email = '',
    this.provider = '',
    this.displayName = '',
    this.errorArabic,
  });
}

class AuthService {
  static bool _firebaseReady = false;

  static Future<void> tryInitFirebase() async {
    if (_firebaseReady) return;
    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
    } catch (_) {
      _firebaseReady = false;
    }
  }

  static bool get isFirebaseReady => _firebaseReady;

  static String translateAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'لا يوجد حساب مسجل بهذا البريد الإلكتروني.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
        case 'email-already-in-use':
          return 'هذا البريد الإلكتروني مستخدم مسبقاً.';
        case 'weak-password':
          return 'كلمة المرور ضعيفة، يرجى اختيار 6 أحرف على الأقل.';
        case 'invalid-email':
          return 'صيغة البريد الإلكتروني غير صحيحة.';
        case 'network-request-failed':
          return 'تعذر الاتصال بالإنترنت، يرجى المحاولة لاحقاً.';
        case 'operation-not-allowed':
          return 'طريقة تسجيل الدخول هذه غير مفعلة حالياً في Firebase.';
        default:
          return 'تعذر تسجيل الدخول: ${e.message ?? e.code}';
      }
    }
    return 'حدث خطأ غير متوقع أثناء تسجيل الدخول. حاول مرة أخرى.';
  }

  static Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    bool isRegister = false,
  }) async {
    await tryInitFirebase();
    final trimmed = email.trim();
    if (!trimmed.contains('@') || password.trim().length < 6) {
      return const AuthResult(
        success: false,
        errorArabic: 'يرجى إدخال بريد إلكتروني صحيح وكلمة مرور من 6 أحرف على الأقل.',
      );
    }
    if (!_firebaseReady) {
      return AuthResult(
        success: true,
        email: trimmed,
        provider: 'Email (محلي)',
        displayName: trimmed.split('@').first,
      );
    }
    try {
      final cred = isRegister
          ? await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: trimmed,
              password: password.trim(),
            )
          : await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: trimmed,
              password: password.trim(),
            );
      final user = cred.user;
      return AuthResult(
        success: true,
        email: user?.email ?? trimmed,
        provider: 'Email',
        displayName: user?.displayName ?? trimmed.split('@').first,
      );
    } catch (e) {
      return AuthResult(success: false, errorArabic: translateAuthError(e));
    }
  }

  static Future<AuthResult> signInWithGoogle() async {
    await tryInitFirebase();
    if (!_firebaseReady) {
      return const AuthResult(
        success: false,
        errorArabic: 'تسجيل الدخول بحساب Google يتطلب إضافة ملف google-services.json في إعدادات المشروع.',
      );
    }
    try {
      final gUser = await GoogleSignIn().signIn();
      if (gUser == null) {
        return const AuthResult(success: false, errorArabic: 'تم إلغاء تسجيل الدخول بحساب Google.');
      }
      final gAuth = await gUser.authentication;
      final cred = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );
      final userCred = await FirebaseAuth.instance.signInWithCredential(cred);
      return AuthResult(
        success: true,
        email: userCred.user?.email ?? gUser.email,
        provider: 'Google',
        displayName: userCred.user?.displayName ?? gUser.displayName ?? 'مستخدم Google',
      );
    } catch (e) {
      return AuthResult(success: false, errorArabic: translateAuthError(e));
    }
  }

  static Future<AuthResult> signInAsGuest() async {
    await tryInitFirebase();
    if (!_firebaseReady) {
      return const AuthResult(
        success: true,
        email: 'guest@riyadi.local',
        provider: 'ضيف',
        displayName: 'بطل ضيف',
      );
    }
    try {
      final userCred = await FirebaseAuth.instance.signInAnonymously();
      return AuthResult(
        success: true,
        email: userCred.user?.uid ?? 'guest',
        provider: 'ضيف (Firebase)',
        displayName: 'بطل ضيف',
      );
    } catch (e) {
      return AuthResult(success: false, errorArabic: translateAuthError(e));
    }
  }

  static Future<void> syncUserProfile(Map<String, dynamic> data) async {
    await tryInitFirebase();
    if (!_firebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));
    } catch (_) {}
  }

  static Future<void> signOut() async {
    if (_firebaseReady) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
  }
}
