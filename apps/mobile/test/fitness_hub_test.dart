import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/providers/auth_provider.dart';
import 'package:mobile/features/fitness/providers/fitness_provider.dart';
import 'package:mobile/features/fitness/screens/fitness_hub_screen.dart';
import 'package:mobile/features/fitness/widgets/activity_ring_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('Sensor incremental step counting works for guest and isolates across accounts', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(fitnessProvider, (prev, next) {});

    // 1. Guest mode: first hardware reading sets baseline (0), second adds delta (+45)
    final guestNotifier = container.read(fitnessProvider.notifier);
    await guestNotifier.debugProcessHardwareSteps(1000);
    expect(container.read(fitnessProvider).steps, 0);

    await guestNotifier.debugProcessHardwareSteps(1045);
    expect(container.read(fitnessProvider).steps, 45);
    expect(container.read(fitnessProvider).sensorSteps, 45);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('pedometer_guest_steps'), 45);

    // 2. Sign in as Account A -> FitnessNotifier rebuilds with Account A scope
    container.read(authProvider.notifier).setAuth({'_id': 'user_a', 'name': 'Alice'}, 'tok_a');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final acctANotifier = container.read(fitnessProvider.notifier);
    await acctANotifier.debugProcessHardwareSteps(2000);
    await acctANotifier.debugProcessHardwareSteps(2120);
    expect(container.read(fitnessProvider).steps, 120);

    // 3. Logout -> clears guest steps & resets FitnessState to 0
    await container.read(authProvider.notifier).logout();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(fitnessProvider).steps, 0);
    expect(prefs.getInt('pedometer_guest_steps'), isNull);

    // 4. Sign in as Account B -> 0 steps (no leakage from Account A!)
    container.read(authProvider.notifier).setAuth({'_id': 'user_b', 'name': 'Bob'}, 'tok_b');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(fitnessProvider).steps, 0);
  });
}
