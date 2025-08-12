import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'dart:io';

import 'package:my_app/constants.dart'; // contains baseUrl
import 'package:my_app/globals.dart';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:my_app/helpers/database_helper.dart';

import 'printer_service.dart'; 
class PrinterTransaction{
  static final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  static Future<void> printtransaction(BuildContext context, dynamic tranid) async {
  
     await PrinterService.connectPrinter(context);
    //   final response = await http.get(Uri.parse('$baseUrl/get-printer'));
    //   if (response.statusCode != 200) {
    //     return _showDialog(context, "Error", "❌ Could not fetch saved printer from server.");
    //   }

    //   final data = json.decode(response.body);
    //   final savedAddress = data['printer_address'] ?? "";

    //       if (savedAddress.isEmpty) {
    //         return _showDialog(context, "No Printer Saved", "Please save a printer first.");
    //       }

    
    //   final List<BluetoothDevice> devices = await bluetooth.getBondedDevices();

    //   if (devices.isEmpty) {
    //     return _showDialog(
    //       context,
    //       "No Paired Printers",
    //       "No paired Bluetooth printers were found.\n\nDo you want to open Bluetooth settings?",
    //       showBluetoothOption: true,
    //     );
    //   }

    //   // 🔹Match saved printer
    //  BluetoothDevice? device;
    //     try {
    //       device = devices.firstWhere((d) => d.address == savedAddress);
    //     } catch (e) {
    //       device = null;
    //     }

    //   if (device == null) {
    //     return _showDialog(context, "Printer Not Found", "The saved printer is not paired on this device.");
    //   }

    //   // 🔹 Step 4: Connect to printer
    //   bool isConnected = (await bluetooth.isConnected) ?? false;

    //   if (!isConnected) {
    //     try {
    //       await bluetooth.connect(device);
    //       await Future.delayed(Duration(seconds: 1));
    //     } catch (e) {
    //       return _showDialog(context, "Connection Failed", "❌ Could not connect to the printer. Is it turned on?");
    //     } 
    //   }



  dynamic transactions = [];
  dynamic cashier = [];
  List<dynamic> ordered = [];
  List<dynamic> seniors = [];
  dynamic settings = [];

  dynamic? getwidth = 24;
  dynamic? getleftMargin = 1;
  dynamic? getrightMargin = 1;
  dynamic? getfontSize = "S";
  dynamic? getisBold = 0;

  dynamic? getsecondaryfontSize = "S";
  dynamic? getsecondaryisBold = 0;




  Future<void> fetchBill() async {
    String tranidStr = tranid.toString();

      final restransaction = await http.get(Uri.parse('$baseUrl/printtran')
       .replace(queryParameters:{
      'tranid': tranidStr,
      }   
      ));
      if (restransaction.statusCode == 200) 
      {
        final data = json.decode(restransaction.body); 
        {
          transactions = data['trans'] ?? [];
          ordered = data['orders'] ?? [];
          settings = data['settings'] ?? [];
          cashier = data['cashier'] ?? [];
        }
      }
      else
      {
       return _showDialog(context, "Error id"," ${tranid.toString()}");
      }
      
 }


double getSubtotal() {
  try {
    double subtotal = 0.0;

    for (var item in ordered) {
      if (item['type'] == 1) continue;
      final price = double.tryParse(item['amount'].toString()) ?? 0.0;
      subtotal += price;
    }

    return subtotal;
  } catch (e) {
    _showDialog(context, "Print Failed", "❌ Printer getSubtotal:\n${e.toString()}");
    return 0.0;
  }
}

double totalPayment() {
  try {
    double totalpayment = double.tryParse(transactions['amount'].toString()) ?? 0.0;;
    return totalpayment;
  } catch (e) {
    _showDialog(context, "Print Failed", "❌ Printer totalPayment:\n${e.toString()}");
    return 0.0;
  }
}

double changeAmount() {
    double change = 0.0;
    final total = double.tryParse(transactions['total'].toString()) ?? 0.0;
    double totalpayment = totalPayment();
    if (totalpayment >1 )
    change = totalpayment - total;  
    else {
      change = 0;
    }
    return change;
  }

// String formatLine(String left, String middle, String right, [int width = 48]) {
//   String result;

//   // Calculate how many spaces remain after placing all content
//   int totalContentLength = left.length + middle.length + right.length;

//   if (totalContentLength >= width) {  
//     // If content too long, just concat directly
//     result = '$left $middle $right';
//   } else {
//     // Add spacing between left-middle and middle-right
//     int space = width - totalContentLength;
//     int leftSpacing = (space / 2).floor();
//     int rightSpacing = space - leftSpacing;

//     result = left + ' ' * leftSpacing + middle + ' ' * rightSpacing + right;
//   }

//   return result;
// }






Future<void> getloadSettings() async  {
    final data = await DBHelper.getSettings();
    if (data != null) {
        print("🔍 DBHelper.getSettings() result: $data");
           getwidth = int.tryParse(data['paperWidth'].toString()) ?? 0;
           getleftMargin = int.tryParse(data['marginLeft'].toString()) ?? 0;
           getrightMargin = int.tryParse(data['marginRight'].toString()) ?? 0;
       
          getfontSize = data['fontSize']?.toString() ?? 'M';
          getisBold = int.tryParse(data['isBold'].toString()) ?? 0;

          getsecondaryfontSize = data['secondaryfontSize']?.toString() ?? 'M';
          getsecondaryisBold = int.tryParse(data['secondaryisBold'].toString()) ?? 0;
    }

  }





await getloadSettings();


String formatLine(String left, String middle, String right, {
   int width = 0,
   int leftMargin = 0,
   int rightMargin = 0,
}) 
{
    width = getwidth ?? width;
    leftMargin = getleftMargin  ?? leftMargin;
    rightMargin = getrightMargin ?? rightMargin;

  int usableWidth = width - leftMargin - rightMargin;
  int totalContentLength = left.length + middle.length + right.length;
  String result;

  if (totalContentLength >= usableWidth) {
    // Content too long, just concat with margins
    result = ' ' * leftMargin + '$left $middle $right' + ' ' * rightMargin;
  } else {
    // Space to distribute between left-middle and middle-right
    int space = usableWidth - totalContentLength;
    int leftSpacing = (space / 2).floor();
    int rightSpacing = space - leftSpacing;

    result = ' ' * leftMargin + left + ' ' * leftSpacing + middle + ' ' * rightSpacing + right + ' ' * rightMargin;
  }

  return result;
}

String centerText(String text, [int width = 0]) {
  width = getwidth ?? width;
  final lines = <String>[];


  for (int i = 0; i < text.length; i += width) {
    String line = text.substring(i, (i + width > text.length) ? text.length : i + width);
    int leftPadding = ((width - line.length) / 2).floor();
    lines.add(' ' * leftPadding + line);
  }

  return lines.join('\n');
}



String leftRight(String left, String right, {
  int width = 0, 
  int leftMargin = 0, 
  int rightMargin = 0
  })   {
    width = ((getwidth ?? width) / 2).toInt();
    leftMargin = getleftMargin  ?? leftMargin;
    rightMargin = getrightMargin ?? rightMargin;

  int usableWidth = width - leftMargin - rightMargin;
  int totalLength = left.length + right.length;

  if (totalLength >= usableWidth) {
    return ' ' * leftMargin + left + ' ' + right + ' ' * rightMargin;
  }

  // Otherwise, add space between left and right
  int space = usableWidth - totalLength;
  return ' ' * leftMargin + left + ' ' * space + right + ' ' * rightMargin;
}



      // 🔹 Step 5: Send print commands
    
      await fetchBill(); 
      final buffer = StringBuffer();    
      String valuebold = '\x1B\x45\x00'; // Bold OFF
      String valuesize = '\x1D\x21\x00';   // Normal size
      if (getsecondaryisBold == 1)  // Bold ON
      {
      valuebold = '\x1B\x45\x01';
      }

      if (getsecondaryfontSize == 'M')
      {
        valuesize = '\x1D\x21\x11'; // Double width + height
      }

      else if (getsecondaryfontSize == 'L')
      {
        valuesize = '\x1D\x21\x33'; // Double width + height
      }
     


      String boldOn = valuebold; 
      String boldOff = '\x1B\x45\x00'; // Bold OFF
      String doubleHeightWidthOn = valuesize ; 
      String normalSize = '\x1D\x21\x00';          // Normal size


      buffer.writeln(centerText(settings['name']?.toString() ?? ''));
      buffer.writeln(centerText(settings['address']?.toString() ?? ''));
      buffer.writeln(centerText("${settings['number']?.toString() ?? ''}"));

      buffer.writeln(centerText("-----------------------------"));
      buffer.writeln(centerText("-----------------------------"));
      buffer.writeln(formatLine("Cashier: ${cashier['name']?.toString() ?? '0'}", "", "${transactions['table_name']?.toString() ?? '0'}"));
      buffer.writeln(formatLine("Trans #: ${transactions['number']?.toString() ?? '0'}", "", "${transactions['created_at']?.toString() ?? '0'}"));
      buffer.writeln(formatLine("Customer Name: ", "", "${transactions['payor_name']?.toString() ?? ''}"));
      buffer.writeln(formatLine("Reference #:", "", "${transactions['payor_number']?.toString() ?? ''}"));
      buffer.writeln(formatLine("Mde of Payment:", "", "${transactions['mode_of_payment']?.toString() ?? ''}"));
    

      buffer.writeln(centerText("-----------------------------"));
    
      for (var item in ordered) {
        
      buffer.writeln(formatLine(
            item['quantity']?.toString() ?? '0',
            item['name']?.toString() ?? 'No Name',
            item['amount']?.toString() ?? '0',
          ));
        }
    

      buffer.writeln(centerText("-----------------------------"));
  

      buffer.writeln(formatLine("Subtotal", "", "${getSubtotal().toStringAsFixed(2)}"));
      
      buffer.writeln(centerText('PWD/SrCitizen'));
      buffer.writeln(formatLine("Customer #[${transactions['total_customer']?.toString() ?? '0'}] - ID [${transactions['customer_with_discount']?.toString() ?? '0'}]", "", "${transactions['pwd_amount']?.toString() ?? '0'}"));
      buffer.writeln(formatLine("Discount [${transactions['owner_discount_percent']?.toString() ?? '0'}]", "", " ${transactions['owner_discount_value']?.toString() ?? '0'}",));
      buffer.writeln(formatLine("Service Charge [${transactions['sc_percent']?.toString() ?? '0'}]", "", " ${transactions['sc_amount']?.toString() ?? '0'}",));

     if (transactions['is_vat'] == 1)
     {
      buffer.writeln(formatLine("VAT Sales", "", "${transactions['vatSales']?.toString() ?? '0'}"));
      buffer.writeln(formatLine("Less VAT", "", "${transactions['lessVatDeduction']?.toString() ?? '0'}"));
        buffer.writeln(formatLine("VAT Exempt Sales", "", "${transactions['vatExemptSales']?.toString() ?? '0'}",));
      buffer.writeln(formatLine("VAT", "", "${transactions['vat']?.toString() ?? '0'}"));
     }
     else{

     }
      buffer.writeln(centerText("-----------------------------"));

     
    


      buffer.writeln(boldOn + doubleHeightWidthOn);
      buffer.writeln(leftRight("TOTAL", " ${transactions['total']?.toString() ?? '0'}.00"));
      buffer.writeln(boldOff + normalSize);



      buffer.writeln(formatLine("Received Amount", "", "${totalPayment().toStringAsFixed(2)}"));
      buffer.writeln(formatLine("Change", "", "${changeAmount().toStringAsFixed(2)}"));
      buffer.writeln(formatLine("Remarks", "", ""));
      buffer.writeln(formatLine(
        (transactions['order_remarks']?.toString().trim().isNotEmpty ?? false)
            ? transactions['order_remarks'].toString()
            : '',
        "",
        "",
      ));
      buffer.writeln(centerText("-----------------------------"));
    
    
   
      buffer.writeln(""); 
      buffer.writeln(formatLine("", "Thank you for dining!", ""));
      buffer.writeln(formatLine("", "******", ""));
      buffer.writeln('');
       buffer.writeln('');
      buffer.writeln('');
         buffer.writeln('');
 
       
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x40]));
        if (getfontSize == 'S') {
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x01]));// Font A (default) Font b 01 (smaller)
        }
        else if (getfontSize == 'M'){
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x00]));// Font A (default) Font b 01 (smaller)
        }
        else
        await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x21, 0x11])); // No scaling (normal)


        if (getisBold == 1) {
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x45, 0x01]));  // Bold ON
        }
        else
        {
           await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x45, 0x00])); 
        }
  
        await bluetooth.writeBytes(Uint8List.fromList(utf8.encode(buffer.toString()))); //auto cut
        await bluetooth.writeBytes(Uint8List.fromList([0x0A, 0x0A, 0x0A]));
        await Future.delayed(Duration(milliseconds: 200));
        await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x56, 0x00]));


       
        await Future.delayed(Duration(seconds: 1));
        await bluetooth.disconnect();
   
    
  }

  static Future<void> _showDialog(BuildContext context, String title, String message,
      {bool showBluetoothOption = false}) async {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (showBluetoothOption)
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (Platform.isAndroid) {
                  final intent = AndroidIntent(
                    action: 'android.settings.BLUETOOTH_SETTINGS',
                  );
                  await intent.launch();
                }
              },
              child: const Text('Open Bluetooth'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
