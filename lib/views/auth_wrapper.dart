import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/views/main_navigation_view.dart';
import '../services/auth_service.dart';
import 'login_view.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService auth = AuthService();

    return StreamBuilder<User?>(
      stream: auth.user,
      builder: (context, snapshot) {
        // إذا كان الفحص مستمراً
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        // إذا كان هناك مستخدم مسجل دخوله بالفعل
        if (snapshot.hasData && snapshot.data != null) {
          return const MainNavigationView();
        }
        
        // إذا لم يكن هناك مستخدم مسجل
        return const LoginView();
      },
    );
  }
}