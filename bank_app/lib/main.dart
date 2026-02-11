import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'theme_manager.dart';

void main() {
  runApp(const BankApp());
}

class BankApp extends StatefulWidget {
  const BankApp({super.key});

  @override
  State<BankApp> createState() => _BankAppState();
}

class _BankAppState extends State<BankApp> {
  @override
  void initState() {
    super.initState();
    // گوش دادن به تغییرات تم برای بازسازی آنی کل اپلیکیشن
    themeManager.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سیستم مدیریت بانکی',
      debugShowCheckedModeBanner: false,
      themeMode: themeManager.themeMode,
      
      // --- تنظیمات تم روشن (دقیقا مطابق سلیقه تو) ---
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.blue[50], // همان آبی کمرنگ همیشگی
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[600], // هدر آبی پررنگ
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // --- تنظیمات تم تاریک ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[900], // پس‌زمینه تیره برای شب
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.black, // هدر مشکی در حالت تاریک
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const LoginPage(),
    );
  }
}