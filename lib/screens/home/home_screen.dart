import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/routine_provider.dart';
import '../../widgets/routine_card.dart';
import '../../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String>? _lastGroupIds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.watch<AuthProvider>().userModel;
    if (user != null) {
      if (!listEquals(_lastGroupIds, user.groupIds)) {
        _lastGroupIds = List.from(user.groupIds);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<GroupProvider>().listenToGroups(user.groupIds);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final routineProvider = context.watch<RoutineProvider>();
    final authProvider = context.watch<AuthProvider>();

    final group = groupProvider.selectedGroup;

    if (groupProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (group == null) {
      // No group selected or joined
      return Scaffold(
        appBar: AppBar(title: const Text('RozCare')),
        body: Center(
          child: Padding(
            padding: AppSpacing.paddingLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.family_restroom,
                    size: 80, color: AppColors.primary),
                const SizedBox(height: 24),
                Text(
                  'Welcome to RozCare',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Create or join a family group to start tracking routines together.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                ElevatedButton(
                  onPressed: () => context.push('/create-group'),
                  child: const Text('Create New Group'),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => context.push('/join-group'),
                  child: const Text('Join Existing Group'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // If group exists, listen to routines
    // Note: This might re-trigger on builds, better in a useEffect or didChangeDependencies equivalent
    // but for MVP simpler is okay, just guard it.
    // Actually, best place is when group changes in Provider.
    // I'll manually trigger it here if list is empty or groupId changed logic.
    // Simpler: Just call it every build? No, infinite loop.
    // I will use a StreamBuilder or just rely on the Provider to update if I trigger it once.
    // I'll add a trigger in GroupProvider listener logic or here with a check.

    // Hack for MVP: Check if routines are for current group.
    if (routineProvider.routines.isEmpty ||
        (routineProvider.routines.isNotEmpty &&
            routineProvider.routines.first.groupId != group.id)) {
      // Trigger fetch
      Future.microtask(
          () => context.read<RoutineProvider>().listenToRoutines(group.id));
    }

    final routines = routineProvider.routines;

    // Sort routines by time
    routines.sort((a, b) => a.time.compareTo(b.time));

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/group-settings'),
          ),
        ],
      ),
      floatingActionButton: group.isAdmin(authProvider.userModel?.uid ?? '')
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/add-routine'),
              label: const Text('Add Routine'),
              icon: const Icon(Icons.add),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: routines.isEmpty
          ? Center(
              child: Text(
                'No routines yet.\nAdmins can add routines.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: AppSpacing.paddingMd,
              itemCount: routines.length,
              itemBuilder: (context, index) {
                final routine = routines[index];
                final status = routineProvider.getRoutineStatus(routine.id);

                return RoutineCard(
                  routine: routine,
                  status: status,
                  onTap: () => context.push('/routine/${routine.id}'),
                );
              },
            ),
    );
  }
}
