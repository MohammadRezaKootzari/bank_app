import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TransactionHistoryPage extends StatefulWidget {
  final List<Map<String, String>> transactions;
  const TransactionHistoryPage({super.key, required this.transactions});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  String selectedFilter = "همه";

  final List<String> categories = ["همه", "کارت به کارت", "خرید شارژ", "پرداخت قبض", "انتقال پایا", "دنگ"];

  String _getFarsiType(String type) {
    String t = type.toUpperCase();
    if (t.contains("PAYA")) return "انتقال پایا";
    if (t.contains("TRANSFER")) return "کارت به کارت";
    if (t.contains("BUY_CHARGE") || t.contains("BUY CHARGE")) return "خرید شارژ";
    if (t.contains("PAY_BILL") || t.contains("PAY BILL")) return "پرداخت قبض";
    if (t.contains("SETTLE")) return "تسویه بدهی (دنگ)";
    if (t.contains("INCOME")) return "دریافت طلب (دنگ)";
    return type; 
  }

  // --- متد اصلاح شده تولید PDF بدون ارور فونت ---
  Future<void> _generatePdf(List<Map<String, String>> filteredData) async {
    final pdf = pw.Document();
    
    // استفاده از NotoSansArabic که در اکثر نسخه‌ها بدون مشکل کار می‌کند
    final font = await PdfGoogleFonts.notoSansArabicRegular(); 

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text("گزارش تراکنش‌های بانکی", 
            style: pw.TextStyle(font: font, fontSize: 18, color: PdfColors.blue900))
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
            headerStyle: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold),
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            headers: ['ردیف', 'نوع تراکنش', 'مبلغ (ریال)', 'تاریخ', 'مقصد'],
            data: List<List<String>>.generate(
              filteredData.length,
              (index) => [
                (index + 1).toString(),
                _getFarsiType(filteredData[index]['type'] ?? ""),
                filteredData[index]['amount'] ?? "0",
                filteredData[index]['date'] ?? "",
                filteredData[index]['receiver'] ?? "-",
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    List<Map<String, String>> filteredList = widget.transactions.where((t) {
      if (selectedFilter == "همه") return true;
      String type = _getFarsiType(t['type'] ?? "").toLowerCase();
      if (selectedFilter == "دنگ") return type.contains("دنگ");
      return type.contains(selectedFilter.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.blue[100],
      appBar: AppBar(
        title: const Text('سوابق تراکنش‌ها', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.blueGrey[900] : Colors.blue[600],
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: filteredList.isEmpty ? null : () => _generatePdf(filteredList),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                bool isSelected = selectedFilter == categories[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(categories[index]),
                    selected: isSelected,
                    selectedColor: Colors.blue[700],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.blue[900]),
                      fontWeight: FontWeight.bold,
                      fontSize: 12
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedFilter = categories[index];
                      });
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: filteredList.isEmpty
                  ? Center(child: Text('تراکنشی در "$selectedFilter" یافت نشد'))
                  : ListView.builder(
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final t = filteredList[index];
                        String rawType = t['type'] ?? "";
                        String receiver = t['receiver'] ?? "";
                        String desc = t['desc'] ?? "";
                        
                        bool isPaya = rawType.toUpperCase().contains("PAYA");
                        String status = isPaya ? "منتظر تایید" : "موفق";
                        Color statusColor = isPaya ? Colors.orange : Colors.green;
                        bool isIncome = rawType.toUpperCase().contains("INCOME");

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[850] : Colors.white, 
                            border: Border.all(width: 2, color: isDark ? Colors.white10 : Colors.black87), 
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_getFarsiType(rawType), 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.blue[300] : Colors.blue[800])),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1), 
                                      borderRadius: BorderRadius.circular(10)
                                    ),
                                    child: Text(status, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Text(isPaya ? 'شبای مقصد: $receiver' : 'مقصد: $receiver',
                                style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                              if (desc.isNotEmpty && desc != "توضیح ندارد") 
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text('توضیحات: $desc', style: TextStyle(fontSize: 13, color: isDark ? Colors.blueGrey[300] : Colors.blueGrey)),
                                ),
                              const SizedBox(height: 10),
                              Text('مبلغ: ${t['amount']} ریال', 
                                style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 15)),
                              Text('زمان: ${t['date']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    ); 
  }
}