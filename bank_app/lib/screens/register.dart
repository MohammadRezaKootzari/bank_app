import 'package:flutter/material.dart';
import 'dart:math'; 
import '../services/socket_service.dart';
import 'home.dart';

class RegisterPage extends StatefulWidget 
{
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> 
{
  final TextEditingController user = TextEditingController();
  final TextEditingController pass = TextEditingController();
  final TextEditingController confirm = TextEditingController();
  bool isLoading = false;
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  final List<String> firstNames = ['رضا', 'علی', 'امیر', 'محمد', 'سامان', 'سعید', 'سارا', 'مریم', 'نیلوفر', 'مهدی', 'حسین', 'زهرا'];
  final List<String> lastNames = ['رضایی', 'حسینی', 'احمدی', 'باقری', 'مرادی', 'هاشمی', 'کریمی', 'موسوی', 'صادقی', 'نظری'];

  String _generateRandomName() 
  {
    final random = Random();
    String fName = firstNames[random.nextInt(firstNames.length)];
    String lName = lastNames[random.nextInt(lastNames.length)];
    return "$fName $lName";
  }

  Future<void> _register() async 
  {
    if (user.text.isEmpty) {
      _showSnackBar("لطفاً نام کاربری را وارد کنید", Colors.orange);
      return;
    }
    if (pass.text != confirm.text) 
    {
      _showSnackBar("رمز عبور و تکرار آن مطابقت ندارند", Colors.red);
      return;
    }
    if (pass.text.length < 4) 
    {
      _showSnackBar("رمز عبور باید حداقل ۴ رقم باشد", Colors.orange);
      return;
    }

    setState(() => isLoading = true);
    String fullName = _generateRandomName();

    try {
      final res = await SocketService.sendMessage("REGISTER,${user.text},${pass.text},$fullName");
      if (!mounted) return;

      if (res.startsWith("SUCCESS")) 
      {
        List<String> p = res.split(",");
        _showSnackBar("ثبت‌نام با موفقیت انجام شد", Colors.green);
        
        // هدایت به HomePage با دریافت تمامی پارامترهای جدید از سرور
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => HomePage(
            userName: p[1], 
            cardNumber: p[2], 
            accountBalance: p[3],
            sheba: p[4], 
            fullName: p.length > 5 ? p[5] : fullName,
            nationalCode: p.length > 6 ? p[6] : "تولید نشده", // کد ملی جدید
            accountNumber: p.length > 7 ? p[7] : "تولید نشده", // شماره حساب جدید
          ))
        );
      } else {
        _showSnackBar(res, Colors.red);
      }
    } catch (e) 
    {
      _showSnackBar("خطا در اتصال به سرور", Colors.red);
    } 
    finally 
    { 
      if (mounted) setState(() => isLoading = false); 
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(message, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Vazir')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.blue[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add_rounded, size: 80, color: isDark ? Colors.blue[300] : Colors.blue[800]),
              const SizedBox(height: 20),
              Text('ایجاد حساب کاربری', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.blue[900])),
              const SizedBox(height: 40),
              _buildField(user, 'نام کاربری (انگلیسی)', Icons.person, false, isDark, null),
              const SizedBox(height: 15),
              _buildField(pass, 'رمز عبور', Icons.lock, _obscurePass, isDark, () => setState(() => _obscurePass = !_obscurePass)),
              const SizedBox(height: 15),
              _buildField(confirm, 'تکرار رمز عبور', Icons.lock_clock, _obscureConfirm, isDark, () => setState(() => _obscureConfirm = !_obscureConfirm)),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.blue[700] : Colors.blue[800],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    elevation: 5,
                  ),
                  onPressed: isLoading ? null : _register,
                  child: isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text('تایید و ثبت‌نام', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('قبلاً ثبت‌نام کرده‌اید؟ ورود', style: TextStyle(color: isDark ? Colors.blue[200] : Colors.blue[900])),
              )
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildField(TextEditingController controller, String hint, IconData icon, bool obscure, bool isDark, VoidCallback? toggle) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textAlign: TextAlign.center,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: isDark ? Colors.blue[300] : Colors.blue[800]),
        suffixIcon: toggle != null ? IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: isDark ? Colors.white54 : Colors.grey), onPressed: toggle) : null,
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? Colors.grey[850] : Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(50), borderSide: BorderSide(width: 2, color: isDark ? Colors.white10 : Colors.blue.shade100)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(50), borderSide: BorderSide(width: 2, color: isDark ? Colors.blue[400]! : Colors.blue)),
      ),
    );
  }
}