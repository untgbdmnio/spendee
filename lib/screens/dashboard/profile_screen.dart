import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=spendee'), // Placeholder
            ),
            const SizedBox(height: 16),
            Text(
              'John Doe',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              'john.doe@example.com',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            _buildProfileOption(context, Icons.person_outline, 'Personal Information'),
            _buildProfileOption(context, Icons.notifications_none_rounded, 'Notifications'),
            _buildProfileOption(context, Icons.security_rounded, 'Security'),
            _buildProfileOption(context, Icons.help_outline_rounded, 'Help & Support'),
            const SizedBox(height: 32),
            _buildProfileOption(context, Icons.logout_rounded, 'Logout', isDestructive: true),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, {bool isDestructive = false}) {
    final color = isDestructive ? Colors.red : Theme.of(context).colorScheme.onSurface;
    
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w500),
      ),
      trailing: isDestructive ? null : const Icon(Icons.chevron_right_rounded),
      onTap: () {
        if (isDestructive) {
          context.go('/login');
        }
      },
    );
  }
}
