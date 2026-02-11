import 'dart:io';
import 'dart:async';
import 'dart:convert';

class SocketService 
{
  
  static const String serverIp = '10.130.60.244'; 
  static const int serverPort = 8080;

  static Future<String> sendMessage(String message) async 
  {
    Socket? socket;
    try {
      // اتصال با تایم‌اوت کوتاه برای جلوگیری از فریز شدن UI
      socket = await Socket.connect(
        serverIp,
        serverPort,
        timeout: const Duration(seconds: 4),
      );

      // ارسال پیام با فرمت UTF-8
      socket.write(message + "\n");

      //سوکت به صورت Stream (جریان داده) کار می‌کند، من از یک Completer استفاده کردم تا جریان داده را به یک Future تبدیل کنم. اینطوری بقیه صفحات می‌توانند با await منتظر جواب بمانند.

      final completer = Completer<String>();

      socket.listen(
        (data) 
        {
   
          final response = utf8.decode(data, allowMalformed: true).trim();
          if (!completer.isCompleted) completer.complete(response);
        },
        onError: (e) 
        {
          if (!completer.isCompleted) completer.complete("FAILED:خطا در شبکه");
        },
        onDone: () 
        {
          if (!completer.isCompleted) completer.complete("FAILED:قطع اتصال");
        },
        cancelOnError: true,
      );

      return await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () => "FAILED:زمان پاسخگویی سرور تمام شد",
      );

    } catch (e) {
      return "FAILED:سرور در دسترس نیست";
    } finally {
      socket?.destroy(); 
    }
  }
}