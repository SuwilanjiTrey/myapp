import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';

class RevenueScreen extends StatelessWidget {
  final String token;
  const RevenueScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revenue'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<Revenue>(
        future: Properties.getPartnerRevenue(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No revenue data.'));
          } else {
            final revenue = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Card(
                    child: ListTile(
                      title: const Text('Total Revenue'),
                      subtitle: Text('\$${revenue.totalRevenue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      title: const Text('This Month'),
                      subtitle: Text('\$${revenue.thisMonthRevenue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      title: const Text('Last Payout Date'),
                      subtitle: Text(revenue.lastPayoutDate.toLocal().toString().split(' ')[0]),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}