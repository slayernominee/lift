import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lift/models/exercise.dart';
import 'package:lift/models/log.dart';
import 'package:lift/models/workout.dart';
import 'package:lift/providers/workout_provider.dart';
import 'package:lift/screens/workout_detail_screen.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

class MockWorkoutProvider extends Mock implements WorkoutProvider {
  MockWorkoutProvider(this.exercisesById);

  final Map<String, Exercise> exercisesById;

  @override
  Exercise? getExerciseById(String id) => exercisesById[id];

  @override
  ExerciseLog? getLog(String exerciseId, String workoutId, DateTime date) =>
      null;

  @override
  void reorderWorkoutExercise(Workout workout, int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = workout.exercises.removeAt(oldIndex);
    workout.exercises.insert(newIndex, item);
  }
}

void main() {
  testWidgets('exercises can be reordered immediately without a long press', (
    tester,
  ) async {
    final exercises = {
      'push-ups': Exercise.create(name: 'Push-ups'),
      'squats': Exercise.create(name: 'Squats'),
    };
    final workout = Workout(
      id: 'workout',
      name: 'Full Body',
      exercises: [
        WorkoutExercise(id: 'push-ups-item', exerciseId: 'push-ups'),
        WorkoutExercise(id: 'squats-item', exerciseId: 'squats'),
      ],
    );
    final provider = MockWorkoutProvider(exercises);

    await tester.pumpWidget(
      ChangeNotifierProvider<WorkoutProvider>.value(
        value: provider,
        child: MaterialApp(home: WorkoutDetailScreen(workout: workout)),
      ),
    );

    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pumpAndSettle();

    expect(find.byType(ReorderableDragStartListener), findsNWidgets(2));
    expect(find.byType(ReorderableDelayedDragStartListener), findsNothing);

    await tester.drag(find.text('Squats'), const Offset(0, -80));
    await tester.pumpAndSettle();

    expect(workout.exercises.map((exercise) => exercise.exerciseId), [
      'squats',
      'push-ups',
    ]);
  });
}
