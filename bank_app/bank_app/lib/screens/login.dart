import 'package:flutter/material.dart';
import 'home.dart';
import 'register.dart';

class LoginPage extends StatelessWidget 
{
  LoginPage({super.key});

  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();

  OutlineInputBorder _border() 
  {  // تابع ساخت بوردر
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: const BorderSide(width: 2),
    );
  }


                   // دکمه ها 
  Widget _whiteButton({required String text, required VoidCallback onPressed}) 
  {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton( // تنظیم حاشیه ی دکمه ها
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          side: const BorderSide(width: 2),
          shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      body: Container(
        width: double.infinity,
        height: double.infinity,

        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'به سیستم مدیریت بانکی خوش آمدید',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 70),

                TextField(
                  controller: username,
                  // ویژگی ظاهری فیلد
                  decoration: InputDecoration(
                    hintText: 'نام کاربری',
                    border: _border(),
                    // استایل زمانی که کاربر کلیک نکرده
                    enabledBorder: _border(),
                    // استایل زمان که کاربر کلیک کرده
                    focusedBorder: _border(),
                    contentPadding: const EdgeInsets.symmetric(
                      // اندازه ی باکس
                      vertical: 18,
                      // فاصله ی نوشته تا خط باکس
                      horizontal: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'رمز',
                    border: _border(),
                    enabledBorder: _border(),
                    focusedBorder: _border(),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 20),


                

                _whiteButton(
                  text: 'ورود',
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => HomePage()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                _whiteButton(
                  text: 'ثبت نام',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RegisterPage()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
