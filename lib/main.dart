// lib/main.dart

import 'package:flutter/material.dart';
import 'package:myapp/screens/auth/login.dart';
import 'package:myapp/screens/dashboard.dart';
import 'package:myapp/widgets/theme_manager.dart'; // 1. Import the widget

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeManager( // 2. Replace MaterialApp with ThemeManager
      title: 'RUU CONNECT',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
      child: const LoginScreen(), // 3. Pass the home screen as the child
    );
  }
}