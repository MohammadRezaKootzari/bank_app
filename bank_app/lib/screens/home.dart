import 'package:flutter/material.dart';
import 'login.dart';
import 'transaction_history.dart';
import 'cart_to_cart.dart';
import 'buy_charge.dart';
import 'pay_bill.dart';
import 'UserProfilePage.dart'; 
import 'change_pin.dart';
import 'sheba_transfer.dart';
import 'group_list_page.dart';
import 'account_detail_page.dart'; 
import '../services/socket_service.dart';
import '../theme_manager.dart';

class HomePage extends StatefulWidget {
  String userName; 
  final String fullName; 
  final String cardNumber;
  final String accountBalance;
  final String sheba;
  final String nationalCode;
  final String accountNumber;

  HomePage({
    super.key, 
    required this.userName, 
    required this.fullName, 
    required this.cardNumber, 
    required this.accountBalance, 
    required this.sheba,
    required this.nationalCode,
    required this.accountNumber,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> 
{
  late String currentBalance;
  List<Map<String, String>> history = [];

  @override
  void initState() 
  {
    super.initState();
    currentBalance = widget.accountBalance;
    _loadHistoryFromServer();
  }

  Future<void> _loadHistoryFromServer() async {
    final res = await SocketService.sendMessage("GET_HISTORY,${widget.userName}");
    if (res.startsWith("HISTORY_DATA")) {
      List<String> records = res.split("|").skip(1).toList();
      if (mounted) {
        setState(() {
          history = records.map((r) {
            List<String> p = r.split(",");
            return {
              'sender': p.length > 1 ? p[1] : 'نامشخص',
              'receiver': p.length > 2 ? p[2] : 'نامشخص',
              'amount': p.length > 3 ? p[3] : '0',
              'date': p.length > 4 ? p[4] : '',
              'type': p.length > 5 ? p[5] : 'کارت به کارت',
              'desc': p.length > 6 ? p[6] : '',
              'status': 'موفق'
            };
          }).toList().reversed.toList();
        });
      }
    }
  }

  void _updateState(dynamic result) {
    if (result != null) {
      if (result is Map && result.containsKey('newBalance')) {
        setState(() => currentBalance = result['newBalance']!.toString());
      } else if (result is String) {
        setState(() => currentBalance = result);
      }
      _loadHistoryFromServer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.blue[50],
      appBar: AppBar(
        title: const Text('داشبورد اصلی', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.black : Colors.blue[600],
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      endDrawer: Drawer(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: isDark ? Colors.black : Colors.blue[600]), 
              child: Stack(
                children: [
                  const Center(child: Icon(Icons.account_circle, size: 80, color: Colors.white)),
                  Positioned(
                    left: 0, top: 0,
                    child: Row(
                      children: [
                        Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Colors.white, size: 20),
                        Switch(
                          value: isDark,
                          activeColor: Colors.orangeAccent,
                          onChanged: (val) => themeManager.toggleTheme(val),
                        ),
                      ],
                    ),
                  )
                ],
              )
            ),
            ListTile(
              leading: Icon(Icons.person, color: isDark ? Colors.blue[300] : Colors.blue),
              title: Text('پروفایل کاربری', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => UserProfilePage(currentName: widget.userName)));
                if (result != null && result is String) setState(() { widget.userName = result; });
              },
            ),
            // دکمه جدید جزئیات حساب
            ListTile(
              leading: Icon(Icons.info_outline, color: isDark ? Colors.green[300] : Colors.green),
              title: Text('اطلاعات حساب', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailPage(
                  fullName: widget.fullName,
                  nationalCode: widget.nationalCode,
                  accountNumber: widget.accountNumber,
                  cardNumber: widget.cardNumber,
                  sheba: widget.sheba,
                )));
              },
            ),
            ListTile(
              leading: Icon(Icons.group, color: isDark ? Colors.orange[300] : Colors.orange),
              title: Text('مدیریت گروه‌ها', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => GroupListPage(userName: widget.userName)));
                _updateState(result);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text('خروج از حساب', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistoryFromServer,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.white, 
                  border: Border.all(width: 2, color: isDark ? Colors.blue[400]! : Colors.black), 
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: isDark ? Colors.black45 : Colors.grey.withAlpha(50), blurRadius: 10, offset: const Offset(0, 5))]
                ),
                child: Column(
                  children: [
                    Text(widget.fullName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                    const SizedBox(height: 10),
                    Text(widget.cardNumber, style: TextStyle(fontSize: 20, letterSpacing: 2, color: isDark ? Colors.blue[200] : Colors.blue[900])),
                    const SizedBox(height: 5),
                    Text(widget.sheba, style: TextStyle(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[700], letterSpacing: 1)),
                    const Divider(thickness: 1.5, height: 30),
                    Text('موجودی: $currentBalance ریال', style: const TextStyle(fontSize: 19, color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              _serviceBox(context, title: 'کارت به کارت', icon: Icons.swap_horiz, onTap: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => CardToCardPage(senderCard: widget.cardNumber, userName: widget.userName)));
                _updateState(res);
              }),
              _serviceBox(context, title: 'تاریخچه تراکنش‌ها', icon: Icons.history, onTap: () async {
                await _loadHistoryFromServer(); 
                if (!mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionHistoryPage(transactions: history)));
              }),
              _serviceBox(context, title: 'خرید شارژ', icon: Icons.phone_android, onTap: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => BuyChargePage(userName: widget.userName)));
                _updateState(res);
              }),
              _serviceBox(context, title: 'پرداخت قبض', icon: Icons.receipt_long, onTap: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => PayBillPage(userName: widget.userName)));
                _updateState(res);
              }),
              _serviceBox(context, title: 'انتقال پایا (شبا)', icon: Icons.account_balance, onTap: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => ShebaTransferPage(senderSheba: widget.sheba, userName: widget.userName)));
                _updateState(res);
              }),
              _serviceBox(context, title: 'تغییر رمز کارت', icon: Icons.lock_outline, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePinPage()))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceBox(BuildContext context, {required String title, required IconData icon, required VoidCallback onTap}) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton.icon(
        icon: Icon(icon, size: 22),
        label: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark ? Colors.grey[850] : Colors.white, 
          foregroundColor: isDark ? Colors.white : Colors.black,
          side: BorderSide(width: 2, color: isDark ? Colors.blue[400]! : Colors.black87), 
          padding: const EdgeInsets.symmetric(vertical: 18), 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        ),
        onPressed: onTap,
      ),
    );
  }
}