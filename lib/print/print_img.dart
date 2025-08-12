import 'dart:typed_data';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'package:android_intent_plus/android_intent.dart';

import 'package:my_app/constants.dart'; // Contains your baseUrl

class PrinterImageService {
  static final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  static final ScreenshotController screenshotController = ScreenshotController();

  static Future<void> printImageReceipt(BuildContext context) async {
    try {
      // 🔹 1. Get saved printer
      final response = await http.get(Uri.parse('$baseUrl/get-printer'));
      if (response.statusCode != 200) {
        return _showDialog(context, "Error", "❌ Could not fetch saved printer.");
      }

      final data = json.decode(response.body);
      final savedAddress = data['printer_address'] ?? "";
      if (savedAddress.isEmpty) {
        return _showDialog(context, "No Printer Saved", "Please save a printer first.");
      }

      // 🔹 2. Find paired printer
     final List<BluetoothDevice> devices = await bluetooth.getBondedDevices();

BluetoothDevice? device;
try {
  device = devices.firstWhere((d) => d.address == savedAddress);
} catch (_) {
  device = null;
}

if (device == null) {
  return _showDialog(context, "Printer Not Found", "The saved printer is not paired.");
}

      // 🔹 3. Connect to printer
      final isConnected = await bluetooth.isConnected ?? false;
      if (!isConnected) {
        await bluetooth.connect(device);
        await Future.delayed(Duration(seconds: 1));
      }

      // 🔹 4. Get receipt data
      final billResponse = await http.get(Uri.parse('$baseUrl/print'));
      if (billResponse.statusCode != 200) {
        return _showDialog(context, "Error", "❌ Failed to fetch receipt data.");
      }

      final billData = json.decode(billResponse.body);

      // 🔹 5. Generate image from widget
      final imageBytes = await screenshotController.captureFromWidget(
        _buildReceiptWidget(billData),
        delay: const Duration(milliseconds: 100),
      );

      if (imageBytes != null) {
        await bluetooth.writeBytes(imageBytes);
        await Future.delayed(Duration(seconds: 1));
        await bluetooth.disconnect();
      } else {
        return _showDialog(context, "Error", "❌ Failed to capture receipt image.");
      }
    } catch (e) {
      return _showDialog(context, "Error", "❌ ${e.toString()}");
    }
  }

  static Widget _buildReceiptWidget(dynamic data) {
    final trans = data['trans'] ?? {};
    final orders = data['orders'] ?? [];
    final payments = data['payments'] ?? [];
    final settings = data['settings'] ?? {};
    final dineinCount = data['orderdineincount'] ?? 0;
    final takeoutCount = data['ordertakeoutcount'] ?? 0;

    double getSubtotal() {
      return orders.where((item) => item['type'] != 1).fold(0.0,
        (sum, item) => sum + (double.tryParse(item['amount'].toString()) ?? 0.0));
    }

    double getTotalPayment() {
      return payments.fold(0.0,
        (sum, mop) => sum + (double.tryParse(mop['amount'].toString()) ?? 0.0));
    }

    double getChange() {
      final total = double.tryParse(trans['total'].toString()) ?? 0.0;
      return getTotalPayment() - total;
    }

    return Material(
      color: Colors.white,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(settings['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            Center(child: Text(settings['address'] ?? '')),
            Center(child: Text("TIN #: ${settings['tin'] ?? ''}")),
            const Divider(thickness: 2),
            Text("Trans #: ${trans['number']}"),
            Text("Table: ${trans['table_name']}"),
            Text("Server: ${trans['name']}"),
            Text("Date: ${trans['created_at']}"),
            const Divider(thickness: 2),
            Center(child: Text("ORDER SLIP", style: const TextStyle(fontWeight: FontWeight.bold))),
            if (dineinCount > 0) ...[
              const Divider(),
              const Text("DINE-IN"),
              for (var item in orders)
                if (item['item_takeout'] == 0)
                  Text("${item['quantity']}  ${item['name']}      ${item['amount']}"),
            ],
            if (takeoutCount > 0) ...[
              const Divider(),
              const Text("TAKE-OUT"),
              for (var item in orders)
                if (item['item_takeout'] == 1)
                  Text("${item['quantity']}  ${item['name']}      ${item['amount']}"),
            ],
            const Divider(),
            Text("Subtotal:             ₱${getSubtotal().toStringAsFixed(2)}"),
            Text("Discount:             ₱${trans['ld_value'] ?? '0'}"),
            Text("Service Charge:       ₱${trans['service_charge'] ?? '0'}"),
            Text("TOTAL:               ₱${trans['total'] ?? '0'}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            if (trans['mode_of_payment'] == 'MULTIPLE') ...[
              const Text("MODE OF PAYMENTS", style: TextStyle(fontWeight: FontWeight.bold)),
              for (var mop in payments)
                Text("${mop['mop']}: ₱${mop['amount']}"),
              const Divider(),
            ],
            Text("Received Amount:      ₱${getTotalPayment().toStringAsFixed(2)}"),
            Text("Change:               ₱${getChange().toStringAsFixed(2)}"),
            const Divider(),
            const Text("MANDATE DISCOUNT DETAILS"),
            const Text("ID: ____________"),
            Text("Name: ${trans['payor_name'] ?? ''}"),
            Text("Signature: ${trans['payor_number'] ?? ''}"),
            const Divider(),
            Text("No. of Guests:        ${trans['total_customer']}"),
            Text("With Discount:        ${trans['custome_with_discount']}"),
            const Divider(),
            const Center(child: Text("Thank you!", style: TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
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
