import 'package:flutter/material.dart';
import '../services/socket_service.dart';
import 'home.dart';
import 'register.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController userCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  bool isLoading = false;
  bool _obscurePass = true; // مسئول مخفی کردن یا نشان دادن ستاره‌ای رمز عبور هست.

  Future<void> _login() async {
    if (userCtrl.text.isEmpty || passCtrl.text.isEmpty) 
    {
      _showSnackBar("لطفاً نام کاربری و رمز عبور را وارد کنید", Colors.orange);
      return;
    }

    setState(() => isLoading = true);
    try {
      // ارسال درخواست لاگین به سرور
      final res = await SocketService.sendMessage("LOGIN,${userCtrl.text},${passCtrl.text}");
      
      if (!mounted) return;
      

      //تیکه‌تیکه کردن جواب سرور برای استفاده در اپلیکیشن
      if (res.startsWith("SUCCESS")) 
      {
        List<String> p = res.split(",");
        _showSnackBar("خوش آمدید", Colors.green);
        
        // هدایت به صفحه هوم با تمام اطلاعات دریافتی
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => HomePage(
            userName: p[1], 
            cardNumber: p[2], 
            accountBalance: p[3],
            sheba: p[4], 
            fullName: p.length > 5 ? p[5] : "کاربر گرامی",
            nationalCode: p.length > 6 ? p[6] : "وارد نشده", // کد ملی
            accountNumber: p.length > 7 ? p[7] : "وارد نشده", // شماره حساب
          ))
        );
      } 
      
      else 
      {
        String errorMsg = res.contains("FAILED:") ? res.split(":")[1] : "نام کاربری یا رمز عبور اشتباه است";
        _showSnackBar(errorMsg, Colors.red);
      }
    } catch (e) 
    {
      _showSnackBar("خطا در برقراری ارتباط با سرور", Colors.red);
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
        duration: const Duration(seconds: 2),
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
              Icon(Icons.account_balance_rounded, size: 80, color: isDark ? Colors.blue[300] : Colors.blue[800]),
              const SizedBox(height: 20),
              Text(
                'ورود به همراه بانک', 
                style: TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold, 
                  color: isDark ? Colors.white : Colors.blue[900]
                )
              ),
              const SizedBox(height: 40),
              _buildField(userCtrl, 'نام کاربری', Icons.person, false, isDark, null),
              const SizedBox(height: 15),
              _buildField(passCtrl, 'رمز عبور', Icons.lock, _obscurePass, isDark, () => setState(() => _obscurePass = !_obscurePass)),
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
                  onPressed: isLoading ? null : _login,
                  child: isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text('ورود به حساب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                    child: Text(
                      'ثبت‌نام کاربر جدید', 
                      style: TextStyle(color: isDark ? Colors.blue[200] : Colors.blue[900], fontWeight: FontWeight.bold)
                    ),
                  ),
                  Text('حساب ندارید؟', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }




  //مدیریت استایل ها
  Widget _buildField(TextEditingController controller, String hint, IconData icon, bool obscure, bool isDark, VoidCallback? toggle) 
  {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textAlign: TextAlign.center,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: isDark ? Colors.blue[300] : Colors.blue[800]),
        suffixIcon: toggle != null 
            ? IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: isDark ? Colors.white54 : Colors.grey), 
                onPressed: toggle
              ) 
            : null,
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? Colors.grey[850] : Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.white10 : Colors.blue.shade100)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.blue[400]! : Colors.blue)
        ),
      ),
    );
  }
}