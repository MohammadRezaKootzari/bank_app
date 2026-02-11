package com.bank;

import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class Server 
{
    private static final String FILE_NAME = "users.json";
    private static final String HISTORY_FILE = "history.json";
    private static final String GROUPS_FILE = "groups.json"; 
    private static final String EXPENSES_FILE = "expenses.json"; 
    private static Map<String, UserData> userDatabase = new HashMap<>();

    static class UserData 
    {
        String password; String cardNumber; String sheba; long balance;
        String fullName; String nationalCode; String accountNumber; 

        UserData(String p, String c, String s, long b, String f, String nc, String an) 
        { 
            password = p; cardNumber = c; sheba = s; balance = b; fullName = f;
            nationalCode = nc; accountNumber = an;
        }
    }

    public static void main(String[] args) 
    {
        loadUsersFromFile();// بفهمه قبلا کیا بودن توی فایل

        try (ServerSocket serverSocket = new ServerSocket(8080)) 
        {
            System.out.println("========================================");
            System.out.println("🚀 BANK SERVER ONLINE - PORT 8080");
            System.out.println("========================================");
            while (true) 
            {
                Socket client = serverSocket.accept();

                new Thread(() -> handleClient(client)).start();// چند تا ترید
            }
        } catch (IOException e) { e.printStackTrace(); }
    }




//پیام هایی که از اپ میاد رو بررسی می کنه

    private static void handleClient(Socket socket) 
    {
        try (
            BufferedReader reader = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            PrintWriter writer = new PrintWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), true)
        ) 
        
        {
            String line = reader.readLine();
            if (line == null) 
                return;
            String[] parts = line.split(",");
            String command = parts[0];

            if (command.equals("LOGIN")) 
            {
                loadUsersFromFile();

                UserData d = userDatabase.get(parts[1].trim());

                if (d != null && d.password.equals(parts[2].trim())) 
                {
                    // ارسال اطلاعات کامل: نام، کد ملی، شماره حساب در ایندکس‌های آخر
                    writer.println("SUCCESS," + parts[1] + "," + d.cardNumber + "," + d.balance + "," + d.sheba + "," + d.fullName + "," + d.nationalCode + "," + d.accountNumber);
                } 
                
                else { writer.println("FAILED:نام کاربری یا رمز اشتباه"); }
            } 
            else if (command.equals("REGISTER")) 
            {
                String username = parts[1].trim();
                String password = parts[2].trim();
                String fullName = parts.length > 3 ? parts[3].trim() : "کاربر جدید";

                if (!userDatabase.containsKey(username)) 
                {
                    Random rand = new Random();
                    String card = "6037" + (1000000000L + Math.abs(rand.nextLong() % 9000000000L));
                    StringBuilder sb = new StringBuilder("IR");
                    for (int i = 0; i < 24; i++) sb.append(rand.nextInt(10));
                    String sheba = sb.toString();
                    long randomBalance = (50 + rand.nextInt(451)) * 10000L;
                    
                    // تولید کد ملی ۱۰ رقمی و شماره حساب ۶ رقمی تصادفی
                    String nationalCode = String.format("%010d", Math.abs(rand.nextLong() % 10000000000L));
                    String accountNumber = String.format("%06d", rand.nextInt(900000) + 100000);

                    userDatabase.put(username, new UserData(password, card, sheba, randomBalance, fullName, nationalCode, accountNumber));
                    saveUserToJsonFile();
                    writer.println("SUCCESS," + username + "," + card + "," + randomBalance + "," + sheba + "," + fullName + "," + nationalCode + "," + accountNumber);
                } 
                
                else { writer.println("FAILED:این نام کاربری قبلاً ثبت شده"); }
            }



            
            else if (command.equals("GET_BILL_INFO")) 
            {
                String billId = parts[1].trim();
                long mockAmount = (Math.abs(billId.hashCode() % 49) + 1) * 10000L;// مبلغ تصادفی برای پرداخت قبض
                writer.println("BILL_INFO," + mockAmount);
            }
            else if (command.equals("TRANSFER") || command.equals("PAY_BILL") || command.equals("BUY_CHARGE")) {
                processPayment(parts[1].trim(), parts[2].trim(), Long.parseLong(parts[3].trim()), command, writer);
            }



            else if (command.equals("PAYA_TRANSFER")) 
            {
                String user = parts[1].trim();
                String destSheba = parts[2].trim();// شبای مقصد
                long amount = Long.parseLong(parts[3].trim());
                String desc = parts.length > 4 ? parts[4].trim() : "انتقال پایا";
                UserData u = userDatabase.get(user);

                // چک کردن موجودی قبل از انتقال پایا
                if (u != null && u.balance >= amount) 
                {
                    u.balance -= amount;
                    saveUserToJsonFile();
                    saveHistory(user, u.sheba, destSheba, amount, "PAYA", desc);//ذخیره توی تاریخچه
                    writer.println("SUCCESS," + u.balance);
                } 
                
                else { writer.println("FAILED:موجودی کافی نیست"); }
            }

            else if (command.equals("GET_HISTORY"))
            {
                writer.println(loadHistoryForUser(parts[1].trim()));
            }

            else if (command.equals("CREATE_GROUP")) 
            {
                saveGroupToFile(parts[2].trim(), parts[1].trim());
                writer.println("SUCCESS:GROUP_CREATED");
            }

            else if (command.equals("ADD_MEMBER")) 
            {
                updateGroupMembers(parts[1].trim(), parts[2].trim());
                writer.println("SUCCESS:MEMBER_ADDED");
            }

            else if (command.equals("ADD_EXPENSE")) 
            {
                saveExpenseToFile(parts[1].trim(), parts[2].trim(), parts[3].trim(), parts[4].trim());
                writer.println("SUCCESS:EXPENSE_ADDED");
            }

            else if (command.equals("GET_EXPENSES")) 
            {
                writer.println(loadExpensesForGroup(parts[1].trim()));
            }
            else if (command.equals("GET_GROUPS")) 
            {
                writer.println(loadGroupsForUser(parts[1].trim()));
            }

            else if (command.equals("SETTLE_GROUP")) 
            {
                handleSettlement(parts[1].trim(), Long.parseLong(parts[2].trim()), parts[3].trim(), parts[4].trim(), writer);
            }

            else if (command.equals("UPDATE_PROFILE")) 
            {
                handleProfileUpdate(parts[1], parts[2], parts[3], parts[4], writer);
            }
        } catch (Exception e) { e.printStackTrace(); }
    }

    private static void saveUserToJsonFile() // ذخیره jason
    {
        //این متد "Serialization" دستی است؛ یعنی تبدیل اشیاء حافظه به متن قابل ذخیره.


        try (PrintWriter out = new PrintWriter(new OutputStreamWriter(new FileOutputStream(FILE_NAME), StandardCharsets.UTF_8), true)) {
            out.println("[");
            int count = 0;
            for (var entry : userDatabase.entrySet()) {
                out.print("{\"username\":\"" + entry.getKey() + 
                          "\",\"password\":\"" + entry.getValue().password + 
                          "\",\"cardNumber\":\"" + entry.getValue().cardNumber + 
                          "\",\"sheba\":\"" + entry.getValue().sheba + 
                          "\",\"fullName\":\"" + entry.getValue().fullName + 
                          "\",\"nationalCode\":\"" + entry.getValue().nationalCode + 
                          "\",\"accountNumber\":\"" + entry.getValue().accountNumber + 
                          "\",\"balance\":" + entry.getValue().balance + "}");
                if (++count < userDatabase.size()) out.println(",");
            }
            out.println("\n]");
        } catch (Exception e) { e.printStackTrace(); }
    }




    private static void loadUsersFromFile() {
        File file = new File(FILE_NAME);
        if (!file.exists()) return;
        try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(file), StandardCharsets.UTF_8))) {
            StringBuilder content = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) content.append(line);
            String json = content.toString();
            userDatabase.clear();
            String[] entries = json.split("\\{");
            for (String entry : entries) {
                if (entry.contains("\"username\":")) {
                    String u = entry.split("\"username\":\"")[1].split("\"")[0];
                    String p = entry.split("\"password\":\"")[1].split("\"")[0];
                    String c = entry.split("\"cardNumber\":\"")[1].split("\"")[0];
                    String s = entry.split("\"sheba\":\"")[1].split("\"")[0];
                    String f = entry.contains("\"fullName\":\"") ? entry.split("\"fullName\":\"")[1].split("\"")[0] : "کاربر";
                    String nc = entry.contains("\"nationalCode\":\"") ? entry.split("\"nationalCode\":\"")[1].split("\"")[0] : "0000000000";
                    String an = entry.contains("\"accountNumber\":\"") ? entry.split("\"accountNumber\":\"")[1].split("\"")[0] : "000000";
                    String bStr = entry.split("\"balance\":")[1].split("}")[0].replaceAll("[^0-9]", "").trim();
                    userDatabase.put(u, new UserData(p, c, s, Long.parseLong(bStr), f, nc, an));
                }
            }
        } catch (Exception e) { }
    }
   
    


    // منطق پرداخت و همزمانی
    private static synchronized void processPayment(String sender, String receiver, long amount, String type, PrintWriter writer) {
        UserData u = userDatabase.get(sender);
        if (u != null && u.balance >= amount) {
            u.balance -= amount;
            saveUserToJsonFile();
            String farsiType = type;
            if (type.equals("PAY_BILL")) farsiType = "پرداخت قبض";
            if (type.equals("BUY_CHARGE")) farsiType = "خرید شارژ";
            if (type.equals("TRANSFER")) farsiType = "کارت به کارت";
            saveHistory(sender, u.cardNumber, receiver, amount, type, "تراکنش " + farsiType);
            writer.println("SUCCESS," + u.balance);// کلاینت
        } else { writer.println("FAILED:موجودی کافی نیست"); }
    }


    // سیستم دنگ  و تسویه
    private static synchronized void handleSettlement(String debtor, long amt, String creditor, String groupName, PrintWriter writer) {
        UserData dData = userDatabase.get(debtor);// بدهکار
        UserData cData = userDatabase.get(creditor);// طلب کار
        if (dData != null && cData != null && dData.balance >= amt) {
            dData.balance -= amt;// کسر از بدهکار
            cData.balance += amt;// اضافه به طلبکار
            saveUserToJsonFile();
            saveHistory(debtor, dData.cardNumber, cData.cardNumber, amt, "SETTLE", "تسویه دنگ در گروه " + groupName);
            saveHistory(creditor, dData.cardNumber, cData.cardNumber, amt, "INCOME", "دریافت دنگ از " + debtor);
            saveExpenseToFile(groupName, debtor, String.valueOf(amt), "SETTLEMENT_PAYMENT");
            writer.println("SUCCESS," + dData.balance);
        } else { writer.println("FAILED:موجودی کافی نیست یا خطای دیتابیس"); }
    }



    private static void saveHistory(String user, String from, String to, long amt, String type, String desc) { try (BufferedWriter bw = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(HISTORY_FILE, true), StandardCharsets.UTF_8))) { String record = user + "," + from + "," + to + "," + amt + "," + new Date().toString() + "," + type + "," + desc; bw.write(record); bw.newLine(); bw.flush(); } catch (Exception e) {} }

    private static String loadHistoryForUser(String user) { StringBuilder sb = new StringBuilder("HISTORY_DATA"); File file = new File(HISTORY_FILE); if (!file.exists()) return sb.toString(); try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(file), StandardCharsets.UTF_8))) { String line; while ((line = br.readLine()) != null) { if (line.startsWith(user + ",")) sb.append("|").append(line); } } catch (Exception e) {} return sb.toString(); }
    
    private static void saveExpenseToFile(String gName, String user, String amount, String title) { try (BufferedWriter bw = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(EXPENSES_FILE, true), StandardCharsets.UTF_8))) { bw.write(gName + "," + user + "," + amount + "," + title); bw.newLine(); bw.flush(); } catch (Exception e) {} }
    
    private static String loadExpensesForGroup(String gName) { StringBuilder sb = new StringBuilder("EXPENSES_DATA"); File f = new File(EXPENSES_FILE); if (!f.exists()) return sb.toString(); try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), StandardCharsets.UTF_8))) { String line; while ((line = br.readLine()) != null) { if (line.startsWith(gName + ",")) sb.append("|").append(line.substring(gName.length() + 1)); } } catch (Exception e) {} return sb.toString(); }
    
    private static void saveGroupToFile(String name, String admin) { try (PrintWriter out = new PrintWriter(new OutputStreamWriter(new FileOutputStream(GROUPS_FILE, true), StandardCharsets.UTF_8), true)) { out.println(name + ":" + admin); } catch (Exception e) {} }
    
    private static void updateGroupMembers(String gName, String newUser) { try { File f = new File(GROUPS_FILE); if (!f.exists()) return; List<String> lines = new ArrayList<>(); try (BufferedReader br = new BufferedReader(new FileReader(f))) { String line; while ((line = br.readLine()) != null) { if (line.startsWith(gName + ":")) line += "," + newUser; lines.add(line); } } try (PrintWriter pw = new PrintWriter(new FileWriter(f))) { for (String l : lines) pw.println(l); } } catch (Exception e) {} }
    
    private static String loadGroupsForUser(String user) { StringBuilder sb = new StringBuilder("GROUPS_DATA"); File f = new File(GROUPS_FILE); if (!f.exists()) return sb.toString(); try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), StandardCharsets.UTF_8))) { String line; while ((line = br.readLine()) != null) { if (line.contains(user)) sb.append("|").append(line); } } catch (Exception e) {} return sb.toString(); }
    
    private static synchronized void handleProfileUpdate(String oldN, String newN, String oldP, String newP, PrintWriter writer) { UserData d = userDatabase.get(oldN); if(d != null && d.password.equals(oldP)) { d.password = newP; if(!oldN.equals(newN)) { userDatabase.remove(oldN); userDatabase.put(newN, d); } saveUserToJsonFile(); writer.println("UPDATE_SUCCESS," + newN); } else { writer.println("FAILED:رمز نادرست"); } }
}