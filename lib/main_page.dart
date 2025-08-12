import 'package:flutter/material.dart';
import 'globals.dart';
import 'app_drawer.dart'; 

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  void _logout(BuildContext context) {
    // Clear global variables
    globalUsername = '';
    globalID = '';
    globalUserData = {};
    globalToken = '';

    // Navigate to login page and remove all previous routes
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Main Page'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      drawer: AppDrawer(),
      body: Center(
        child: Text(
          'Welcome, ${globalUserData['username']} (ID: ${globalUserData['id']})',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
