import 'package:flutter/material.dart';
import 'accounts.dart';
import 'groups.dart';
import 'UserProfilePage.dart';
import 'login.dart';
import 'cart_to_cart.dart';
import 'mojodi.dart';

class HomePage extends StatelessWidget 
{
  HomePage({super.key});


  final String userName = "محمدرضا کوت زری";
  final String bankName = "بانک شهر";
  final int accountBalance = 10000000;

// ساخت باکس میانبرها دکمه ها
  Widget _serviceBox({required String title, required VoidCallback onTap}) 
  {
    return Container(
      width: double.infinity,
      //فاصله ی بیرونی باکس
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: OutlinedButton(
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              color: Color.fromARGB(255, 0, 0, 0),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(width: 2),
          padding: const EdgeInsets.symmetric(vertical: 20),// سایز باکس
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        onPressed: onTap,
      ),
    );
  }


  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: const Text('داشبورد اصلی',style: TextStyle( fontWeight: FontWeight.bold,),),
        backgroundColor: const Color.fromARGB(255, 18, 159, 235),

        // منوی سمت راست
        actions: 
        [
          PopupMenuButton<String>(
            color: const Color.fromARGB(255, 255, 255, 255),
            icon: const Icon(Icons.menu),

            onSelected: (value) 
            {
              if (value == 'profile') 
              {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserProfilePage()),
                );
              } 
              else if (value == 'accounts') 
              {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AccountsPage()),
                );
              } 
              else if (value == 'groups') 
              {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GroupsPage()),
                );
              } 
              else if (value == 'logout') 
              {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                );
              }
            },

            itemBuilder: (BuildContext context) 
            {
              return const 
              [
                PopupMenuItem(
                  value: 'profile',
                  child: Text(
                    'حساب کاربری',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                
                PopupMenuItem(
                  value: 'accounts',
                  child: Text(
                    'مدیریت حساب‌ها',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),


                PopupMenuItem(
                  value: 'groups',
                  child: Text(
                    'گروه‌های مشترک',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),


                PopupMenuItem(
                  value: 'logout',
                  child: Text(
                    'خروج',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),


              ];
            },
          ),
        ],
      ),


      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(
          children: 
          [
            Container(
              width: double.infinity,

              // متن داخل باکس اطلاعات
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '$userName',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),


                  Text(
                    '$bankName',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),


                  Text(
                    'موجودی: $accountBalance ریال',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 3, 192, 9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),


            _serviceBox(
              title: 'کارت به کارت',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CardToCardPage()),
                );
              },
            ),


            _serviceBox(
              title: 'موجودی',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BalanceInquiryPage()),
                );
              },
            ),

            
            _serviceBox(
              title: 'پرداخت قبض',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AccountsPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

