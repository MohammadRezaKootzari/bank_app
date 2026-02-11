import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AccountDetailPage extends StatelessWidget {
  final String fullName;
  final String nationalCode;
  final String accountNumber;
  final String cardNumber;
  final String sheba;

  const AccountDetailPage({
    super.key,
    required this.fullName,
    required this.nationalCode,
    required this.accountNumber,
    required this.cardNumber,
    required this.sheba,
  });

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$label کپی شد", textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Vazir')),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("جزئیات حساب بانکی", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: isDark ? Colors.blue.withOpacity(0.3) : Colors.grey[300]!),
                boxShadow: [if (!isDark) BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: Column(
                children: [
                  _infoRow("نام و نام خانوادگی", fullName, Icons.person_outline, isDark),
                  const Divider(),
                  _infoRow("کد ملی", nationalCode, Icons.badge_outlined, isDark),
                  const Divider(),
                  _infoRow("شماره حساب", accountNumber, Icons.account_balance_outlined, isDark),
                  const Divider(),
                  _copyableRow(context, "شماره کارت", cardNumber, Icons.credit_card, isDark),
                  const Divider(),
                  _copyableRow(context, "شماره شبا", sheba, Icons.vignette_outlined, isDark),
                  const Divider(),
                  _infoRow("وضعیت حساب", "فعال", Icons.check_circle_outline, isDark, textColor: Colors.green),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value, IconData icon, bool isDark, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textColor ?? (isDark ? Colors.white : Colors.black))),
          Row(
            children: [
              Text(title, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
              const SizedBox(width: 10),
              Icon(icon, size: 20, color: Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _copyableRow(BuildContext context, String title, String value, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.copy, size: 18, color: Colors.grey),
            onPressed: () => _copyToClipboard(context, value, title),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(title, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                    const SizedBox(width: 10),
                    Icon(icon, size: 20, color: Colors.blue),
                  ],
                ),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}