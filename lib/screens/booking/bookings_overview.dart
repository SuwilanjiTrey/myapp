import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';

class BookingsOverviewScreen extends StatelessWidget {
  final String token;
  const BookingsOverviewScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings Overview'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<List<Booking>>(
        future: Properties.getPartnerBookings(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No bookings found.'));
          } else {
            final bookings = snapshot.data!;
            return ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(booking.propertyName),
                    subtitle: Text('Guest: ${booking.guestName}\n${booking.checkIn.toLocal()} - ${booking.checkOut.toLocal()}'),
                    trailing: Chip(
                      label: Text(booking.status.replaceAll('_', ' ').toUpperCase()),
                      backgroundColor: _getStatusColor(booking.status),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed': return Colors.blue.withOpacity(0.2);
      case 'checked_in': return Colors.green.withOpacity(0.2);
      case 'cancelled': return Colors.red.withOpacity(0.2);
      default: return Colors.grey.withOpacity(0.2);
    }
  }
}