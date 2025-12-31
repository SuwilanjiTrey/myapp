// lib/screens/users/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:myapp/services/mock_api.dart';
import 'package:myapp/screens/users/edit_profile.dart';
import 'package:myapp/screens/users/preferences.dart';
import 'package:myapp/screens/users/favorites.dart';
import 'package:myapp/screens/auth/login.dart';
import 'package:myapp/widgets/theme_manager.dart';

class ProfileScreen extends StatefulWidget {
  final String token;
  const ProfileScreen({super.key, required this.token});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  
  bool _notifications = true;
  late Future<User> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = MockApi.fetchUserProfile(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
   
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(),
              _buildQuickActions(),
              _buildSection('Account', [
                _buildMenuItem(Icons.person_outline, 'Edit Profile', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditProfileScreen(token: widget.token)),
                  );
                }),
                _buildMenuItem(Icons.history, 'Booking History', () {}),
                _buildMenuItem(Icons.favorite_border, 'Saved Properties', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FavoritesScreen(token: widget.token)),
                  );
                }),
                _buildMenuItem(Icons.payment, 'Payment Methods', () {}),
              ]),
              _buildSection('Preferences', [
                _buildMenuItem(Icons.tune, 'Travel Preferences', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PreferencesScreen(token: widget.token)),
                  );
                }),
                /*_buildSwitchItem(  //bug to fix:: theme doesnt update the  overall pages and has some white patches that are not UI friendly
                //to be fixed in next patch DO NOT DELETE
                  Icons.dark_mode, 
                  'Dark Mode', 
                  isDarkMode, // Use the theme's brightness
                  (v) {
                    // Call the toggleTheme method from the ThemeManager
                    ThemeManager.of(context)?.toggleTheme();
                  }
                ),*/
                _buildSwitchItem(Icons.notifications, 'Notifications', _notifications, (v) {
                  setState(() => _notifications = v);
                }),
              ]),
              _buildSection('Support', [
                _buildMenuItem(Icons.help_outline, 'Help Center', () {}),
                _buildMenuItem(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
                _buildMenuItem(Icons.description_outlined, 'Terms of Service', () {}),
              ]),
              _buildLogoutButton(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FutureBuilder<User>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: const Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Center(child: Text('Error: ${snapshot.error}')),
          );
        } else if (!snapshot.hasData) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: const Center(child: Text('User data not found')),
          );
        }

        final user = snapshot.data!;
        return Container(
          padding: const EdgeInsets.all(24),
          color: Colors.white,
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A7B7E), Color(0xFF7BC5C3)],
                      ),
                    ),
                    child: user.profileImageUrl != null
                        ? ClipOval(
                            child: Image.network(
                              user.profileImageUrl!,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.person, size: 50, color: Colors.white);
                              },
                            ),
                          )
                        : const Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A7B7E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                user.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              if (user.location != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(user.location!, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildQuickAction(Icons.confirmation_number, 'Active\nBookings', '3'),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildQuickAction(Icons.reviews, 'Reviews', '12'),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildQuickAction(Icons.card_giftcard, 'Rewards', '150'),
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF1A7B7E), size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(children: items),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A7B7E).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF1A7B7E)),
      ),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSwitchItem(IconData icon, String title, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A7B7E).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF1A7B7E)),
      ),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: const Color(0xFF1A7B7E),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Logout'),
              content: const Text('Are you sure you want to logout?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // Close the dialog
                    Navigator.pop(context);
                    
                    // Call logout function from MockApi
                    MockApi.logout(widget.token);
                    
                    // Navigate to login screen and clear all previous routes
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (Route<dynamic> route) => false,
                    );
                  },
                  child: const Text('Logout', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: Colors.red),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}