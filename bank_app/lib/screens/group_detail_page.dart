import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class GroupDetailPage extends StatefulWidget {
  final String groupName;
  final String userName;
  final List<String> members;

  const GroupDetailPage({
    super.key, 
    required this.groupName, 
    required this.userName, 
    required this.members
  });

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  late List<String> currentMembers;
  List<Map<String, dynamic>> expenses = [];
  bool isLoading = false;
  String? newBalance; // ذخیره موجودی جدید دریافتی از سرور

  @override
  void initState() {
    super.initState();
    currentMembers = List.from(widget.members);
    _loadExpensesFromServer();
  }

  String formatPrice(double amount) {
    return amount.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }

  void _loadExpensesFromServer() async {
    setState(() => isLoading = true);
    final res = await SocketService.sendMessage("GET_EXPENSES,${widget.groupName}");
    
    if (res.startsWith("EXPENSES_DATA") && res.contains("|")) {
      List<String> records = res.split("|").skip(1).toList();
      setState(() {
        expenses = records.map((r) {
          List<String> p = r.split(",");
          return {
            "by": p[0], 
            "amount": double.tryParse(p[1]) ?? 0.0, 
            "title": p[2]
          };
        }).toList();
      });
    } else {
      setState(() => expenses = []);
    }
    setState(() => isLoading = false);
  }

  double get totalExpense => expenses
      .where((e) => e['title'] != "SETTLEMENT_PAYMENT")
      .fold(0.0, (sum, item) => sum + (item['amount'] as double));

  double get sharePerPerson => currentMembers.isEmpty ? 0 : totalExpense / currentMembers.length;

  double get userPaidReal => expenses
      .where((e) => e['by'] == widget.userName && e['title'] != "SETTLEMENT_PAYMENT")
      .fold(0.0, (sum, item) => sum + (item['amount'] as double));

  double get userSettledAmount => expenses
      .where((e) => e['by'] == widget.userName && e['title'] == "SETTLEMENT_PAYMENT")
      .fold(0.0, (sum, item) => sum + (item['amount'] as double));

  double get userStatus {
    double debt = sharePerPerson - userPaidReal;
    return userSettledAmount - debt; 
  }

  void _handleSettlement() async {
    String targetUser = currentMembers.firstWhere((m) => m != widget.userName, orElse: () => "");
    
    if (targetUser.isEmpty) {
      _showSnackBar("عضو دیگری در گروه برای تسویه وجود ندارد", Colors.orange);
      return;
    }

    if (userStatus >= -1 && userStatus <= 1) { 
      _showSnackBar("بدهی شما قبلاً تسویه شده است", Colors.blue);
      return;
    }

    if (userStatus > 1) {
      _showSnackBar("شما طلبکار هستید", Colors.green);
      return;
    }

    int amountToPay = userStatus.abs().toInt();
    _showSnackBar("در حال پردازش تسویه...", Colors.grey);

    final res = await SocketService.sendMessage(
      "SETTLE_GROUP,${widget.userName},$amountToPay,$targetUser,${widget.groupName}"
    );
    
    if (res.startsWith("SUCCESS")) {
      // استخراج موجودی جدید از پاسخ سرور (SUCCESS,Balance)
      List<String> parts = res.split(",");
      if(parts.length > 1) {
        newBalance = parts[1];
      }

      _showSnackBar("تسویه مبلغ ${formatPrice(amountToPay.toDouble())} ریال انجام شد", Colors.green);
      _loadExpensesFromServer();
    } else {
      String error = res.contains(":") ? res.split(":")[1] : res;
      _showSnackBar("خطا: $error", Colors.red);
    }
  }

  void _addExpense() {
    TextEditingController titleCtrl = TextEditingController();
    TextEditingController amountCtrl = TextEditingController();
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("ثبت هزینه جدید", textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white : Colors.black)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl, 
              textAlign: TextAlign.right, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(hintText: "بابت چی؟", hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54))
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl, 
              textAlign: TextAlign.right, 
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              keyboardType: TextInputType.number, 
              decoration: InputDecoration(hintText: "مبلغ (ریال)", hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54))
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لغو")),
          ElevatedButton(
            onPressed: () async {
              if (amountCtrl.text.isNotEmpty && titleCtrl.text.isNotEmpty) {
                final res = await SocketService.sendMessage("ADD_EXPENSE,${widget.groupName},${widget.userName},${amountCtrl.text},${titleCtrl.text}");
                if (res.contains("SUCCESS")) {
                  _loadExpensesFromServer();
                  Navigator.pop(context);
                }
              }
            },
            child: const Text("ثبت هزینه"),
          )
        ],
      ),
    );
  }

  void _addMember() {
    TextEditingController userCtrl = TextEditingController();
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        title: Text("افزودن عضو جدید", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
        content: TextField(
          controller: userCtrl, 
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(hintText: "نام کاربری", hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54))
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لغو")),
          ElevatedButton(onPressed: () async {
            if (userCtrl.text.isNotEmpty) {
              await SocketService.sendMessage("ADD_MEMBER,${widget.groupName},${userCtrl.text}");
              setState(() => currentMembers.add(userCtrl.text));
              Navigator.pop(context);
              _loadExpensesFromServer();
            }
          }, child: const Text("افزودن"))
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: color, content: Text(message, textAlign: TextAlign.right)));
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.groupName), 
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, newBalance), // بازگشت موجودی جدید
        ),
        actions: [IconButton(onPressed: _addMember, icon: const Icon(Icons.person_add_alt_1))]
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          Navigator.pop(context, newBalance); // هندل کردن دکمه بک گوشی
        },
        child: Column(
          children: [
            // بخش جدید: نمایش اعضای گروه
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                reverse: true, // برای نمایش راست به چپ اسامی
                itemCount: currentMembers.length,
                itemBuilder: (context, index) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.blue.withOpacity(0.1) : Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue.withOpacity(0.3))
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(currentMembers[index], style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.blue[800])),
                        const SizedBox(width: 5),
                        Icon(Icons.person, size: 14, color: Colors.blue[400]),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            Container(
              margin: const EdgeInsets.all(15), 
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white, 
                borderRadius: BorderRadius.circular(25), 
                boxShadow: [if(!isDark) const BoxShadow(color: Colors.black12, blurRadius: 10)],
                border: isDark ? Border.all(color: Colors.blue.withOpacity(0.3)) : null,
              ),
              child: Column(
                children: [
                  _statusRow("کل مخارج گروه:", "${formatPrice(totalExpense)} ریال", isDark ? Colors.white : Colors.black),
                  _statusRow("سهم هر نفر:", "${formatPrice(sharePerPerson)} ریال", Colors.blueGrey),
                  Divider(height: 25, color: isDark ? Colors.white24 : Colors.black12),
                  _statusRow(userStatus < 0 ? "بدهی شما:" : "طلب شما:", "${formatPrice(userStatus.abs())} ریال", userStatus < 0 ? Colors.red : Colors.green),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0), 
              child: Text("--- لیست تراکنش‌های گروه ---", 
                style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.blue[200] : Colors.blueGrey))
            ),
            
            Expanded(
              child: isLoading 
                ? const Center(child: CircularProgressIndicator()) 
                : expenses.isEmpty 
                  ? Center(child: Text("هنوز هزینه‌ای ثبت نشده است", style: TextStyle(color: isDark ? Colors.white54 : Colors.black54))) 
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        bool isSettlement = expenses[index]['title'] == "SETTLEMENT_PAYMENT";
                        return Card(
                          elevation: 2,
                          color: isSettlement 
                            ? (isDark ? Colors.green.withOpacity(0.1) : Colors.green[50]) 
                            : (isDark ? Colors.grey[800] : Colors.white),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isSettlement ? Colors.green[100] : Colors.blue[100], 
                              child: Icon(isSettlement ? Icons.handshake : Icons.shopping_cart_outlined, size: 20, color: isSettlement ? Colors.green : Colors.blue)
                            ),
                            title: Text(isSettlement ? "تسویه حساب" : expenses[index]['title'], 
                              textAlign: TextAlign.right, 
                              style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                            subtitle: Text("توسط: ${expenses[index]['by']}", 
                              textAlign: TextAlign.right, 
                              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                            trailing: Text("${formatPrice(expenses[index]['amount'])} ریال", 
                              style: TextStyle(color: isSettlement ? Colors.green : Colors.blue[700], fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600], 
                        foregroundColor: Colors.white, 
                        padding: const EdgeInsets.symmetric(vertical: 15), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                      ), 
                      onPressed: _handleSettlement, 
                      icon: const Icon(Icons.check_circle_outline), 
                      label: const Text("تسویه بدهی", style: TextStyle(fontWeight: FontWeight.bold))
                    )
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600], 
                        foregroundColor: Colors.white, 
                        padding: const EdgeInsets.symmetric(vertical: 15), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                      ), 
                      onPressed: _addExpense, 
                      icon: const Icon(Icons.add_shopping_cart), 
                      label: const Text("ثبت هزینه", style: TextStyle(fontWeight: FontWeight.bold))
                    )
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _statusRow(String title, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}