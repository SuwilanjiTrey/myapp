// lib/services/mock_api.dart

import 'dart:math';

// Hotel Model
class Hotel {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final double rating;
  final String location;
  final List<String> amenities;

  Hotel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.location,
    required this.amenities,
  });
}

// Enhanced User Model
class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? profileImageUrl;
  final String? bio;
  final String? location;
  final Map<String, dynamic> preferences;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImageUrl,
    this.bio,
    this.location,
    this.preferences = const {},
  });
}

class AnalyticsData {
  final int totalUsers;
  final int totalProperties;
  final int totalBookings;
  final double totalRevenue;
  final List<Map<String, dynamic>> monthlyBookings; // For line chart
  final Map<String, int> propertyTypeCounts; // For pie chart
  final List<Map<String, dynamic>> topPerformingProperties; // For bar chart

  AnalyticsData({
    required this.totalUsers,
    required this.totalProperties,
    required this.totalBookings,
    required this.totalRevenue,
    required this.monthlyBookings,
    required this.propertyTypeCounts,
    required this.topPerformingProperties,
  });
}

class MockApi {
  static User? _currentUser; // Store the current user for this session

  // --- Mock Database ---
  static final List<User> _users = [
    User(
      id: '1',
      name: 'John Doe',
      email: 'user@example.com',
      role: 'user',
      bio: 'Love to travel and explore new places.',
      location: 'New York, USA',
      preferences: {
        'priceRange': [100, 300],
        'amenities': ['WiFi', 'Breakfast', 'Pool'],
        'travelStyle': 'Leisure',
      },
    ),
    User(
      id: '2',
      name: 'Hotel Manager',
      email: 'partner@example.com',
      role: 'partner',
    ),
      User(
      id: '3',
      name: 'Taizya',
      email: 'taizya@gmail.com',
      role: 'user',
      bio: 'Love to travel and explore new places.',
      location: 'Lusaka, Zambia',
      preferences: {
        'priceRange': [100, 300],
        'amenities': ['WiFi', 'Breakfast', 'Pool'],
        'travelStyle': 'Leisure',
      },
    ),
    User(
      id: '4',
      name: 'App Admin',
      email: 'admin@example.com',
      role: 'admin',
    ),
  ];



/// Fetches all users in the system. Admin only.
static Future<List<User>> getAllUsers(String token) async {
  await Future.delayed(const Duration(seconds: 1));
  final user = _tokens[token];
  if (user == null || user.role != 'admin') {
    throw Exception('Admin access required.');
  }
  return List.from(_users);
}   


static List<User> get users => _users;  //public getter for users






static final List<Hotel> _hotels = [
  Hotel(
    id: 'h1',
    name: 'Grand Plaza',
    imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 250.0,
    rating: 4.5,
    location: 'Paris, France',
    amenities: ['WiFi', 'Pool', 'Spa'],
  ),
  Hotel(
    id: 'h2',
    name: 'Seaside Resort',
    imageUrl: 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 180.0,
    rating: 4.2,
    location: 'Maldives',
    amenities: ['WiFi', 'Beach Access', 'Breakfast'],
  ),
  Hotel(
    id: 'h3',
    name: 'Mountain Retreat',
    imageUrl: 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 120.0,
    rating: 4.8,
    location: 'Swiss Alps',
    amenities: ['WiFi', 'Hiking', 'Fireplace'],
  ),
  Hotel(
    id: 'h4',
    name: 'Business Inn',
    imageUrl: 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 90.0,
    rating: 3.9,
    location: 'London, UK',
    amenities: ['WiFi', 'Gym', 'Business Center'],
  ),
  Hotel(
    id: 'h5',
    name: 'Adventure Lodge',
    imageUrl: 'https://images.unsplash.com/photo-1611892440504-42a792e24d2d?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1170&q=80',
    price: 150.0,
    rating: 4.6,
    location: 'Costa Rica',
    amenities: ['WiFi', 'Tours', 'Breakfast'],
  ),
];

  static List<Hotel> get hotels => _hotels; 
  static final Map<String, User> _tokens = {};
  static Map<String, User> get tokens => _tokens; // Add this public getter

  /// Simulates a login request.
  static Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2));
    final user = _users.firstWhere(
      (u) => u.email == email,
      orElse: () => throw Exception('User not found. Please check your email.'),
    );
    if (password.isEmpty) {
      throw Exception('Invalid password. Please try again.');
    }
    final token = 'token-${Random().nextInt(10000)}';
    _tokens[token] = user;
    _currentUser = user; // Set current user
    return {'success': true, 'user': user, 'token': token};
  }
  // lib/services/mock_api.dart

// Add this function to your MockApi class
  static void logout(String token) {
    _tokens.remove(token);
    _currentUser = null;
  }

  /// Simulates fetching a user profile.
  static Future<User> fetchUserProfile(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_tokens.containsKey(token)) {
      _currentUser = _tokens[token];
      return _tokens[token]!;
    } else {
      throw Exception('Invalid session. Please log in again.');
    }
  }

  /// Simulates updating a user profile.
  static Future<User> updateProfile(String token, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_tokens.containsKey(token)) {
      final user = _tokens[token]!;
      // In a real app, you'd update the user in the database
      final updatedUser = User(
        id: user.id,
        name: data['name'] ?? user.name,
        email: user.email,
        role: user.role,
        bio: data['bio'] ?? user.bio,
        location: data['location'] ?? user.location,
        profileImageUrl: data['profileImageUrl'] ?? user.profileImageUrl,
        preferences: user.preferences,
      );
      _tokens[token] = updatedUser;
      _currentUser = updatedUser;
      return updatedUser;
    } else {
      throw Exception('Invalid session.');
    }
  }

  /// Simulates updating user preferences.
  static Future<User> updatePreferences(String token, Map<String, dynamic> preferences) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_tokens.containsKey(token)) {
      final user = _tokens[token]!;
      final updatedUser = User(
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        bio: user.bio,
        location: user.location,
        profileImageUrl: user.profileImageUrl,
        preferences: preferences,
      );
      _tokens[token] = updatedUser;
      _currentUser = updatedUser;
      return updatedUser;
    } else {
      throw Exception('Invalid session.');
    }
  }

  /// Simulates fetching user's favorite hotels.
  static Future<List<Hotel>> getFavorites(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_tokens.containsKey(token)) {
      // Mock favorites: let's say the user likes the first two hotels
      return [_hotels[0], _hotels[2]];
    } else {
      throw Exception('Invalid session.');
    }
  }

  /// Simulates fetching personalized recommendations.
  static Future<List<Hotel>> getRecommendations(String token) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_tokens.containsKey(token) && _currentUser != null) {
      // Mock recommendation logic: filter by price range
      final prefs = _currentUser!.preferences;
      final minPrice = prefs['priceRange']?[0] ?? 0;
      final maxPrice = prefs['priceRange']?[1] ?? 9999;
      
      return _hotels.where((hotel) => hotel.price >= minPrice && hotel.price <= maxPrice).toList();
    } else {
      throw Exception('Invalid session.');
    }
  }
}