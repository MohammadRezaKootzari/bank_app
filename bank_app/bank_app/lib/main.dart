import 'package:flutter/material.dart';
import 'screens/login.dart';

void main() 
{
  runApp(const BankApp());
}

class BankApp extends StatelessWidget 
{
  const BankApp({super.key});

  @override
  Widget build(BuildContext context) 
  {
    return MaterialApp(
      title: 'سیستم مدیریت بانکی',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.light),
      home: LoginPage(),
    );
  }
}
