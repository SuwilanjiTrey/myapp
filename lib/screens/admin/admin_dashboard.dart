// lib/screens/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:myapp/services/mock_api.dart';
import 'package:myapp/screens/admin/manage_users.dart';
import 'package:myapp/screens/admin/manage_properties.dart';
import 'package:myapp/screens/analytics/analytics_dashboard.dart';
import 'package:myapp/screens/admin/admin_settings_screen.dart';
import 'package:myapp/services/mock_property.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String token;
  const AdminDashboardScreen({super.key, required this.token});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;
  late Future<AnalyticsData> _analyticsFuture;

  @override
  void initState() {
    super.initState();
    _analyticsFuture = Properties.getAnalyticsData(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: _buildCurrentTab(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return ManageUsersScreen(token: widget.token);
      case 2:
        return ManagePropertiesScreen(token: widget.token);
      case 3:
        return AnalyticsDashboardScreen(token: widget.token);
      case 4:
        return AdminSettingsScreen(token: widget.token);
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildMetricsCards(),
          const SizedBox(height: 24),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      selectedItemColor: const Color(0xFF1A7B7E),
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Users',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.hotel),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Analytics',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }

  // --- The following are the original builder methods from your dashboard ---

  Widget _buildHeader() {
    return const Text(
      'Welcome, Admin!',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A7B7E)),
    );
  }

  Widget _buildMetricsCards() {
    return FutureBuilder<AnalyticsData>(
      future: _analyticsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        return Row(
          children: [
            Expanded(child: _buildMetricCard('Total Users', data.totalUsers.toString(), Icons.people)),
            const SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Properties', data.totalProperties.toString(), Icons.hotel)),
            const SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Bookings', data.totalBookings.toString(), Icons.book_online)),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xFF1A7B7E)),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Sign-ups', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        FutureBuilder<List<User>>(
          future: MockApi.getAllUsers(widget.token),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            final users = snapshot.data!.take(3).toList();
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  leading: Icon(Icons.person, color: _getRoleColor(user.role)),
                  title: Text(user.name),
                  subtitle: Text(user.email),
                  trailing: Chip(label: Text(user.role.toUpperCase())),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.purple;
      case 'partner':
        return Colors.orange;
      default:
        return const Color(0xFF1A7B7E);
    }
  }
}