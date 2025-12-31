// lib/screens/auth/auth_check.dart

import 'package:flutter/material.dart';
import 'package:myapp/screens/auth/login.dart';
import 'package:myapp/services/mock_api.dart';
import 'package:myapp/screens/dashboard.dart'; // Import your user dashboard
import 'package:myapp/screens/partner/partner_dashboard.dart';
import 'package:myapp/screens/admin/admin_dashboard.dart';


class AuthCheckScreen extends StatefulWidget {
  final String token;

  const AuthCheckScreen({super.key, required this.token});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    // Start the authentication check as soon as the screen is loaded
    _checkRoleAndRedirect();
  }

  Future<void> _checkRoleAndRedirect() async {
    try {
      // Call the mock API to get the user's profile
      final user = await MockApi.fetchUserProfile(widget.token);

      // Use pushAndRemoveUntil to prevent the user from going back
      // to the login or auth check screens.
      if (user.role == 'user') {
        // Navigate directly to the User's Dashboard with the token
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardScreen(token: widget.token),
          ),
          (Route<dynamic> route) => false,
        );
      } else if (user.role == 'partner') {
        // Navigate to the Partner's Dashboard
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => PartnerDashboardScreen(token: widget.token),
          ),
          (Route<dynamic> route) => false,
        );
      } else if (user.role == 'admin') { 
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => AdminDashboardScreen(token: widget.token)),
        (Route<dynamic> route) => false,
      );
      } else {
        // Handle unknown roles
        throw Exception('Unknown user role.');
      }
    } catch (e) {
      // If the API call fails (e.g., token is invalid), redirect to login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
      // Optionally show an error message
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    // While checking, show a loading indicator
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A7B7E)),
            ),
            SizedBox(height: 20),
            Text('Verifying your session...', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
