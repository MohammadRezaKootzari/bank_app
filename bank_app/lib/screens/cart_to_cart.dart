import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class CardToCardPage extends StatefulWidget {
  final String senderCard;
  final String userName;

  const CardToCardPage({super.key, required this.senderCard, required this.userName});

  @override
  State<CardToCardPage> createState() => _CardToCardPageState();
}

class _CardToCardPageState extends State<CardToCardPage> {
  final TextEditingController destinationCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController cvv2Ctrl = TextEditingController();
  final TextEditingController monthCtrl = TextEditingController();
  final TextEditingController yearCtrl = TextEditingController();
  final TextEditingController dynamicPassCtrl = TextEditingController();
  
  bool isLoading = false;

  Future<void> _handleTransfer() async {
    if (destinationCtrl.text.isEmpty || amountCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("لطفاً شماره کارت مقصد و مبلغ را وارد کنید"))
      );
      return;
    }

    setState(() => isLoading = true);
    
    try {
      final res = await SocketService.sendMessage(
        "TRANSFER,${widget.userName},${destinationCtrl.text},${amountCtrl.text},کارت به کارت"
      );

      if (res.startsWith("SUCCESS")) {
        String newBalance = res.split(",")[1];
        if (!mounted) return;

        Map<String, String> transactionData = {
          'type': 'کارت به کارت',
          'sender': widget.senderCard,
          'receiver': destinationCtrl.text,
          'amount': amountCtrl.text,
          'status': 'موفق',
          'newBalance': newBalance,
          'date': 'الان' 
        };

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تراکنش با موفقیت انجام شد"))
        );
        
        Navigator.pop(context, transactionData);

      } else {
        String errorMsg = res.replaceFirst("FAILED:", "");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg == "User Not Found" ? "خطا: حساب کاربری یافت نشد" : errorMsg))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("خطا در برقراری ارتباط با سرور"))
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('کارت به کارت', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              readOnly: true, 
              controller: TextEditingController(text: widget.senderCard), 
              textAlign: TextAlign.center, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('شماره کارت مبدا', isDark)
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: destinationCtrl, 
              textAlign: TextAlign.center, 
              keyboardType: TextInputType.number, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('شماره کارت مقصد', isDark)
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: amountCtrl, 
              textAlign: TextAlign.center, 
              keyboardType: TextInputType.number, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('مبلغ (ریال)', isDark)
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(child: TextField(controller: cvv2Ctrl, textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white : Colors.black), keyboardType: TextInputType.number, decoration: _inputDecoration('CVV2', isDark))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: yearCtrl, textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white : Colors.black), keyboardType: TextInputType.number, decoration: _inputDecoration('سال', isDark))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: monthCtrl, textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white : Colors.black), keyboardType: TextInputType.number, decoration: _inputDecoration('ماه', isDark))),
              ],
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: dynamicPassCtrl,
              textAlign: TextAlign.center, 
              keyboardType: TextInputType.number,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: _inputDecoration('رمز پویا', isDark)
            ),
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleTransfer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.blue[700] : Colors.white,
                  foregroundColor: isDark ? Colors.white : Colors.black,
                  side: BorderSide(width: 2, color: isDark ? Colors.blue : Colors.black),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  elevation: 5,
                ),
                child: Text(
                  isLoading ? 'در حال پردازش...' : 'پرداخت', 
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, bool isDark) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontWeight: FontWeight.bold),
      filled: true,
      fillColor: isDark ? Colors.grey[850] : Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50), 
        borderSide: BorderSide(width: 2, color: isDark ? Colors.blue.withOpacity(0.5) : Colors.black)
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50), 
        borderSide: BorderSide(width: 2, color: Colors.blue)
      ),
    );
  }
}