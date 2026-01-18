import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../theme.dart';

class GroupSettingsScreen extends StatelessWidget {
  const GroupSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final group = groupProvider.selectedGroup;

    if (group == null) {
      return const Scaffold(body: Center(child: Text('No group selected')));
    }

    return Scaffold(
      appBar: AppBar(title: Text('${group.name} Settings')),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: AppSpacing.paddingMd,
                child: Column(
                  children: [
                    Text('Invite Members',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Share this Group ID with your family:',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: group.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Group ID copied to clipboard')),
                        );
                      },
                      child: Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              group.id,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                    letterSpacing: 2,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.copy, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Members', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: group.members.length,
              itemBuilder: (context, index) {
                final uid = group.members.keys.elementAt(index);
                final role = group.members.values.elementAt(index);
                // In a real app, we'd fetch user details for each UID to show names.
                // For MVP, we might show just UID or fetch via FutureBuilder.
                // Or better, GroupProvider could fetch member details.
                // I'll just show "Member (UID...)" for now or handle it simpler.

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Text(uid.substring(0, 1).toUpperCase()),
                    ),
                    title: Text('User $uid'), // TODO: Resolve name
                    subtitle: Text(role.toUpperCase()),
                    trailing: role == 'admin'
                        ? const Icon(Icons.star, color: AppColors.tertiary)
                        : null,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
