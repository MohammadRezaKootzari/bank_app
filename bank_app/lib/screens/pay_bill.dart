import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class PayBillPage extends StatefulWidget {
  final String userName;
  const PayBillPage({super.key, required this.userName});

  @override
  State<PayBillPage> createState() => _PayBillPageState();
}

class _PayBillPageState extends State<PayBillPage> {
  final TextEditingController billIdCtrl = TextEditingController();
  final TextEditingController paymentIdCtrl = TextEditingController();
  String selectedType = "";
  String amount = "";
  bool isInquired = false;
  bool isLoading = false;

  void _handleInquiry() async {
    if (billIdCtrl.text.isEmpty || paymentIdCtrl.text.isEmpty || selectedType.isEmpty) {
      _showSnackBar("لطفاً تمامی فیلدها و نوع قبض را انتخاب کنید", Colors.orange);
      return;
    }

    setState(() => isLoading = true);
    
    try {
      final res = await SocketService.sendMessage("GET_BILL_INFO,${billIdCtrl.text}");
      
      if (res.startsWith("BILL_INFO")) {
        setState(() {
          amount = res.split(",")[1];
          isInquired = true;
        });
        _showSnackBar("استعلام با موفقیت انجام شد", Colors.blue);
      } else {
        _showSnackBar("خطا در استعلام؛ قبض یافت نشد", Colors.red);
      }
    } catch (e) {
      _showSnackBar("خطا در برقراری ارتباط با سرور", Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _handlePayment() async {
    setState(() => isLoading = true);
    
    try {
      final res = await SocketService.sendMessage(
        "PAY_BILL,${widget.userName},$selectedType,$amount,${billIdCtrl.text}"
      );

      if (res.startsWith("SUCCESS")) {
        _showSnackBar("پرداخت با موفقیت انجام شد", Colors.green);
        Navigator.pop(context, {'newBalance': res.split(",")[1]});
      } else {
        String errorMsg = res.contains("FAILED") ? res.split(":")[1] : "خطا در پرداخت";
        _showSnackBar(errorMsg, Colors.red);
      }
    } catch (e) {
      _showSnackBar("خطای شبکه در هنگام پرداخت", Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: color, content: Text(message, textAlign: TextAlign.right))
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('پرداخت قبض', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [if(!isDark) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                border: isDark ? Border.all(color: Colors.blue.withOpacity(0.3)) : null,
              ),
              child: Column(
                children: [
                  TextField(
                    controller: billIdCtrl, 
                    textAlign: TextAlign.center, 
                    keyboardType: TextInputType.number, 
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: _inputDecoration("شناسه قبض", Icons.numbers, isDark)
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: paymentIdCtrl, 
                    textAlign: TextAlign.center, 
                    keyboardType: TextInputType.number, 
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: _inputDecoration("شناسه پرداخت", Icons.payment, isDark)
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "نوع قبض را انتخاب کنید:", 
                    style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: ["آب", "برق", "گاز"].map((t) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          label: Center(
                            child: Text(t, style: TextStyle(
                              color: selectedType == t ? Colors.white : (isDark ? Colors.white70 : Colors.black), 
                              fontWeight: FontWeight.bold
                            ))
                          ),
                          backgroundColor: selectedType == t 
                              ? Colors.blue[600] 
                              : (isDark ? Colors.grey[800] : Colors.grey[200]),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onPressed: () => setState(() => selectedType = t),
                        ),
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            if (isInquired) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? Colors.green.withOpacity(0.1) : Colors.green[50], 
                  borderRadius: BorderRadius.circular(20), 
                  border: Border.all(color: Colors.green, width: 2)
                ),
                child: Column(
                  children: [
                    Text("مبلغ قابل پرداخت:", style: TextStyle(color: isDark ? Colors.green[300] : Colors.green)),
                    Text("$amount ریال", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.green[300] : Colors.green)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            SValueButton(
              onPressed: isLoading ? null : (isInquired ? _handlePayment : _handleInquiry),
              text: isLoading ? "در حال پردازش..." : (isInquired ? "تایید و پرداخت نهایی" : "استعلام مبلغ قبض"),
              color: isInquired ? Colors.green : (isDark ? Colors.blue[700]! : Colors.blue[600]!),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, bool isDark) {
    return InputDecoration(
      hintText: hint, 
      hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
      prefixIcon: Icon(icon, color: Colors.blue),
      filled: true, 
      fillColor: isDark ? Colors.grey[900] : Colors.blue[50]?.withOpacity(0.3),
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15), 
        borderSide: BorderSide(color: isDark ? Colors.blue.withOpacity(0.3) : Colors.blueGrey, width: 1)
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15), 
        borderSide: const BorderSide(color: Colors.blue, width: 2)
      ),
    );
  }
}

class SValueButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final Color color;
  const SValueButton({super.key, this.onPressed, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color, 
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5,
        ),
        child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }
}