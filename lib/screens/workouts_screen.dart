import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lift/providers/workout_provider.dart';
import 'package:lift/models/workout.dart';
import 'package:lift/screens/workout_detail_screen.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  bool _isReorderMode = false;

  void _showAddWorkoutDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Workout'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Workout Name (e.g. Leg Day)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final workout = Workout.create(name: controller.text);
                context.read<WorkoutProvider>().addWorkout(workout);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final provider = context.read<WorkoutProvider>();
    final workouts = List<Workout>.from(provider.workouts);
    final item = workouts.removeAt(oldIndex);
    workouts.insert(newIndex, item);

    final newOrder = workouts.map((w) => w.id).toList();
    provider.setWorkoutOrder(newOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            icon: Icon(_isReorderMode ? Icons.check : Icons.swap_vert),
            onPressed: () => setState(() => _isReorderMode = !_isReorderMode),
          ),
          if (!_isReorderMode)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddWorkoutDialog(context),
            ),
        ],
      ),
      body: Consumer<WorkoutProvider>(
        builder: (context, provider, child) {
          final workouts = provider.workouts;

          if (workouts.isEmpty) {
            return const Center(child: Text('No workouts yet. Create one!'));
          }

          if (_isReorderMode) {
            return ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              buildDefaultDragHandles: false,
              itemCount: workouts.length,
              onReorder: _onReorder,
              itemBuilder: (context, index) {
                final workout = workouts[index];
                final isCompleted = provider.isWorkoutCompleted(
                  workout.id,
                  DateTime.now(),
                );

                return ReorderableDragStartListener(
                  key: ValueKey(workout.id),
                  index: index,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Row(
                        children: [
                          Text(
                            workout.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (isCompleted) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text('${workout.exercises.length} exercises'),
                      trailing: const Icon(Icons.drag_handle),
                    ),
                  ),
                );
              },
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: workouts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final workout = workouts[index];
              final isCompleted = provider.isWorkoutCompleted(
                workout.id,
                DateTime.now(),
              );

              return Dismissible(
                key: Key(workout.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Workout'),
                      content: Text(
                        'Are you sure you want to delete "${workout.name}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) {
                  provider.deleteWorkout(workout.id);
                },
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Theme.of(context).dividerColor.withOpacity(0.1),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Row(
                      children: [
                        Text(
                          workout.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (isCompleted) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text('${workout.exercises.length} exercises'),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              WorkoutDetailScreen(workout: workout),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: _isReorderMode
          ? null
          : FloatingActionButton(
              heroTag: 'workouts_fab',
              onPressed: () => _showAddWorkoutDialog(context),
              child: const Icon(Icons.add),
            ),
    );
  }
}
