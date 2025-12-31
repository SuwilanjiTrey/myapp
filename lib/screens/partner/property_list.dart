import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';
import 'package:myapp/screens/partner/add_property.dart';
import 'package:myapp/screens/partner/edit_property.dart';

class PropertyListScreen extends StatefulWidget {
  final String token;
  const PropertyListScreen({super.key, required this.token});

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  late Future<List<Property>> _propertiesFuture;

  @override
  void initState() {
    super.initState();
    _propertiesFuture = Properties.getPartnerProperties(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Properties'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<List<Property>>(
        future: _propertiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('You have no properties listed.'));
          } else {
            final properties = snapshot.data!;
            return ListView.builder(
              itemCount: properties.length,
              itemBuilder: (context, index) {
                final property = properties[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Image.network(property.imageUrl, width: 100, fit: BoxFit.cover),
                    title: Text(property.name),
                    subtitle: Text('${property.location} - \$${property.price}/night'),
                    trailing: const Icon(Icons.edit),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EditPropertyScreen(token: widget.token, property: property)),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddPropertyScreen(token: widget.token)),
        ),
        backgroundColor: const Color(0xFF1A7B7E),
        child: const Icon(Icons.add),
      ),
    );
  }
}