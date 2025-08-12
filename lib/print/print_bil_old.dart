// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:android_intent_plus/android_intent.dart';
// import 'dart:io';

// import 'package:my_app/constants.dart'; // contains baseUrl
// import 'package:my_app/globals.dart';
// import 'dart:typed_data';


// class PrinterBillService {
//   static final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

//   static Future<void> printbillReceipt(BuildContext context, dynamic tableID) async {
//     try {
    
//       final response = await http.get(Uri.parse('$baseUrl/get-printer'));
//       if (response.statusCode != 200) {
//         return _showDialog(context, "Error", "❌ Could not fetch saved printer from server.");
//       }

//       final data = json.decode(response.body);
//       final savedAddress = data['printer_address'] ?? "";

//           if (savedAddress.isEmpty) {
//             return _showDialog(context, "No Printer Saved", "Please save a printer first.");
//           }

    
//       final List<BluetoothDevice> devices = await bluetooth.getBondedDevices();

//       if (devices.isEmpty) {
//         return _showDialog(
//           context,
//           "No Paired Printers",
//           "No paired Bluetooth printers were found.\n\nDo you want to open Bluetooth settings?",
//           showBluetoothOption: true,
//         );
//       }

//       // 🔹Match saved printer
//      BluetoothDevice? device;
//         try {
//           device = devices.firstWhere((d) => d.address == savedAddress);
//         } catch (e) {
//           device = null;
//         }

//       if (device == null) {
//         return _showDialog(context, "Printer Not Found", "The saved printer is not paired on this device.");
//       }

//       // 🔹 Step 4: Connect to printer
//       bool isConnected = (await bluetooth.isConnected) ?? false;

//       if (!isConnected) {
//         try {
//           await bluetooth.connect(device);
//           await Future.delayed(Duration(seconds: 1));
//         } catch (e) {
//           return _showDialog(context, "Connection Failed", "❌ Could not connect to the printer. Is it turned on?");
//         } 
//       }




//   dynamic transactions = [];
//   List<dynamic> ordered = [];
//   // List<dynamic> seniors = [];
//   // List<dynamic> payments = [];
//   dynamic settings = [];
//   dynamic orderdineincount = 0;
//   dynamic ordertakeoutcount = 0;



//   Future<void> fetchBill() async {
//     String tableIDStr = tableID.toString();

//       final restransaction = await http.get(Uri.parse('$baseUrl/print')
//        .replace(queryParameters:{
//       'tableID': tableIDStr,
//       }   
//       ));
//       if (restransaction.statusCode == 200) 
//       {
//         final data = json.decode(restransaction.body); 
//         {
//           transactions = data['trans'] ?? [];
//           ordered = data['orders'] ?? [];
//           // seniors = data['seniors'] ?? [];
//           // payments = data['payments'] ?? [];
//           settings = data['settings'] ?? [];
//           orderdineincount = data['orderdineincount'] ?? 0;
//           ordertakeoutcount = data['ordertakeoutcount'] ?? 0;
//         }
//       }
//       else
//       {
//        return _showDialog(context, "Error id"," ${tableID.toString()}");
//       }
      
//  }


// double getSubtotal() {
//   try {
//     double subtotal = 0.0;

//     for (var item in ordered) {
//       if (item['type'] == 1) continue;
//       final price = double.tryParse(item['amount'].toString()) ?? 0.0;
//       subtotal += price;
//     }

//     return subtotal;
//   } catch (e) {
//     _showDialog(context, "Print Failed", "❌ Printer error:\n${e.toString()}");
//     return 0.0;
//   }
// }

// double totalPayment() {
//   try {
//     double totalpayment =  double.tryParse(transactions['amount'].toString()) ?? 0.0;;
//     // for (var mop in payments) {
//     //   final amount = double.tryParse(mop['amount'].toString()) ?? 0.0;
//     //   totalpayment += amount;
//     // }
//     return totalpayment;
//   } catch (e) {
//     _showDialog(context, "Print Failed", "❌ Printer error:\n${e.toString()}");
//     return 0.0;
//   }
// }

// double changeAmount() {
//     double change = 0.0;
//     final total = double.tryParse(transactions['total'].toString()) ?? 0.0;
//     double totalpayment = totalPayment();
//     change = totalpayment - total;  
//     return change;
//   }

// // String formatLine(String left, String middle, String right, [int width = 48]) {
// //   String result;
// //   // Calculate how many spaces remain after placing all content
// //   int totalContentLength = left.length + middle.length + right.length;
// //   if (totalContentLength >= width) {  
// //     // If content too long, just concat directly
// //     result = '$left $middle $right';
// //   } else {
// //     // Add spacing between left-middle and middle-right
// //     int space = width - totalContentLength;
// //     int leftSpacing = (space / 2).floor();
// //     int rightSpacing = space - leftSpacing;
// //     result = left + ' ' * leftSpacing + middle + ' ' * rightSpacing + right;
// //   }
// //   return result;
// // }

// String formatLine(String left, String middle, String right, {
//   int width = 48,
//   int leftMargin = 3,
//   int rightMargin = 3,
// }) {
//   // Calculate usable width after margins
//   int usableWidth = width - leftMargin - rightMargin;

//   int totalContentLength = left.length + middle.length + right.length;

//   String result;

//   if (totalContentLength >= usableWidth) {
//     // Content too long, just concat with margins
//     result = ' ' * leftMargin + '$left $middle $right' + ' ' * rightMargin;
//   } else {
//     // Space to distribute between left-middle and middle-right
//     int space = usableWidth - totalContentLength;
//     int leftSpacing = (space / 2).floor();
//     int rightSpacing = space - leftSpacing;

//     result = ' ' * leftMargin + left + ' ' * leftSpacing + middle + ' ' * rightSpacing + right + ' ' * rightMargin;
//   }

//   return result;
// }

// String centerText(String text, [int width = 48]) {
//   final lines = <String>[];


//   for (int i = 0; i < text.length; i += width) {
//     String line = text.substring(i, (i + width > text.length) ? text.length : i + width);
//     int leftPadding = ((width - line.length) / 2).floor();
//     lines.add(' ' * leftPadding + line);
//   }

//   return lines.join('\n');
// }
//       // 🔹 Step 5: Send print commands
//       try {
//       await fetchBill(); 
//       final buffer = StringBuffer();    
//       //   await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x21, 0x10]));     
//       //   await bluetooth.writeBytes(Uint8List.fromList(
//       //     utf8.encode(centerText(settings['name']?.toString() ?? 'NO STORE NAME') + '\n'),
//       //   ));
//       //  await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x01]));

//       buffer.writeln(centerText(settings['name']?.toString() ?? ''));
//       buffer.writeln(centerText(settings['address']?.toString() ?? ''));
//       buffer.writeln(centerText("TIN #:, ${settings['tin']?.toString() ?? ''}"));

//       buffer.writeln(centerText("------------------------------------------"));
//       buffer.writeln(centerText("------------------------------------------"));

//       buffer.writeln(formatLine("Trans #: ${transactions['number']?.toString() ?? '0'}", "", ""));
//       buffer.writeln(formatLine("Table:  ${transactions['table_name']?.toString() ?? '0'}", "", ""));
//        buffer.writeln(formatLine("Server: ${transactions['name']?.toString() ?? '0'}", "", ""));
//        buffer.writeln(formatLine("Date: ${transactions['created_at']?.toString() ?? '0'}", "", ""));

//       buffer.writeln(centerText("------------------------------------------"));
//       buffer.writeln(centerText("------------------------------------------"));
//       buffer.writeln(centerText("ORDER SLIP"));
//       buffer.writeln(centerText("------------------------------------------"));

//     if (orderdineincount >= 1) {
//       buffer.writeln(centerText("DINE-IN"));
//       for (var item in ordered) {
//         if (item['item_takeout'] == 0) {
//           String amount = '';
//           if (item['type'] == 1) {
//             amount = '0';
//           } else {
//             amount = item['amount']?.toString() ?? '0';
//           }
//           buffer.writeln(formatLine(
//             item['quantity']?.toString() ?? '0',
//             item['name']?.toString() ?? 'No Name',
//             amount,
//           ));
//         }
//       }
//     }

// // TAKE-OUT
//       buffer.writeln(centerText("------------------------------------------"));
//       if (ordertakeoutcount >= 1) {
//         buffer.writeln(centerText("TAKE-OUT"));
//         for (var item in ordered) {
//           if (item['item_takeout'] == 1) {
//             buffer.writeln(formatLine(
//               item['quantity']?.toString() ?? '0',
//               item['name']?.toString() ?? 'No Name',
//               item['amount']?.toString() ?? '0',
//             ));
//           }
//         }
//       }
      

//       buffer.writeln(centerText("------------------------------------------"));
  

//       buffer.writeln(formatLine("Subtotal", "", "${getSubtotal().toStringAsFixed(2)}"));

//       buffer.writeln(formatLine("Less VAT Deduction", "", "0.00"));
//       buffer.writeln(formatLine("Discount", "", " ${transactions['ld_value']?.toString() ?? '0'}",));
//       buffer.writeln(formatLine("Service Charge", "", "${transactions['service_charge']?.toString() ?? '0'}"));
//       buffer.writeln(formatLine("TOTAL", "", "${transactions['total']?.toString() ?? '0'}"));

//       buffer.writeln(centerText("------------------------------------------"));

//       buffer.writeln(formatLine("VAT Sales", "", "${transactions['vatSales']?.toString() ?? '0'}"));
//       buffer.writeln(formatLine("VAT Exempt Sales", "", "${transactions['vatExemptSales ']?.toString() ?? '0'}",));
//       buffer.writeln(formatLine("VAT", "", "${transactions['vat']?.toString() ?? '0'}"));

//       buffer.writeln(centerText("------------------------------------------"));

//       if (transactions['mode_of_payment'] == null)
//       {
//       buffer.writeln(formatLine("TOTAL", "", "${transactions['total']?.toString() ?? '0'}"));
//       }
//       else
//       {
//       buffer.writeln(centerText("MODE OF PAYMENTS"));

//           if (transactions['mode_of_payment'] == 'MULTIPLE') {
//         for (var modeofpayment in payments) {
//           buffer.writeln(formatLine(
//             "${modeofpayment['mop']?.toString() ?? '0'}", 
//             "", 
//             "${modeofpayment['amount']?.toString() ?? '0'}"
//           ));
//         }
//       }
//       buffer.writeln(centerText("------------------------------------------"));
//      // buffer.writeln(formatLine("Subtotal", "", "${totalPayment().toStringAsFixed(2)}"));
//       buffer.writeln(formatLine("Received Amount", "", "${totalPayment().toStringAsFixed(2)}"));
//       buffer.writeln(formatLine("Change", "", "${changeAmount().toStringAsFixed(2)}"));

//       buffer.writeln(centerText("------------------------------------------"));

//       buffer.writeln(centerText("MANDATE DISCOUNT DETAILS"));
//       buffer.writeln(formatLine(" Customer #${transactions['total_customer']?.toString() ?? '0'} ", "-", " ID [${transactions['customer_with_discount']?.toString() ?? '0'}]"));
//       buffer.writeln(formatLine("Name", "", "${transactions['payor_name']?.toString() ?? '0'}"));
//       buffer.writeln(formatLine("Signature:", "", "${transactions['payor_number']?.toString() ?? '0'}"));

//       buffer.writeln(centerText("------------------------------------------"));
//       buffer.writeln(formatLine("No. of Guests", "", "${transactions['total_customer']?.toString() ?? '0'}"));
//       buffer.writeln(formatLine("With Discount", "", "${transactions['custome_with_discount']?.toString() ?? '0'}"));
//   }
//       buffer.writeln(""); 
//       buffer.writeln(""); 
//       buffer.writeln(formatLine("", "Thank you!", ""));
 
//         // final bytes = latin1.encode(buffer.toString());

//         // bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x40]));      // ESC @ - Initialize
//         // bluetooth.writeBytes(bytes); 
//         await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x40]));
//         await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x00])); // Font A (default) Font b 01 (smaller)
//         await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x21, 0x00])); // No scaling (normal)
//         await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x45, 0x01]));  // Bold ON
//         // await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x7C, 0x30]));  //can be 30 for max
  
//         await bluetooth.writeBytes(Uint8List.fromList(utf8.encode(buffer.toString())));
//         await Future.delayed(Duration(milliseconds: 200));
//         await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x56, 0x00]));



       

        

      


       
//         await Future.delayed(Duration(seconds: 1));
//         await bluetooth.disconnect();
//       } catch (e) {
//         return _showDialog(context, "Print Failed", "❌ Printer error: ${e.toString()}");
//       }
//     } catch (e) {
//       return _showDialog(context, "Unexpected Error", "❌ ${e.toString()}");
//     }
//   }

//   static Future<void> _showDialog(BuildContext context, String title, String message,
//       {bool showBluetoothOption = false}) async {
//     return showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(title),
//         content: Text(message),
//         actions: [
//           if (showBluetoothOption)
//             TextButton(
//               onPressed: () async {
//                 Navigator.of(context).pop();
//                 if (Platform.isAndroid) {
//                   final intent = AndroidIntent(
//                     action: 'android.settings.BLUETOOTH_SETTINGS',
//                   );
//                   await intent.launch();
//                 }
//               },
//               child: const Text('Open Bluetooth'),
//             ),
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
// }
