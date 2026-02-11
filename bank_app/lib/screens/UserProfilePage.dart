import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class UserProfilePage extends StatefulWidget {
  final String currentName;
  const UserProfilePage({super.key, required this.currentName});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final TextEditingController newUserController = TextEditingController();
  final TextEditingController currentPassController = TextEditingController();
  final TextEditingController newPassController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;

  @override
  void initState() {
    super.initState();
    newUserController.text = widget.currentName;
  }

  void _updateProfile() async {
    if (newUserController.text.isEmpty || currentPassController.text.isEmpty || newPassController.text.isEmpty) {
      _showSnackBar('لطفاً همه فیلدها را پر کنید', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    // هماهنگ با فرمت سرور: UPDATE_PROFILE,oldName,newName,oldPass,newPass
    final res = await SocketService.sendMessage(
      "UPDATE_PROFILE,${widget.currentName},${newUserController.text},${currentPassController.text},${newPassController.text}"
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res.startsWith("UPDATE_SUCCESS")) {
      String updatedName = res.split(",")[1];
      _showSnackBar('اطلاعات با موفقیت بروزرسانی شد', Colors.green);
      
      // برگشت به هوم با نام جدید
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context, updatedName); 
      });
    } else {
      _showSnackBar('خطا: رمز عبور فعلی اشتباه است یا نام کاربری تکراری است', Colors.red);
    }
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
      backgroundColor: isDark ? Colors.grey[900] : Colors.blue[100],
      appBar: AppBar(
        title: const Text('پروفایل کاربری', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.blueGrey[900] : const Color.fromARGB(255, 18, 159, 235),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.account_circle, 
              size: 100, 
              color: isDark ? Colors.blue[300] : Colors.blue[800]
            ),
            const SizedBox(height: 20),
            
            _buildField(newUserController, "نام کاربری جدید", Icons.person, isDark),
            const SizedBox(height: 15),
            
            _buildPasswordField(
              currentPassController, 
              "رمز عبور فعلی", 
              _obscureCurrent, 
              isDark,
              () => setState(() => _obscureCurrent = !_obscureCurrent)
            ),
            const SizedBox(height: 15),
            
            _buildPasswordField(
              newPassController, 
              "رمز عبور جدید", 
              _obscureNew, 
              isDark,
              () => setState(() => _obscureNew = !_obscureNew)
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                  foregroundColor: isDark ? Colors.white : Colors.black,
                  side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  elevation: 5,
                ),
                child: _isLoading 
                  ? const SizedBox(
                      height: 20, 
                      width: 20, 
                      child: CircularProgressIndicator(color: Colors.blue, strokeWidth: 2)
                    )
                  : const Text('ویرایش و ذخیره اطلاعات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String hint, IconData icon, bool isDark) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: isDark ? Colors.blue[300] : Colors.blue[800]),
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? Colors.grey[850] : Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.white12 : Colors.black)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.blue[400]! : Colors.blue)
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    TextEditingController controller, 
    String hint, 
    bool obscure, 
    bool isDark,
    VoidCallback toggle
  ) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      obscureText: obscure,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.lock, color: isDark ? Colors.blue[300] : Colors.blue[800]),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: isDark ? Colors.white54 : Colors.grey),
          onPressed: toggle,
        ),
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? Colors.grey[850] : Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.white12 : Colors.black)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), 
          borderSide: BorderSide(width: 2, color: isDark ? Colors.blue[400]! : Colors.blue)
        ),
      ),
    );
  }
} 