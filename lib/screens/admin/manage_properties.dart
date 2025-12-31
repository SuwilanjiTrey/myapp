// lib/screens/admin/manage_properties.dart
import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';

class ManagePropertiesScreen extends StatelessWidget {
  final String token;
  const ManagePropertiesScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage All Properties'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<List<Property>>(
        future: Properties.getAllProperties(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No properties found.'));
          } else {
            final properties = snapshot.data!;
            return ListView.builder(
              itemCount: properties.length,
              itemBuilder: (context, index) {
                final property = properties[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Image.network(property.imageUrl, width: 100, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 100, color: Colors.grey[300], child: const Icon(Icons.hotel))),
                    title: Text(property.name),
                    subtitle: Text('${property.location} - Partner ID: ${property.partnerId}'),
                    trailing: Text('\$${property.price}/night'),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}