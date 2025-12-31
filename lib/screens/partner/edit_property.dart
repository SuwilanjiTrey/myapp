import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';
import 'package:myapp/screens/partner/property_list.dart';

class EditPropertyScreen extends StatefulWidget {
  final String token;
  final Property property;
  const EditPropertyScreen({super.key, required this.token, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  bool _isLoading = false;
  final List<String> _amenities = ['WiFi', 'Breakfast', 'Pool', 'Gym', 'Spa', 'Parking'];
  late Set<String> _selectedAmenities;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.property.name);
    _locationController = TextEditingController(text: widget.property.location);
    _priceController = TextEditingController(text: widget.property.price.toString());
    _descriptionController = TextEditingController(text: widget.property.description);
    _selectedAmenities = Set.from(widget.property.amenities);
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await Properties.updateProperty(widget.token, widget.property.id, {
        'name': _nameController.text,
        'location': _locationController.text,
        'price': double.parse(_priceController.text),
        'description': _descriptionController.text,
        'amenities': _selectedAmenities.toList(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property Updated!'), backgroundColor: Colors.green));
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
      appBar: AppBar(title: const Text('Edit Property')),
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
                child: _isLoading ? const CircularProgressIndicator() : const Text('Update Property'),
              ),
              
            ],
          ),
        ),
      ),
    );
  }
}