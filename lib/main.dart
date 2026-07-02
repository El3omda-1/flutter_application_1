import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';
import 'views/auth_wrapper.dart';
import 'notification_helper.dart'; // 1. استيراد ملف الإشعارات الجديد

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // تهيئة الإشعارات والمنبهات للنظامين
  await NotificationHelper.init(); // 2. تفعيل خدمة التنبيهات

  // إجبار قاعدة البيانات على استخدام الرابط المباشر (URL) الخاص بمشروعك على الويندوز
  if (ThemeData().platform == TargetPlatform.windows || const bool.fromEnvironment('dart.library.html')) {
    FirebaseDatabase.instance.databaseURL = "https://pengo-farm-default-rtdb.firebaseio.com/";
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ادارة مزرعة الحمام اللاحم الفرنسي',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF12161A),
        primaryColor: const Color(0xFF1E3A34),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2D6A4F),
          secondary: Color(0xFFD4AF37),
          surface: Color(0xFF1A1F26),
          error: Color(0xFFCF6679),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1F26),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Segoe UI',
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1F26),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF222831),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2D6A4F), width: 1.5),
          ),
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}