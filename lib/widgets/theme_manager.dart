// lib/widgets/theme_manager.dart

import 'package:flutter/material.dart';
import 'package:myapp/screens/auth/login.dart';

class ThemeManager extends StatefulWidget {
  final Widget child;
  final String title;
  final ThemeData theme;
  final Map<String, Widget Function(BuildContext)> routes;

  const ThemeManager({
    super.key, 
    required this.child, 
    required this.title, 
    required this.theme, 
    required this.routes, required LoginScreen home
  });

  @override
  State<ThemeManager> createState() => _ThemeManagerState();

  static _ThemeManagerState? of(BuildContext context) {
    return context.findAncestorStateOfType<_ThemeManagerState>();
  }
}

class _ThemeManagerState extends State<ThemeManager> {
  bool _isDarkMode = false;

  // Use the theme passed from main.dart for the light theme
  ThemeData get _lightTheme => widget.theme;

  // Create a dark theme based on the light theme's primary color
  ThemeData get _darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primarySwatch: widget.theme.primarySwatch,
      scaffoldBackgroundColor: Colors.grey[900],
    );
  }

  void toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.title,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routes: widget.routes,
      home: widget.child,
      debugShowCheckedModeBanner: false,
    );
  }
}

extension on ThemeData {
  MaterialColor? get primarySwatch => null;
}