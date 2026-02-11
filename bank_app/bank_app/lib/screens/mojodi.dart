import 'package:flutter/material.dart';
import 'home.dart';

class BalanceInquiryPage extends StatelessWidget 
{
  const BalanceInquiryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: const Text('موجودی',style: TextStyle(fontWeight: FontWeight.bold,),),
        backgroundColor: const Color.fromARGB(255, 18, 159, 235),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
           
            TextField(
              textAlign: TextAlign.center,
              decoration: _inputDecoration('شماره کارت'),
            ),
            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    textAlign: TextAlign.center,
                    decoration: _inputDecoration('CVV2'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    textAlign: TextAlign.center,
                    decoration: _inputDecoration('ماه'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    textAlign: TextAlign.center,
                    decoration: _inputDecoration('سال'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // رمز پویا
            TextField(
              textAlign: TextAlign.center,
              decoration: _inputDecoration('رمز پویا'),
            ),

            const SizedBox(height: 30),

            // دکمه استعلام
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  side: const BorderSide( width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: const Text(
                  'استعلام',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // استایل مشترک باکس‌ها
  static InputDecoration _inputDecoration(String hint) 
  {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontWeight: FontWeight.bold),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide( width: 2),
      ),


      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide( width: 2),
      ),

      
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: Colors.black, width: 2),
      ),
    );
  }
}
