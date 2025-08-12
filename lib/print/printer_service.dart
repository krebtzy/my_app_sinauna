import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:my_app/constants.dart'; 

import 'package:my_app/globals.dart';
import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

import 'package:my_app/helpers/database_helper.dart';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:my_app/constants.dart';



class PrinterService {
   static final BlueThermalPrinter _bluetooth = BlueThermalPrinter.instance;
  static BluetoothDevice? _device;
  static Timer? _keepAlive;
  static bool _isManuallyDisconnected = false;
  static bool _isConnecting = false;

  /// Connect to saved printer from bonded devices
  static Future<void> connectPrinter(BuildContext context) async {
    try {
      bool isConnected = await _bluetooth.isConnected ?? false;

      if (!isConnected) {
        List<BluetoothDevice> devices = await _bluetooth.getBondedDevices();
        if (devices.isNotEmpty) {
          await _bluetooth.connect(devices.first);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Connected to ${devices.first.name}')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⚠ No paired printers found')),
          );
        }
      } else {
          ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Printer already connected')),
        );
      }
    } catch (e) {
      _showDialog(context, "Error", "❌ $e");
    } finally {
      _isConnecting = false;
    }
  }

  /// Print text instantly (assumes already connected)
  static Future<void> printNow(String text) async {
    if (!(await _bluetooth.isConnected ?? false)) {
      throw Exception("Printer not connected");
    }
    await _bluetooth.printCustom(text, 1, 1);
  }

  /// Keep the printer connection alive
  static void startKeepAlive() {
    _keepAlive?.cancel();
    _keepAlive = Timer.periodic(const Duration(seconds: 8), (_) async {
      if (await _bluetooth.isConnected ?? false && !_isManuallyDisconnected) {
        try {
          await _bluetooth.printCustom(" ", 0, 0); // Invisible keep-alive
          debugPrint("📡 Keep-alive sent");
        } catch (e) {
          debugPrint("⚠️ Keep-alive failed: $e");
        }
      }
    });
  }

  /// Manually disconnect printer
  static Future<void> disconnectPrinter() async {
    _keepAlive?.cancel();
    if (await _bluetooth.isConnected ?? false) {
      await _bluetooth.disconnect();
      _isManuallyDisconnected = true;
      debugPrint("🔌 Printer manually disconnected");
    }
  }

  /// Dialog helper
  static void _showDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}