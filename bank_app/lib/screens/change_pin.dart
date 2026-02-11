import 'package:flutter/material.dart';

class ChangePinPage extends StatelessWidget {
  const ChangePinPage({super.key});

  @override
  Widget build(BuildContext context) {
    // تشخیص وضعیت تم (روشن یا تاریک)
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // استفاده از پس‌زمینه هوشمند
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('تغییر رمز کارت', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextField(
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              obscureText: true,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('رمز فعلی کارت', isDark),
            ),
            const SizedBox(height: 20),
            TextField(
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              obscureText: true,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('رمز جدید کارت', isDark),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('رمز کارت با موفقیت تغییر یافت')),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  // تغییر هوشمند رنگ دکمه
                  backgroundColor: isDark ? Colors.blue[700] : Colors.white,
                  foregroundColor: isDark ? Colors.white : Colors.black,
                  side: BorderSide(width: 2, color: isDark ? Colors.blue : Colors.black),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                ),
                child: const Text('ثبت تغییرات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, bool isDark) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black, fontWeight: FontWeight.bold),
      filled: true,
      // تغییر هوشمند رنگ داخل باکس ورودی
      fillColor: isDark ? Colors.grey[850] : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50), 
        borderSide: BorderSide(width: 2, color: isDark ? Colors.blue : Colors.black)
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50), 
        borderSide: BorderSide(width: 2, color: isDark ? Colors.blue.withOpacity(0.5) : Colors.black)
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50), 
        borderSide: const BorderSide(width: 2, color: Colors.blue)
      ),
    );
  }
}