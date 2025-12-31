import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';
import 'package:myapp/screens/partner/property_list.dart';

class AddPropertyScreen extends StatefulWidget {
  final String token;
  const AddPropertyScreen({super.key, required this.token});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  final List<String> _amenities = ['WiFi', 'Breakfast', 'Pool', 'Gym', 'Spa', 'Parking'];
  Set<String> _selectedAmenities = {};

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await Properties.addProperty(widget.token, {
        'name': _nameController.text,
        'location': _locationController.text,
        'price': double.parse(_priceController.text),
        'description': _descriptionController.text,
        'amenities': _selectedAmenities.toList(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property Added!'), backgroundColor: Colors.green));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PropertyListScreen(token: widget.token)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Property')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Property Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _locationController, decoration: const InputDecoration(labelText: 'Location'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price per Night'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3, validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 20),
              const Text('Amenities'),
              Wrap(
                children: _amenities.map((a) => FilterChip(
                  label: Text(a),
                  selected: _selectedAmenities.contains(a),
                  onSelected: (s) => setState(() { s ? _selectedAmenities.add(a) : _selectedAmenities.remove(a); }),
                )).toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveProperty,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Save Property'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}