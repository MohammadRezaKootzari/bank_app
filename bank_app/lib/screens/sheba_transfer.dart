import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class ShebaTransferPage extends StatefulWidget {
  final String senderSheba;
  final String userName;

  const ShebaTransferPage({super.key, required this.senderSheba, required this.userName});

  @override
  State<ShebaTransferPage> createState() => _ShebaTransferPageState();
}

class _ShebaTransferPageState extends State<ShebaTransferPage> {
  final TextEditingController destShebaCtrl = TextEditingController(text: "IR");
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();
  bool isLoading = false;

  void _handleTransfer() async {
    String sheba = destShebaCtrl.text.trim().toUpperCase();
    if (!sheba.startsWith("IR") || sheba.length < 26) {
      _showSnackBar("شماره شبا باید با IR شروع شده و ۲۴ رقم بعد از آن داشته باشد", Colors.orange);
      return;
    }

    if (amountCtrl.text.isEmpty) {
      _showSnackBar("لطفاً مبلغ را وارد کنید", Colors.orange);
      return;
    }

    setState(() => isLoading = true);

    String cleanAmount = amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    String desc = descriptionCtrl.text.isEmpty ? "انتقال پایا" : descriptionCtrl.text;

    final res = await SocketService.sendMessage(
      "PAYA_TRANSFER,${widget.userName},$sheba,$cleanAmount,$desc"
    );

    if (res.startsWith("SUCCESS")) {
      _showSnackBar("درخواست پایا با موفقیت ثبت شد", Colors.green);
      String newBalance = res.split(",").length > 1 ? res.split(",")[1] : "";
      
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context, {'newBalance': newBalance});
      });
    } else {
      String errorMsg = res.contains("FAILED:") ? res.split(":")[1] : "خطا در برقراری ارتباط با بانک";
      _showSnackBar(errorMsg, Colors.red);
    }

    if (mounted) setState(() => isLoading = false);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(message, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Vazir')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('انتقال وجه پایا (شبا)', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSourceCard(isDark),
            const SizedBox(height: 25),
            
            _buildInputField(
              controller: destShebaCtrl,
              label: "شماره شبای مقصد",
              hint: "IR000000000000000000000000",
              icon: Icons.account_balance_wallet_outlined,
              type: TextInputType.text,
              isDark: isDark,
            ),
            const SizedBox(height: 15),
            
            _buildInputField(
              controller: amountCtrl,
              label: "مبلغ (ریال)",
              hint: "مثلاً 500,000",
              icon: Icons.monetization_on_outlined,
              type: TextInputType.number,
              isDark: isDark,
            ),
            const SizedBox(height: 15),
            
            _buildInputField(
              controller: descriptionCtrl,
              label: "توضیحات (اختیاری)",
              hint: "بابت...",
              icon: Icons.description_outlined,
              type: TextInputType.text,
              maxLines: 2,
              isDark: isDark,
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleTransfer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.blue[700] : Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                child: isLoading 
                  ? const SizedBox(
                      height: 20, 
                      width: 20, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    )
                  : const Text("تایید و ثبت درخواست پایا", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
            ? [Colors.blueGrey.shade800, Colors.blueGrey.shade900] 
            : [Colors.blue.shade700, Colors.blue.shade900]
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            // استفاده از کد هگز مستقیم برای رفع خطای black24 و opacity
            color: isDark 
                ? const Color(0x3D000000) 
                : Colors.blue.withAlpha(77), 
            blurRadius: 10, 
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("حساب مبدا", style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            widget.senderSheba,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.bottomRight,
            child: Text("بانک مرکزی سیستم", style: TextStyle(color: Colors.white54, fontSize: 11, fontStyle: FontStyle.italic)),
          )
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required TextInputType type,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        ),
        TextField(
          controller: controller,
          keyboardType: type,
          maxLines: maxLines,
          textAlign: TextAlign.left,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: isDark ? Colors.blue[300] : Colors.blue[800]),
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: isDark ? Colors.grey[850] : Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.blue.shade100, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: isDark ? Colors.blue[400]! : Colors.blue.shade700, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}