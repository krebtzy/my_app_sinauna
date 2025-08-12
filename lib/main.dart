import 'package:flutter/material.dart';
import 'dart:convert';
import 'login_page.dart';
import 'main_page.dart'; // This contains MainPage widget
import 'package:shared_preferences/shared_preferences.dart';
import 'globals.dart'; 
import 'orders.dart';// Don't forget this import!

Future<void> loadGlobals() async {
  final prefs = await SharedPreferences.getInstance();
  globalUsername = prefs.getString('globalUsername') ?? '';
  globalToken = prefs.getString('globalToken') ?? '';
  String? userData = prefs.getString('globalUserData');
  if (userData != null) {
    globalUserData = json.decode(userData);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlobals(); // ✅ Load global variables from storage
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drawer Navigation Demo',
      initialRoute: globalToken.isNotEmpty ? '/orders' : '/', // ✅ Auto-login if token exists
      routes: {
        '/': (context) => const LoginPage(),

        '/orders': (context) => Orders(), 
        '/main': (context) =>  MainPage(),
      },
    );
  }
}
