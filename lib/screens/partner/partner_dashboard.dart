// lib/screens/partner/partner_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:myapp/screens/partner/property_list.dart';
import 'package:myapp/screens/booking/bookings_overview.dart'; // Check this path
import 'package:myapp/screens/partner/revenue.dart';
import 'package:myapp/screens/partner/partner_settings_screen.dart';
import 'package:myapp/services/mock_property.dart'; // New import

class PartnerDashboardScreen extends StatefulWidget {
  final String token;
  const PartnerDashboardScreen({super.key, required this.token});

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  int _selectedIndex = 0;
  late Future<List<Property>> _propertiesFuture;
  late Future<List<Booking>> _bookingsFuture;
  late Future<Revenue> _revenueFuture;

  @override
  void initState() {
    super.initState();
    // Updated API calls
    _propertiesFuture = Properties.getPartnerProperties(widget.token);
    _bookingsFuture = Properties.getPartnerBookings(widget.token);
    _revenueFuture = Properties.getPartnerRevenue(widget.token);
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
        return PropertyListScreen(token: widget.token);
      case 2:
        return BookingsOverviewScreen(token: widget.token);
      case 3:
        return RevenueScreen(token: widget.token);
      case 4:
        return PartnerSettingsScreen(token: widget.token);
      default:
        return _buildHomeTab();
    }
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
          icon: Icon(Icons.hotel),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.trending_up),
          label: 'Revenue',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }

  // --- The following are the original builder methods, now in the Home tab ---

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetricsCards(),
          const SizedBox(height: 24),
          _buildRecentBookings(),
        ],
      ),
    );
  }

  Widget _buildMetricsCards() {
    return FutureBuilder<Revenue>(
      future: _revenueFuture,
      builder: (context, revenueSnapshot) {
        final totalRevenue = revenueSnapshot.data?.totalRevenue.toStringAsFixed(2) ?? '0.00';
        return Row(
          children: [
            Expanded(child: _buildMetricCard('Total Revenue', '\$$totalRevenue', Icons.attach_money)),
            const SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Active Bookings', '3', Icons.book_online)),
            const SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Properties', '2', Icons.hotel)),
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

  Widget _buildRecentBookings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Bookings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        FutureBuilder<List<Booking>>(
          future: _bookingsFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            final bookings = snapshot.data!.take(3).toList();
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text(booking.propertyName),
                  subtitle: Text('Guest: ${booking.guestName}'),
                  trailing: Chip(label: Text(booking.status.replaceAll('_', ' ').toUpperCase())),
                );
              },
            );
          },
        ),
      ],
    );
  }
}