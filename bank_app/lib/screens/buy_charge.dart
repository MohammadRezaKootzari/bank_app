import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class BuyChargePage extends StatefulWidget 
{
  final String userName;
  const BuyChargePage({super.key, required this.userName});

  @override
  State<BuyChargePage> createState() => _BuyChargePageState();
}

class _BuyChargePageState extends State<BuyChargePage> {
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();
  String selectedOp = "";
  bool isLoading = false;

  void _pay() async {
    if (phoneCtrl.text.isEmpty || amountCtrl.text.isEmpty || selectedOp.isEmpty) return;
    setState(() => isLoading = true);
    
    final res = await SocketService.sendMessage("BUY_CHARGE,${widget.userName},$selectedOp,${amountCtrl.text},${phoneCtrl.text}");
    
    if (res.startsWith("SUCCESS")) {
      String newBalance = res.split(",")[1];
      Navigator.pop(context, {'newBalance': newBalance});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
    }
    setState(() => isLoading = false);
  }

  Widget _opBtn(String name, bool isDark) {
    bool isSel = selectedOp == name;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedOp = name),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            // رنگ هوشمند دکمه اپراتور
            color: isSel ? Colors.blue[600] : (isDark ? Colors.grey[800] : Colors.white),
            border: Border.all(width: 2, color: isDark ? Colors.blue.withOpacity(0.5) : Colors.black),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Text(
            name, 
            textAlign: TextAlign.center, 
            style: TextStyle(
              color: isSel ? Colors.white : (isDark ? Colors.white : Colors.black), 
              fontWeight: FontWeight.bold
            )
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // استفاده از رنگ پس‌زمینه هوشمند
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('خرید شارژ'),
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: phoneCtrl, 
              textAlign: TextAlign.center, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _dec('شماره تلفن همراه', isDark)
            ),
            const SizedBox(height: 20),
            Row(children: [
              _opBtn("رایتل", isDark), 
              const SizedBox(width: 5), 
              _opBtn("ایرانسل", isDark), 
              const SizedBox(width: 5), 
              _opBtn("همراه اول", isDark)
            ]),
            const SizedBox(height: 20),
            TextField(
              controller: amountCtrl, 
              textAlign: TextAlign.center, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _dec('مبلغ (ریال)', isDark)
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.blue[700] : Colors.white, 
                  foregroundColor: isDark ? Colors.white : Colors.black, 
                  side: BorderSide(width: 2, color: isDark ? Colors.blue : Colors.black), 
                  padding: const EdgeInsets.symmetric(vertical: 20), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50))
                ),
                child: Text(isLoading ? 'در حال پرداخت...' : 'پرداخت', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String h, bool isDark) => InputDecoration(
    hintText: h, 
    hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
    filled: true, 
    fillColor: isDark ? Colors.grey[850] : Colors.white, 
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(50), 
      borderSide: BorderSide(width: 2, color: isDark ? Colors.blue : Colors.black)
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(50), 
      borderSide: BorderSide(width: 2, color: isDark ? Colors.blue.withOpacity(0.5) : Colors.black)
    ),
  );
}