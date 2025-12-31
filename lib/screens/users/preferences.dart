// lib/screens/preferences.dart

import 'package:flutter/material.dart';
import 'package:myapp/services/mock_api.dart';


class PreferencesScreen extends StatefulWidget {
  final String token;
  const PreferencesScreen({super.key, required this.token});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  
  // Preference state variables
  late RangeValues _priceRange;
  late String _travelStyle;
  final List<String> _amenities = ['WiFi', 'Breakfast', 'Pool', 'Gym', 'Spa', 'Parking'];
  late Set<String> _selectedAmenities;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final user = await MockApi.fetchUserProfile(widget.token);
      final prefs = user.preferences;
      setState(() {
        _priceRange = RangeValues(
          (prefs['priceRange']?[0] ?? 0).toDouble(),
          (prefs['priceRange']?[1] ?? 500).toDouble(),
        );
        _travelStyle = prefs['travelStyle'] ?? 'Leisure';
        _selectedAmenities = Set<String>.from(prefs['amenities'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _savePreferences() async {
    setState(() { _isSaving = true; });
    try {
      await MockApi.updatePreferences(widget.token, {
        'priceRange': [_priceRange.start.round(), _priceRange.end.round()],
        'travelStyle': _travelStyle,
        'amenities': _selectedAmenities.toList(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences saved!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() { _isSaving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Preferences'),
        backgroundColor: const Color(0xFF1A7B7E),
        actions: [TextButton(onPressed: _isSaving ? null : _savePreferences, child: const Text('Save', style: TextStyle(color: Colors.white)))],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF1A7B7E), Color(0xFF7BC5C3)]),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Price Range per Night'),
              _buildPriceRangeSlider(),
              const SizedBox(height: 24),
              _buildSectionTitle('Travel Style'),
              _buildTravelStyleChips(),
              const SizedBox(height: 24),
              _buildSectionTitle('Preferred Amenities'),
              _buildAmenityChips(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildPriceRangeSlider() {
    return Column(
      children: [
        RangeSlider(
          values: _priceRange,
          min: 0,
          max: 500,
          divisions: 50,
          activeColor: Colors.white,
          inactiveColor: Colors.white.withOpacity(0.3),
          labels: RangeLabels('\$${_priceRange.start.round()}', '\$${_priceRange.end.round()}'),
          onChanged: (RangeValues values) { setState(() { _priceRange = values; }); },
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('\$0', style: TextStyle(color: Colors.white.withOpacity(0.7))),
          Text('\$500+', style: TextStyle(color: Colors.white.withOpacity(0.7))),
        ]),
      ],
    );
  }

  Widget _buildTravelStyleChips() {
    final styles = ['Leisure', 'Business', 'Adventure', 'Family'];
    return Wrap(
      spacing: 8.0,
      children: styles.map((style) {
        return ChoiceChip(
          label: Text(style),
          selected: _travelStyle == style,
          onSelected: (isSelected) { setState(() { _travelStyle = style; }); },
          selectedColor: Colors.white,
          labelStyle: TextStyle(color: _travelStyle == style ? const Color(0xFF1A7B7E) : Colors.white),
          backgroundColor: Colors.white.withOpacity(0.3),
        );
      }).toList(),
    );
  }

  Widget _buildAmenityChips() {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: _amenities.map((amenity) {
        return FilterChip(
          label: Text(amenity),
          selected: _selectedAmenities.contains(amenity),
          onSelected: (isSelected) {
            setState(() {
              if (isSelected) {
                _selectedAmenities.add(amenity);
              } else {
                _selectedAmenities.remove(amenity);
              }
            });
          },
          selectedColor: Colors.white,
          labelStyle: TextStyle(color: _selectedAmenities.contains(amenity) ? const Color(0xFF1A7B7E) : Colors.white),
          backgroundColor: Colors.white.withOpacity(0.3),
          checkmarkColor: const Color(0xFF1A7B7E),
        );
      }).toList(),
    );
  }
}