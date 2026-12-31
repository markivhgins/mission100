import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/fitness/providers/fitness_provider.dart';
import 'package:mobile/features/fitness/screens/fitness_hub_screen.dart';
import 'package:mobile/features/fitness/widgets/activity_ring_painter.dart';

class _TestFitnessNotifier extends FitnessNotifier {
  @override
  FitnessState build() {
    return const FitnessState(
      isLoading: false,
      steps: 5420,
      sensorSteps: 4420,
      manualSteps: 1000,
      distanceKm: 4.12,
      caloriesEstimated: 217,
      activeMinutes: 38,
      stepGoal: 8000,
      distanceGoalKm: 6.0,
      activeMinutesGoal: 45,
      currentStreak: 4,
      longestStreak: 7,
      goalHitDays: 12,
      sensorAvailable: true,
      sensorStatusLabel: 'Phone Step Sensor Active',
    );
  }
}

void main() {
  testWidgets('ConcentricActivityRings renders step count and goal percentage', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: ConcentricActivityRings(
              stepsProgress: 0.5,
              activeMinutesProgress: 0.4,
              distanceProgress: 0.6,
              steps: 4000,
              stepGoal: 8000,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4,000'), findsOneWidget);
    expect(find.text('of 8,000 steps'), findsOneWidget);
    expect(find.text('50% Goal'), findsOneWidget);
  });

  testWidgets('FitnessHubScreen renders tabs, header, and activity ring cleanly', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fitnessProvider.overrideWith(_TestFitnessNotifier.new),
        ],
        child: const MaterialApp(
          home: FitnessHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily Fitness & Activity'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Track & Log'), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    expect(find.text('Challenges'), findsOneWidget);
    expect(find.text('5,420'), findsOneWidget);
    expect(find.text('Global Steps Leaderboard'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Walking Streaks & Milestones'), findsOneWidget);
  });
}
