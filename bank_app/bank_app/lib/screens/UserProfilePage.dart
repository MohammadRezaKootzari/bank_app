import 'package:flutter/material.dart';
import 'login.dart';
import 'home.dart';

class UserProfilePage extends StatelessWidget 
{
  UserProfilePage({super.key});

  final TextEditingController usernameController = TextEditingController(
    text: "AAAAA",
  );
  final TextEditingController passwordController = TextEditingController(
    text: "12345",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: const Text('پروفایل کاربری',style: TextStyle(fontWeight: FontWeight.bold,),),
        backgroundColor: const Color.fromARGB(255, 18, 159, 235),
      ),

      
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [


            TextField(
              controller: usernameController,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: const BorderSide(width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: const BorderSide(width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: usernameController,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: const BorderSide(width: 2),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(50),
                  borderSide: const BorderSide(width: 2),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // ویرایش اطلاعات
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: const Text(
                  'ویرایش اطلاعات',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 20),



            // // خروج از حساب
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // همه ی صفحات قبلی رو پاک کن
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => LoginPage()),
                    (route) => false, // هیچ صفحه ای رو باقی نذارش
                  );
                },
                style: OutlinedButton.styleFrom(
                 
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: const Text(
                  'خروج از حساب',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


