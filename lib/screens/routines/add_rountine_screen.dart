import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/routine_provider.dart';
import '../../models/routine_model.dart';
import '../../theme.dart';

class AddRoutineScreen extends StatefulWidget {
  const AddRoutineScreen({super.key});

  @override
  State<AddRoutineScreen> createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends State<AddRoutineScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  RoutineType _selectedType = RoutineType.medicine;
  String?
      _assignedUserId; // Null means unassigned, but for MVP must assign? "Assign routine to a specific user"

  @override
  Widget build(BuildContext context) {
    final group = context.watch<GroupProvider>().selectedGroup;
    if (group == null)
      return const Scaffold(body: Center(child: Text('No group')));

    return Scaffold(
      appBar: AppBar(title: const Text('Add Routine')),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Routine Title',
                  hintText: 'e.g. Morning Meds',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RoutineType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  prefixIcon: Icon(Icons.category),
                ),
                items: RoutineType.values
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.name.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _assignedUserId,
                decoration: const InputDecoration(
                  labelText: 'Assign To',
                  prefixIcon: Icon(Icons.person),
                ),
                items: group.members.keys.map((uid) {
                  // In real app, map UID to Name
                  return DropdownMenuItem(
                    value: uid,
                    child: Text('User ${uid.substring(0, 5)}...'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _assignedUserId = v),
                validator: (v) => v == null ? 'Please assign a user' : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: _selectedTime);
                  if (t != null) setState(() => _selectedTime = t);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Time',
                    prefixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(_selectedTime.format(context)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    try {
                      final timeStr =
                          '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
                      final routine = RoutineModel(
                        id: DateTime.now()
                            .millisecondsSinceEpoch
                            .toString(), // Simple ID
                        groupId: group.id,
                        title: _titleController.text.trim(),
                        type: _selectedType,
                        assignedUserId: _assignedUserId!,
                        time: timeStr,
                        gracePeriodMinutes: 60, // Default 1 hr
                        notes: _notesController.text.trim(),
                        isActive: true,
                        createdAt: DateTime.now(),
                      );

                      await context.read<RoutineProvider>().addRoutine(routine);
                      if (mounted) context.pop();
                    } catch (e) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
                },
                child: const Text('Create Routine'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
