import 'package:flutter/material.dart';

class GroupDetailsPage extends StatelessWidget {
  final String groupName;
  GroupDetailsPage({super.key, required this.groupName});

  final List<Map<String, String>> members = 
  [
    {"name": "reza", "paid": "500000"},
    {"name": "armin", "paid": "300000"},
  ];

  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: Text('جزئیات گروه: $groupName',style: TextStyle(fontWeight: FontWeight.bold,),),
        backgroundColor: const Color.fromARGB(255, 18, 159, 235),
      ),


      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var member in members)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black, width: 2),
                  borderRadius: BorderRadius.circular(50),
                ),

                
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      '${member["name"]} - پرداخت: ${member["paid"]} ریال',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            SizedBox(
              
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'افزودن هزینه جدید',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontWeight: FontWeight.bold,
                  ), 
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

