import 'package:flutter/material.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/constants.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/print/print.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:my_app/helpers/database_helper.dart';
import 'package:permission_handler/permission_handler.dart';




class BluetoothPrinterSettingsPage extends StatefulWidget {
  @override
  State<BluetoothPrinterSettingsPage> createState() => _BluetoothPrinterSettingsPageState();
}

class _BluetoothPrinterSettingsPageState extends State<BluetoothPrinterSettingsPage> {
  final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];
  bool isLoading = true;
  String? savedDeviceAddress;




 @override
void initState() {
  super.initState();
    loadBluetoothDevices();
        checkAndRequestBluetoothPermissions().then((_) {
      // do something if needed
    });


}

Future<void> checkAndRequestBluetoothPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  Future<void> loadBluetoothDevices() async {
    try {
      await fetchSavedPrinter(); // fetch saved printer before showing list

      bool? isOn = await bluetooth.isOn;
      if (isOn == true) {
        List<BluetoothDevice> bondedDevices = await bluetooth.getBondedDevices();
        setState(() {
          devices = bondedDevices;
          isLoading = false;
        });
      } else {
        showError("Bluetooth is OFF. Please enable it.");
        setState(() => isLoading = false);
      }
    } catch (e) {
      showError("Failed to load Bluetooth devices.");
      setState(() => isLoading = false);
    }
  }

  // 🔹 NEW: Fetch saved printer from server
  Future<void> fetchSavedPrinter() async {
    try {
      final uri = Uri.parse('$baseUrl/get-printer');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          savedDeviceAddress = data['printer_address'];
        });
      } else {
        print("Failed to fetch saved printer");
      }
    } catch (e) {
      print("Error fetching saved printer: $e");
    }
  }

  Future<void> savePrinterToMySQL(String name, String address) async {
    try {
      final uri = Uri.parse('$baseUrl/save-printer').replace(queryParameters: {
        'printer_name': name,
        'printer_address': address,
      });

      final response = await http.get(uri);
      if (response.statusCode == 200) {
        setState(() => savedDeviceAddress = address);
        showMessage("✅ Saved printer: $name");
      } else {
        showError("❌ Failed to save printer to server.");
      }
    } catch (e) {
      showError("❌ Network error while saving printer.");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: Text("Bluetooth Printer Settings"),
      actions: [
            IconButton(
          icon: const Icon(Icons.settings, color: Colors.black),
          tooltip: 'Settings',
          onPressed: () {
             showDialog(
            context: context,
            builder: (context) => PrinterSettingsModal(),
          );
            
            print('Settings button tapped');
          
          },
        ),

          Padding(
          padding: const EdgeInsets.only(right: 10.0), // 👈 left margin
            child: TextButton(
                  onPressed: () async {
                  await PrinterService.printReceipt(context);
                  },
                  style: TextButton.styleFrom(
                    side: const BorderSide(color: Colors.black),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text(
                    'Test Print',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
            ),
      ],
      ),

      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : devices.isEmpty
              ? Center(child: Text("No paired Bluetooth printers found."))
              : ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return ListTile(
                      title: Text(device.name ?? "Unknown"),
                      subtitle: Text(device.address ?? ""),
                      trailing: savedDeviceAddress == device.address
                          ? Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      onTap: () => savePrinterToMySQL(
                        device.name ?? "Unknown",
                        device.address ?? "",
                      ),
                    );
                  },
                ),
    );
  }
}





 // <-- Add this import

class PrinterSettingsModal extends StatefulWidget {
  @override
  _PrinterSettingsModalState createState() => _PrinterSettingsModalState();
}

class _PrinterSettingsModalState extends State<PrinterSettingsModal> {
  final paperWidthController = TextEditingController();
  final marginLeftController = TextEditingController();
  final marginRightController = TextEditingController();
  String fontSize = 'M';
  bool isBold = false;

  final sizeLabels = {'S': 'x1', 'M': 'x2', 'L': 'x4'};

  

  String secondaryfontSize = 'M';
  bool secondaryisBold = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final data = await DBHelper.getSettings();
    if (data != null) {
      setState(() {
        paperWidthController.text = data['paperWidth'] ?? '';
        marginLeftController.text = data['marginLeft'] ?? '';
        marginRightController.text = data['marginRight'] ?? '';
        fontSize = data['fontSize'] ?? 'M';
        isBold = data['isBold'] == 1;

        secondaryfontSize = data['secondaryfontSize'] ?? 'M';
        secondaryisBold = data['secondaryisBold'] == 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Printer Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: paperWidthController,
              decoration: InputDecoration(labelText: 'Paper Width'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            TextField(
              controller: marginLeftController,
              decoration: InputDecoration(labelText: 'Margin Left'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            TextField(
              controller: marginRightController,
              decoration: InputDecoration(labelText: 'Margin Right'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Font Size:', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['S', 'M', 'L'].map((size) {
                return Row(
                  children: [
                    Radio<String>(
                      value: size,
                      groupValue: fontSize,
                      onChanged: (value) => setState(() => fontSize = value!),
                    ),
                    Text(size),
                  ],
                );
              }).toList(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bold:', style: TextStyle(fontWeight: FontWeight.bold)),
                Switch(
                  value: isBold,
                  onChanged: (value) => setState(() => isBold = value),
                ),
              ],
            ),



             Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Secondary Font Size: (Multiplier)', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['S', 'M', 'L'].map((size) {
                return Row(
                  children: [
                    Radio<String>(
                      value: size,
                      groupValue: secondaryfontSize,
                      onChanged: (value) => setState(() => secondaryfontSize = value!),
                    ),
                      Text(sizeLabels[size]!), 
                  ],
                );
              }).toList(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bold:', style: TextStyle(fontWeight: FontWeight.bold)),
                Switch(
                  value: secondaryisBold,
                  onChanged: (value) => setState(() => secondaryisBold = value),
                ),
              ],
            ),
          ],
        ),
      ),
      
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Save'),
          onPressed: () async {
            final settings = {
                  'id': 1,
                  'paperWidth': paperWidthController.text.trim().isEmpty
                      ? '0'
                      : paperWidthController.text.trim(),
                  'marginLeft': marginLeftController.text.trim().isEmpty
                      ? '0'
                      : marginLeftController.text.trim(),
                  'marginRight': marginRightController.text.trim().isEmpty
                      ? '0'
                      : marginRightController.text.trim(),
                  'fontSize': fontSize,
                  'isBold': isBold ? 1 : 0,
                  'secondaryfontSize': secondaryfontSize,
                  'secondaryisBold': secondaryisBold ? 1 : 0,
                };

            await DBHelper.saveSettings(settings);
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Printer settings saved locally.")),
            );
          },
        ),
      ],
    );
  }
}

