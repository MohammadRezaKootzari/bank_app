import 'package:flutter/material.dart';
import 'group_detail_page.dart';
import '../services/socket_service.dart';

class GroupListPage extends StatefulWidget {
  final String userName;
  const GroupListPage({super.key, required this.userName});

  @override
  State<GroupListPage> createState() => _GroupListPageState();
}

class _GroupListPageState extends State<GroupListPage> {
  List<Map<String, dynamic>> groups = [];
  bool isLoading = true;
  String? updatedBalance; // برای نگه داشتن آخرین موجودی

  @override
  void initState() {
    super.initState();
    _loadGroupsFromServer();
  }

  void _loadGroupsFromServer() async {
    setState(() => isLoading = true);
    final res = await SocketService.sendMessage("GET_GROUPS,${widget.userName}");
    
    if (res.startsWith("GROUPS_DATA") && res.contains("|")) {
      List<String> records = res.split("|").skip(1).toList();
      setState(() {
        groups = records.map((r) {
          List<String> mainParts = r.split(":");
          String groupName = mainParts[0];
          List<String> membersList = mainParts[1].split(",");
          return {
            "name": groupName,
            "members": membersList,
          };
        }).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        groups = [];
        isLoading = false;
      });
    }
  }

  void _showCreateGroupDialog() {
    TextEditingController nameCtrl = TextEditingController();
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("ایجاد گروه جدید", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
        content: TextField(
          controller: nameCtrl,
          textAlign: TextAlign.center,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(hintText: "نام گروه", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لغو", style: TextStyle(color: Colors.red))),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty) {
                final res = await SocketService.sendMessage("CREATE_GROUP,${widget.userName},${nameCtrl.text}");
                if (res.contains("SUCCESS")) {
                  _loadGroupsFromServer();
                  Navigator.pop(context);
                }
              }
            },
            child: const Text("تایید"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('مدیریت گروه‌ها', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, updatedBalance), // بازگرداندن موجودی به هوم
        ),
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          Navigator.pop(context, updatedBalance);
        },
        child: isLoading 
            ? const Center(child: CircularProgressIndicator())
            : groups.isEmpty
                ? Center(child: Text("هنوز گروهی ندارید", style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isDark ? Colors.grey[850] : Colors.white,
                            side: BorderSide(width: 2, color: isDark ? Colors.blue.withOpacity(0.5) : Colors.black),
                            padding: const EdgeInsets.all(20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          onPressed: () async {
                            final result = await Navigator.push(context, MaterialPageRoute(
                              builder: (_) => GroupDetailPage(
                                groupName: groups[index]['name'],
                                userName: widget.userName,
                                members: List<String>.from(groups[index]['members']),
                              )
                            ));
                            
                            // اگر موجودی جدید از صفحه جزئیات آمد، ذخیره کن
                            if(result != null && result is String) {
                              updatedBalance = result;
                            }
                            _loadGroupsFromServer();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(Icons.arrow_back_ios, color: isDark ? Colors.white70 : Colors.black, size: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(groups[index]['name'], style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text("${groups[index]['members'].length} عضو", style: TextStyle(color: isDark ? Colors.blue[200] : Colors.blueGrey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? Colors.blue[700] : Colors.blue,
        child: const Icon(Icons.group_add, color: Colors.white),
        onPressed: _showCreateGroupDialog,
      ),
    );
  }
}