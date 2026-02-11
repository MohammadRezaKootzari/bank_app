import 'package:flutter/material.dart';
import 'group_details.dart';

class GroupsPage extends StatelessWidget 
{
  GroupsPage({super.key});

  final List<String> groups = ["تولد", "سفر"];

  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: const Text('گروه‌های مشترک',style: TextStyle(fontWeight: FontWeight.bold,),),
        backgroundColor: const Color.fromARGB(255, 18, 159, 235),
      ),


      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(

          // باکس ها 
          children: [
            for (var group in groups)
              Container(
                margin: const EdgeInsets.only(bottom: 15),//فاصله تا پایین
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(width: 2),
                  borderRadius: BorderRadius.circular(50),
                ),

                child: ListTile(
                  title: Center(
                    child: Text(
                      group,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GroupDetailsPage(groupName: group),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 20),

            SizedBox( // // دکمه 
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'ایجاد گروه جدید',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


