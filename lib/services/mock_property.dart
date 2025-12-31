import 'dart:math';
import 'package:myapp/services/mock_api.dart';
import 'package:intl/intl.dart'; 



class Property {
  final String id;
  final String partnerId;
  final String name;
  final String location;
  final String imageUrl;
  final double price;
  final List<String> amenities;
  final String description;

  Property({
    required this.id,
    required this.partnerId,
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.price,
    required this.amenities,
    required this.description,
  });
}

class Booking {
  final String id;
  final String propertyId;
  final String propertyName;
  final String guestName;
  final DateTime checkIn;
  final DateTime checkOut;
  final String status; // 'confirmed', 'checked_in', 'cancelled'
  final double totalPrice;

  Booking({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    required this.guestName,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.totalPrice,
  });
}

class Revenue {
  final double totalRevenue;
  final double thisMonthRevenue;
  final DateTime lastPayoutDate;

  Revenue({
    required this.totalRevenue,
    required this.thisMonthRevenue,
    required this.lastPayoutDate,
  });
}

class PayoutSettings {
  final String bankName;
  final String accountHolderName;
  final String accountNumber;

  PayoutSettings({
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
  });
}

class Properties {

  


static final List<Property> _properties = [
  Property(
    id: 'p1',
    partnerId: '2', // Corresponds to partner@example.com
    name: 'Seaside Resort',
    location: 'Maldives',
    imageUrl: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 450.0,
    amenities: ['WiFi', 'Pool', 'Breakfast', 'Spa'],
    description: 'A beautiful resort by the sea with stunning views.',
  ),
  Property(
    id: 'p2',
    partnerId: '2',
    name: 'Mountain View Lodge',
    location: 'Swiss Alps',
    imageUrl: 'https://images.unsplash.com/photo-1589391886645-d51941baf7fb?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 320.0,
    amenities: ['WiFi', 'Fireplace', 'Hiking'],
    description: 'Cozy lodge perfect for a mountain getaway.',
  ),
];

  static final List<Booking> _bookings = [
    Booking(
      id: 'b1',
      propertyId: 'p1',
      propertyName: 'Seaside Resort',
      guestName: 'Alice Johnson',
      checkIn: DateTime.now().add(const Duration(days: 5)),
      checkOut: DateTime.now().add(const Duration(days: 10)),
      status: 'confirmed',
      totalPrice: 2250.0,
    ),
    Booking(
      id: 'b2',
      propertyId: 'p2',
      propertyName: 'Mountain View Lodge',
      guestName: 'Bob Williams',
      checkIn: DateTime.now().subtract(const Duration(days: 2)),
      checkOut: DateTime.now().add(const Duration(days: 3)),
      status: 'checked_in',
      totalPrice: 1600.0,
    ),
  ];

  static PayoutSettings _payoutSettings = PayoutSettings(
    bankName: 'First National Bank',
    accountHolderName: 'Hotel Manager',
    accountNumber: '**** **** **** 1234',
  );

  // --- Add these new methods to your MockApi class ---

  static Future<List<Property>> getPartnerProperties(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');
    return _properties.where((p) => p.partnerId == user.id).toList();
  }

  static Future<Property> addProperty(
    String token,
    Map<String, dynamic> propertyData,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');

    final newProperty = Property(
      id: 'p${Random().nextInt(1000)}',
      partnerId: user.id,
      name: propertyData['name'],
      location: propertyData['location'],
      imageUrl:
          propertyData['imageUrl'] ?? 'https://via.placeholder.com/300x200',
      price: propertyData['price'],
      amenities: propertyData['amenities'],
      description: propertyData['description'],
    );
    _properties.add(newProperty);
    return newProperty;
  }

  static Future<Property> updateProperty(
    String token,
    String propertyId,
    Map<String, dynamic> propertyData,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');

    final index = _properties.indexWhere((p) => p.id == propertyId);
    if (index == -1) throw Exception('Property not found.');

    _properties[index] = Property(
      id: propertyId,
      partnerId: user.id,
      name: propertyData['name'],
      location: propertyData['location'],
      imageUrl:
          propertyData['imageUrl'] ?? 'https://via.placeholder.com/300x200',
      price: propertyData['price'],
      amenities: propertyData['amenities'],
      description: propertyData['description'],
    );
    return _properties[index];
  }

  static Future<List<Booking>> getPartnerBookings(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');

    final partnerPropertyIds = _properties
        .where((p) => p.partnerId == user.id)
        .map((p) => p.id)
        .toSet();
    return _bookings
        .where((b) => partnerPropertyIds.contains(b.propertyId))
        .toList();
  }

  static Future<Revenue> getPartnerRevenue(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');

    // Mock calculation
    final partnerBookings = await getPartnerBookings(token);
    final totalRevenue = partnerBookings.fold(
      0.0,
      (sum, b) => sum + b.totalPrice,
    );

    return Revenue(
      totalRevenue: totalRevenue,
      thisMonthRevenue: 1250.50, // Mock value
      lastPayoutDate: DateTime.now().subtract(const Duration(days: 15)),
    );
  }

  static Future<PayoutSettings> getPayoutSettings(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');
    return _payoutSettings;
  }

  static Future<void> updatePayoutSettings(
    String token,
    PayoutSettings settings,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = MockApi.tokens[token]; 
    if (user == null) throw Exception('Invalid session.');
    _payoutSettings = settings;
  }

/// Fetches all properties in the system. Admin only.
static Future<List<Property>> getAllProperties(String token) async {
  await Future.delayed(const Duration(seconds: 1));
  final user = MockApi.tokens[token];
  if (user == null || user.role != 'admin') {
    throw Exception('Admin access required.');
  }
  return List.from(_properties);
}

/// Fetches analytics data for the dashboard. Admin only.
static Future<AnalyticsData> getAnalyticsData(String token) async {
  await Future.delayed(const Duration(seconds: 1));
  final user = MockApi.tokens[token];
  if (user == null || user.role != 'admin') {
    throw Exception('Admin access required.');
  }

  // --- Generate Fake Analytics Data ---
  final now = DateTime.now();
  final monthlyData = <Map<String, dynamic>>[];
  for (int i = 5; i >= 0; i--) {
    final month = DateTime(now.year, now.month - i, 1);
    monthlyData.add({
      'month': DateFormat('MMM').format(month),
      'bookings': 20 + Random().nextInt(50),
    });
  }

  return AnalyticsData(
    totalUsers: MockApi.users.length, // USE THE NEW GETTER HERE
    totalProperties: _properties.length,
    totalBookings: _bookings.length,
    totalRevenue: _bookings.fold(0.0, (sum, b) => sum + b.totalPrice),
    monthlyBookings: monthlyData,
    propertyTypeCounts: {
      'Resort': 5,
      'Hotel': 12,
      'Lodge': 3,
      'Villa': 8,
    },
    topPerformingProperties: [
      {'name': 'Grand Plaza', 'revenue': 15000.0},
      {'name': 'Seaside Resort', 'revenue': 12500.0},
      {'name': 'Mountain Retreat', 'revenue': 9800.0},
    ],
  );
}
}

