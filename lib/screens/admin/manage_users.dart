// lib/screens/admin/manage_users.dart
import 'package:flutter/material.dart';
import 'package:myapp/services/mock_api.dart';

class ManageUsersScreen extends StatelessWidget {
  final String token;
  const ManageUsersScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage All Users'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<List<User>>(
        future: MockApi.getAllUsers(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No users found.'));
          } else {
            final users = snapshot.data!;
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  leading: Icon(_getRoleIcon(user.role), color: _getRoleColor(user.role)),
                  title: Text(user.name),
                  subtitle: Text('${user.email}\nRole: ${user.role}'),
                  isThreeLine: true,
                  trailing: Chip(label: Text(user.role.toUpperCase())),
                );
              },
            );
          }
        },
      ),
    );
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'partner':
        return Icons.business;
      default:
        return Icons.person;
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.purple;
      case 'partner':
        return Colors.orange;
      default:
        return const Color(0xFF1A7B7E);
    }
  }
}