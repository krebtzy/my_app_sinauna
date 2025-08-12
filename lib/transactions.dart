import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';
import 'globals.dart';
import 'orders.dart';
import 'app_drawer.dart'; 
import 'constants.dart';
import 'widget/modals.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'print/print_transaction.dart'; 
import 'package:intl/intl.dart';

import 'package:my_app/print/printer_service.dart'; 

class Transaction extends StatefulWidget {
    const Transaction({super.key});

  @override
  _TransactionState createState() => _TransactionState();

  

}

class _TransactionState extends State<Transaction>{

List<Map<String, dynamic>>transactionlist = [];
List<Map<String, dynamic>>ordered = [];
String? message;

DateTime? startDate;
DateTime? endDate;
bool isLoading = false;

dynamic? paidsales;
dynamic? unpaidsales;

 

@override
void initState(){
super.initState();
final today = DateTime.now();
  startDate = today;
  endDate = today;

  final formattedToday = DateFormat('yyyy-MM-dd').format(today);
  _transactions(startDate: formattedToday, endDate: formattedToday);
}



Future<void> _transactions({String? startDate, String? endDate}) async {
    setState(() {isLoading = true;});
  final uri = Uri.parse('$baseUrl/transactions').replace(queryParameters: {
    'userid': globalUserData['id'].toString(),
   'startDate': startDate,
    'endDate': endDate,
  });

  final res = await http.get(uri);

  if (res.statusCode == 200) {
    final data = json.decode(res.body);
    setState(() {
      transactionlist = List<Map<String, dynamic>>.from(data['transactions'] ?? []);
        paidsales = data['paid'] ?? '0';
        unpaidsales = data['unpaid'] ?? '0';
        isLoading = false;
    });
  } else {
    print('Failed to load transactions');
    setState(() {isLoading = false;});
  }
}



Future<Map<String, dynamic>> getordered(String tranid) async {
  final response = await http.get(Uri.parse("$baseUrl/getordered").replace(queryParameters:
  {
     'tranid': tranid,
  }));
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Failed");
  }
}



Future<void> returntable(String tranid, String tableID, String tablename ) async {
  final response = await http.get(Uri.parse("$baseUrl/returntable").replace(queryParameters:{
     'tranid': tranid,
     'tableID': tableID,
  }));
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
      message = data['message'];

      if(message == 'returned'){
         setState(() {      
         transactionlist.removeWhere((transaction) => transaction['id'].toString() == tranid.toString());  
      });
        Navigator.pop(context);
        Navigator.pop(context);
       Flushbar(
        messageText:  Text(
          'Oredered Returned to ${tablename}',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.symmetric(horizontal: 80),
        borderRadius: BorderRadius.circular(8),
        flushbarPosition: FlushbarPosition.TOP,
      ).show(context);

      }
      else {
        Navigator.pop(context);
        Flushbar(
        messageText:  Text(
          '${tablename} Occupied',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.symmetric(horizontal: 80),
        borderRadius: BorderRadius.circular(8),
        flushbarPosition: FlushbarPosition.TOP,
      ).show(context);
      }
  } else {
    throw Exception("Failed");
  }
}


  Future<void> _pickDate(bool isStart) async {
    // FocusScope.of(context).unfocus();

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

int currentPage = 1;
final int itemsPerPage = 10;


 @override
Widget build(BuildContext context) {
  double screenWidth = MediaQuery.of(context).size.width;
  double fontheader = screenWidth * 0.035; // 4.5% of screen width

  // Slice data for pagination
  final currentItems = transactionlist
      .skip((currentPage - 1) * itemsPerPage)
      .take(itemsPerPage)
      .toList();

  return Scaffold(
    appBar: AppBar(
      title:  Stack(
        alignment: Alignment.center,
    children: [
        Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '',
          style: TextStyle(fontSize: 16),
        ),
      ),
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Paid :', style: TextStyle(fontSize: 11, ), ),
            Text(
               ' ${paidsales?.toString() ?? "0.00"} ',
              style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
            ),
            Text('| Unpaid :', style: TextStyle(fontSize: 11, ), ),
            Text(
             ' ${unpaidsales?.toString() ?? "0.00"}',
              style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ],
  ),










      actions: [
        if (startDate != null && endDate != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Center(
              child: Text(
                '${DateFormat('MM/dd/yy').format(startDate!)} - ${DateFormat('MM/dd/yy').format(endDate!)}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
          ),
        IconButton(
          icon: Icon(Icons.date_range),
          tooltip: 'Select Date Range',
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Center(
                  child: SizedBox(
                    width: 350,
                    height: 600,
                    child: FocusScope(
                      node: FocusScopeNode(),
                      child: child!,
                    ),
                  ),
                );
              },
            );
            if (picked != null) {
              setState(() {
                startDate = picked.start;
                endDate = picked.end;
              });

              final formattedStart = DateFormat('yyyy-MM-dd').format(picked.start);
              final formattedEnd = DateFormat('yyyy-MM-dd').format(picked.end);

              await _transactions(startDate: formattedStart, endDate: formattedEnd);
              setState(() {
                currentPage = 1;
              });
            }
          },
        ),
      ],
    ),
    drawer: AppDrawer(),
    body: Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade800,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const SizedBox(width: 6),
                Expanded(
                  flex: 1,
                  child: Text('Transaction #',
                      style: TextStyle(
                          fontSize: fontheader,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
                Expanded(
                  flex: 1,
                  child: Text('Amount',
                      style: TextStyle(
                          fontSize: fontheader,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.end),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: 15),
                    child: Text(
                      'Sc',
                      style: TextStyle(
                          fontSize: fontheader,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                Expanded(
                  child: Text('Date',
                      style: TextStyle(
                          fontSize: fontheader,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1),
          const Divider(),
          Expanded(
            child: isLoading
                ? const Center(
                    child: SizedBox(
                      height: 30,
                      width: 30,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : ListView.builder(
                    itemCount: currentItems.length,
                    itemBuilder: (context, index) {
                      final transaction = currentItems[index];
                      // final orderedItems = transaction['ordered'] ?? [];
                      final tranid = transaction['id'];
                       final tableID = transaction['tableid'];
                       final tablename = transaction['table'];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 2,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              onTap: () async {
                                  final data = await getordered(tranid.toString());
                                   ordered = List<Map<String, dynamic>>.from(data['ordered'] ?? []);
                                showDialog(
                                  context: context,
                                  barrierDismissible: true,
                                  builder: (_) => Dialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: 400,
                                        maxHeight: MediaQuery.of(context).size.height * 0.7,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    "${transaction['number'] ?? ''}",
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),


                                                  Row(
                                                  children: [
                                                     if (globalUserData['role'] == 5 || globalUserData['role'] == 1) 
                                                   IconButton(
                                                      icon: Icon(Icons.keyboard_return, color: Colors.red),
                                                      onPressed: () {
                                                        showDialog(
                                                          context: context,
                                                         
                                                          builder: (_) => AlertDialog(
                                                             title: 
                                                             Row(
                                                              children: [
                                                             Icon(Icons.warning_amber_rounded, color: Colors.red), 
                                                             Text(" Return Item", style: TextStyle(fontSize: 16, color: Colors.red)),
                                                          
                                                              ],),
                    
                                                             content: SizedBox(
                                                              height: 80, 
                                                            child: Column(
                                                            children:[
                                                              Divider(),
                                                            Text('Are you sure you want to return this item to ${tablename} ?', style: TextStyle(fontSize: 12)), 
                                                             Divider(),
                                                            Text('NOTE: This action will return the transaction to the table.', style: TextStyle(fontSize: 12, color: Colors.red)),
                                                            ],
                                                            ),
                                                            
                                                             ),                                                
                                                            actions: [
                                                              TextButton(
                                                                child: Text('Cancel'),
                                                                onPressed: () => Navigator.pop(context),
                                                              ),
                                                              TextButton(
                                                                child: Text('Yes', style: TextStyle(color: Colors.red)),
                                                              
                                                                onPressed: () async{
                                                                 await returntable( tranid.toString(), tableID.toString(), tablename.toString());
                                                          
                                                               
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    ),





                                                  IconButton(
                                                    icon: Icon(Icons.print),
                                                    onPressed: () async {
                                                      await PrinterTransaction.printtransaction(
                                                          context, tranid);
                                                    },
                                                  ),
                                                    ],
                                                  ),


                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Divider(),
                                              Row(
                                                children: [
                                                  Text("Table: ",
                                                      style: TextStyle(
                                                          fontWeight: FontWeight.bold, fontSize: 14)),
                                                  Text("${transaction['table']}",
                                                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text("Mode of Payment: ",
                                                      style: TextStyle(
                                                          fontWeight: FontWeight.bold, fontSize: 14)),
                                                  Text("${transaction['mode_of_payment']}",
                                                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text("Cashier ID: ",
                                                      style: TextStyle(
                                                          fontWeight: FontWeight.bold, fontSize: 14)),
                                                  Text("${transaction['name']}",
                                                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                                                ],
                                              ),
                                              Divider(),
                                              const SizedBox(height: 12),
                                              Text("Ordered Items:",
                                                  style: TextStyle(
                                                      fontWeight: FontWeight.bold, fontSize: 14)),
                                              const SizedBox(height: 4),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: ordered.map<Widget>((ordered) {
                                                  return Padding(
                                                    padding: const EdgeInsets.symmetric(
                                                        horizontal: 20.0, vertical: 1),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Text("x${ordered['quantity']}  ${ordered['name']}",
                                                            style: TextStyle(
                                                                fontWeight: FontWeight.bold,
                                                                fontSize: 14)),
                                                        Text("₱${ordered['price']}",
                                                            style: TextStyle(
                                                                fontWeight: FontWeight.bold,
                                                                fontSize: 14)),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                              Divider(),
                                              const SizedBox(height: 12),
                                              Align(
                                                alignment: Alignment.centerRight,
                                                child: TextButton(
                                                  child: Text('Close'),
                                                  onPressed: () => Navigator.pop(context),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                          },
                          title: Row(
                            children: [
                              Icon(Icons.receipt_long, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  transaction['number'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  "₱${transaction['amount'] ?? '0.00'}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  "₱${transaction['sc_amount'] ?? '0.00'}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  transaction['date'] ?? '',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ), // expanded end
        const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: currentPage > 1
                    ? () {
                        setState(() {
                          currentPage--;
                        });
                      }
                    : null,
                child: Text('Previous'),
              ),
              const SizedBox(width: 16),

              // Page indicator
              Text(
                'Page $currentPage of ${(transactionlist.length / itemsPerPage).ceil()}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: (currentPage * itemsPerPage) < transactionlist.length
                    ? () {
                        setState(() {
                          currentPage++;
                        });
                      }
                    : null,
                child: Text('Next'),
              ),
            ],
          ),

        ], //children end
      ), // childe column end
    ), // padding end
  ); // scaffold end
} // build context end
} // _TransactionState end