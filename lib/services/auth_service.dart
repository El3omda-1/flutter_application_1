import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // متابعة حالة المستخدم (هل هو مسجل دخول أم لا)
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // تسجيل حساب جديد بالبريد وكلمة المرور
  Future<User?> registerWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('خطأ في التسجيل: ${e.toString()}');
      return null;
    }
  }

  // تسجيل الدخول بالبريد وكلمة المرور
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('خطأ في تسجيل الدخول: ${e.toString()}');
      return null;
    }
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print('خطأ في تسجيل الخروج: ${e.toString()}');
    }
  }
}