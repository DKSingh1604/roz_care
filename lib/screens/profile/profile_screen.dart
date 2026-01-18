import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userModel;
    final group = context.watch<GroupProvider>().selectedGroup;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryContainer,
              child: Text(
                user.name.substring(0, 1).toUpperCase(),
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(color: AppColors.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              user.email,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            _buildSection(context, 'Account Info', [
              _buildTile(context, 'Timezone', user.timezone, Icons.schedule),
              _buildTile(
                  context,
                  'Member Since',
                  "${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}",
                  Icons.calendar_today),
            ]),
            const SizedBox(height: 24),
            if (group != null)
              _buildSection(context, 'Current Group', [
                _buildTile(context, 'Group Name', group.name, Icons.group),
                _buildTile(
                    context,
                    'Role',
                    group.isAdmin(user.uid) ? 'Admin' : 'Member',
                    Icons.security),
                ListTile(
                  leading:
                      const Icon(Icons.settings, color: AppColors.secondary),
                  title: const Text('Group Settings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/group-settings'),
                ),
              ]),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                await context.read<AuthProvider>().signOut();
                // Router handles redirect
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign Out'),
            ),
            const SizedBox(height: 16),
            Text(
              'Version 1.0.0',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildTile(
      BuildContext context, String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
