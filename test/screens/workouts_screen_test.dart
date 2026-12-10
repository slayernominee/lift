import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lift/models/workout.dart';
import 'package:lift/providers/workout_provider.dart';
import 'package:lift/screens/workouts_screen.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

class MockWorkoutProvider extends Mock implements WorkoutProvider {
  MockWorkoutProvider(this.workouts);

  @override
  final List<Workout> workouts;

  List<String>? reorderedWorkoutIds;

  @override
  bool isWorkoutCompleted(String workoutId, DateTime date) => false;

  @override
  void setWorkoutOrder(List<String> order) {
    reorderedWorkoutIds = order;
  }
}

void main() {
  testWidgets('workouts can be reordered immediately without a long press', (
    tester,
  ) async {
    final workouts = [
      Workout(id: 'push', name: 'Push'),
      Workout(id: 'pull', name: 'Pull'),
    ];
    final provider = MockWorkoutProvider(workouts);

    await tester.pumpWidget(
      ChangeNotifierProvider<WorkoutProvider>.value(
        value: provider,
        child: const MaterialApp(home: WorkoutsScreen()),
      ),
    );

    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pumpAndSettle();

    expect(find.byType(ReorderableDragStartListener), findsNWidgets(2));
    expect(find.byType(ReorderableDelayedDragStartListener), findsNothing);

    await tester.drag(find.text('Pull'), const Offset(0, -80));
    await tester.pumpAndSettle();

    expect(provider.reorderedWorkoutIds, ['pull', 'push']);
  });
}
