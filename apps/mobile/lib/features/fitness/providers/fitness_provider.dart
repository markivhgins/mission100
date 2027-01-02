import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';

class FitnessState {
  final bool isLoading;
  final bool isSyncing;
  final String? error;

  // Today's metrics
  final int steps;
  final int sensorSteps;
  final int manualSteps;
  final double distanceKm;
  final int caloriesEstimated;
  final int activeMinutes;
  final String source; // SENSOR, MANUAL, GOOGLE_FIT, etc.

  // Sensor hardware status
  final bool sensorAvailable;
  final String sensorStatusLabel; // e.g., "Phone Step Sensor Active" or "Manual Mode (Sensor Unavailable)"

  // Goals
  final int stepGoal;
  final double distanceGoalKm;
  final int activeMinutesGoal;

  // Streaks & Milestones
  final int currentStreak;
  final int longestStreak;
  final int goalHitDays;
  final List<Map<String, dynamic>> milestones;

  // History & Sessions
  final List<Map<String, dynamic>> weeklyHistory;
  final List<Map<String, dynamic>> monthlyHistory;
  final List<Map<String, dynamic>> todaySessions;

  // Challenges & Leaderboards
  final List<Map<String, dynamic>> challenges;
  final bool leaderboardOptIn;
  final String leaderboardAlias;
  final String leaderboardGroup;
  final int? myLeaderboardRank;
  final int myLeaderboardSteps;
  final int totalLeaderboardParticipants;
  final List<Map<String, dynamic>> leaderboardEntries;

  const FitnessState({
    this.isLoading = true,
    this.isSyncing = false,
    this.error,
    this.steps = 0,
    this.sensorSteps = 0,
    this.manualSteps = 0,
    this.distanceKm = 0.0,
    this.caloriesEstimated = 0,
    this.activeMinutes = 0,
    this.source = 'MANUAL',
    this.sensorAvailable = false,
    this.sensorStatusLabel = 'Checking step sensor...',
    this.stepGoal = 8000,
    this.distanceGoalKm = 6.0,
    this.activeMinutesGoal = 45,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.goalHitDays = 0,
    this.milestones = const [],
    this.weeklyHistory = const [],
    this.monthlyHistory = const [],
    this.todaySessions = const [],
    this.challenges = const [],
    this.leaderboardOptIn = true,
    this.leaderboardAlias = 'Walker',
    this.leaderboardGroup = 'Mission100 Walkers',
    this.myLeaderboardRank,
    this.myLeaderboardSteps = 0,
    this.totalLeaderboardParticipants = 0,
    this.leaderboardEntries = const [],
  });

  FitnessState copyWith({
    bool? isLoading,
    bool? isSyncing,
    String? error,
    int? steps,
    int? sensorSteps,
    int? manualSteps,
    double? distanceKm,
    int? caloriesEstimated,
    int? activeMinutes,
    String? source,
    bool? sensorAvailable,
    String? sensorStatusLabel,
    int? stepGoal,
    double? distanceGoalKm,
    int? activeMinutesGoal,
    int? currentStreak,
    int? longestStreak,
    int? goalHitDays,
    List<Map<String, dynamic>>? milestones,
    List<Map<String, dynamic>>? weeklyHistory,
    List<Map<String, dynamic>>? monthlyHistory,
    List<Map<String, dynamic>>? todaySessions,
    List<Map<String, dynamic>>? challenges,
    bool? leaderboardOptIn,
    String? leaderboardAlias,
    String? leaderboardGroup,
    int? myLeaderboardRank,
    int? myLeaderboardSteps,
    int? totalLeaderboardParticipants,
    List<Map<String, dynamic>>? leaderboardEntries,
  }) {
    return FitnessState(
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      error: error,
      steps: steps ?? this.steps,
      sensorSteps: sensorSteps ?? this.sensorSteps,
      manualSteps: manualSteps ?? this.manualSteps,
      distanceKm: distanceKm ?? this.distanceKm,
      caloriesEstimated: caloriesEstimated ?? this.caloriesEstimated,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      source: source ?? this.source,
      sensorAvailable: sensorAvailable ?? this.sensorAvailable,
      sensorStatusLabel: sensorStatusLabel ?? this.sensorStatusLabel,
      stepGoal: stepGoal ?? this.stepGoal,
      distanceGoalKm: distanceGoalKm ?? this.distanceGoalKm,
      activeMinutesGoal: activeMinutesGoal ?? this.activeMinutesGoal,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      goalHitDays: goalHitDays ?? this.goalHitDays,
      milestones: milestones ?? this.milestones,
      weeklyHistory: weeklyHistory ?? this.weeklyHistory,
      monthlyHistory: monthlyHistory ?? this.monthlyHistory,
      todaySessions: todaySessions ?? this.todaySessions,
      challenges: challenges ?? this.challenges,
      leaderboardOptIn: leaderboardOptIn ?? this.leaderboardOptIn,
      leaderboardAlias: leaderboardAlias ?? this.leaderboardAlias,
      leaderboardGroup: leaderboardGroup ?? this.leaderboardGroup,
      myLeaderboardRank: myLeaderboardRank ?? this.myLeaderboardRank,
      myLeaderboardSteps: myLeaderboardSteps ?? this.myLeaderboardSteps,
      totalLeaderboardParticipants: totalLeaderboardParticipants ?? this.totalLeaderboardParticipants,
      leaderboardEntries: leaderboardEntries ?? this.leaderboardEntries,
    );
  }
}

class FitnessNotifier extends Notifier<FitnessState> {
  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  Timer? _fallbackTimer;
  bool _hardwareStepReceived = false;
  DateTime? _lastAccelStepAt;
  DateTime? _lastAutoSyncAt;
  int _lastSyncedSensorSteps = 0;
  String _activeUserId = '';

  @override
  FitnessState build() {
    final authUserId = ref.watch(
      authProvider.select((a) => (a.user?['_id'] ?? a.user?['id'] ?? '').toString()),
    );
    _activeUserId = authUserId;
    _hardwareStepReceived = false;
    _lastAccelStepAt = null;
    _lastAutoSyncAt = null;
    _lastSyncedSensorSteps = 0;

    ref.onDispose(() {
      _fallbackTimer?.cancel();
      _fallbackTimer = null;
      _stepSub?.cancel();
      _stepSub = null;
      _accelSub?.cancel();
      _accelSub = null;
    });

    if (authUserId.isNotEmpty) {
      Future.microtask(() async {
        // Start hardware/motion sensor immediately without waiting on network
        unawaited(initPedometer());
        await _syncPendingGuestStepsIfAny();
        await loadAll();
      });
    } else {
      Future.microtask(() async {
        await _loadGuestSteps();
        await initPedometer();
      });
    }
    return const FitnessState();
  }

  Future<void> _loadGuestSteps() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    final savedDay = prefs.getString('pedometer_day_guest');
    final guestSteps = savedDay == todayKey ? (prefs.getInt('pedometer_guest_steps') ?? 0) : 0;
    if (guestSteps > 0) {
      if (!ref.mounted) return;
      state = state.copyWith(
        steps: guestSteps,
        sensorSteps: guestSteps,
        distanceKm: double.parse((guestSteps * 0.00076).toStringAsFixed(2)),
        caloriesEstimated: (guestSteps * 0.04).round(),
      );
    }
  }

  Future<void> _syncPendingGuestStepsIfAny() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todayKey = DateTime.now().toIso8601String().substring(0, 10);
      final savedDay = prefs.getString('pedometer_day_guest');
      final guestSteps = savedDay == todayKey ? (prefs.getInt('pedometer_guest_steps') ?? 0) : 0;
      await prefs.remove('pedometer_guest_steps');
      await prefs.remove('pedometer_baseline_guest');
      await prefs.remove('pedometer_day_guest');
      if (guestSteps > 0) {
        final syncId = 'guest_merge_${DateTime.now().millisecondsSinceEpoch}_$guestSteps';
        await api.post('/wellness/fitness/sync', data: {
          'syncId': syncId,
          'sensorSteps': guestSteps,
          'source': 'GOOGLE_FIT',
        });
      }
    } catch (e) {
      debugPrint('Guest step merge error: $e');
    }
  }

  Future<void> loadAll() async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        api.get('/wellness/fitness'),
        api.get('/wellness/challenges'),
        api.get('/wellness/leaderboard?scope=all&period=week'),
      ]);
      if (!ref.mounted) return;

      final fitnessRes = results[0].data;
      final challengesRes = results[1].data;
      final leaderboardRes = results[2].data;

      if (fitnessRes['success'] == true) {
        final data = fitnessRes['data'] as Map<String, dynamic>;
        final today = (data['today'] as Map<String, dynamic>?) ?? {};
        final targets = (data['targets'] as Map<String, dynamic>?) ?? {};
        final streak = (data['streak'] as Map<String, dynamic>?) ?? {};

        final serverSteps = (today['steps'] as num?)?.toInt() ?? 0;
        final serverSensor = (today['sensorSteps'] as num?)?.toInt() ?? 0;
        final serverManual = (today['manualSteps'] as num?)?.toInt() ?? 0;
        final serverDist = (today['distance'] as num?)?.toDouble() ?? 0.0;
        final serverCal = (today['calories'] as num?)?.toInt() ?? 0;

        state = state.copyWith(
          isLoading: false,
          steps: math.max(serverSteps, state.steps),
          sensorSteps: math.max(serverSensor, state.sensorSteps),
          manualSteps: serverManual,
          distanceKm: math.max(serverDist, state.distanceKm),
          caloriesEstimated: math.max(serverCal, state.caloriesEstimated),
          activeMinutes: (today['activeMinutes'] as num?)?.toInt() ?? 0,
          source: today['source']?.toString() ?? 'MANUAL',
          stepGoal: (targets['steps'] as num?)?.toInt() ?? 8000,
          distanceGoalKm: (targets['distance'] as num?)?.toDouble() ?? 6.0,
          activeMinutesGoal: (targets['activeMinutes'] as num?)?.toInt() ?? 45,
          currentStreak: (streak['current'] as num?)?.toInt() ?? 0,
          longestStreak: (streak['longest'] as num?)?.toInt() ?? 0,
          goalHitDays: (streak['goalHitDays'] as num?)?.toInt() ?? 0,
          milestones: _toMapList(data['milestones']),
          weeklyHistory: _toMapList(data['weekly']),
          monthlyHistory: _toMapList(data['monthly']),
          todaySessions: _toMapList(today['sessions']),
          leaderboardOptIn: data['leaderboardOptIn'] == true,
          leaderboardAlias: data['leaderboardAlias']?.toString() ?? 'Walker',
          leaderboardGroup: data['leaderboardGroup']?.toString() ?? 'Mission100 Walkers',
        );
      }

      if (challengesRes['success'] == true) {
        state = state.copyWith(challenges: _toMapList(challengesRes['data']));
      }

      if (leaderboardRes['success'] == true) {
        final lData = leaderboardRes['data'] as Map<String, dynamic>? ?? {};
        state = state.copyWith(
          leaderboardOptIn: lData['optIn'] != false,
          myLeaderboardRank: (lData['myRank'] as num?)?.toInt(),
          myLeaderboardSteps: (lData['mySteps'] as num?)?.toInt() ?? 0,
          totalLeaderboardParticipants: (lData['totalParticipants'] as num?)?.toInt() ?? 0,
          leaderboardEntries: _toMapList(lData['entries']),
        );
      }
    } catch (e) {
      debugPrint('Fitness loadAll error: $e');
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Could not sync latest activity. Showing local view.',
      );
    }
  }

  Future<void> initPedometer() async {
    if (kIsWeb) {
      state = state.copyWith(
        sensorAvailable: false,
        sensorStatusLabel: 'Web Preview • Use Android App for Step Sensor',
      );
      return;
    }

    try {
      final status = await Permission.activityRecognition.request();
      if (!ref.mounted) return;
      if (!status.isGranted) {
        // Still allow accelerometer motion fallback if activity permission was denied
        _startAccelerometerFallback();
        return;
      }

      await _stepSub?.cancel();
      if (!ref.mounted) return;
      _stepSub = Pedometer.stepCountStream.listen(
        (StepCount event) async {
          if (!ref.mounted) return;
          if (!_hardwareStepReceived) {
            _hardwareStepReceived = true;
            _fallbackTimer?.cancel();
            await _accelSub?.cancel();
            _accelSub = null;
          }
          await _handleSensorStepCount(event.steps);
        },
        onError: (err) {
          debugPrint('Pedometer stream error: $err');
          if (ref.mounted) _startAccelerometerFallback();
        },
      );

      // If hardware step counter does not emit within 4s (common on devices without TYPE_STEP_COUNTER),
      // activate the sensors_plus accelerometer step detector fallback.
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer(const Duration(seconds: 4), () {
        if (ref.mounted && !_hardwareStepReceived) {
          _startAccelerometerFallback();
        }
      });

      if (!ref.mounted) return;
      state = state.copyWith(
        sensorAvailable: true,
        sensorStatusLabel: 'Phone Step Sensor Active',
      );
    } catch (e) {
      debugPrint('Pedometer init failed: $e');
      if (ref.mounted) _startAccelerometerFallback();
    }
  }

  void _startAccelerometerFallback() {
    if (kIsWeb || !ref.mounted || _hardwareStepReceived || _accelSub != null) return;
    runZonedGuarded(() {
      _accelSub = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (AccelerometerEvent event) {
          if (!ref.mounted || _hardwareStepReceived) return;
          final mag = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
          final linear = (mag - 9.81).abs();
          if (linear > 2.2) {
            final now = DateTime.now();
            if (_lastAccelStepAt == null || now.difference(_lastAccelStepAt!).inMilliseconds >= 340) {
              _lastAccelStepAt = now;
              unawaited(_addSensorStepsDelta(1));
            }
          }
        },
        onError: (err) {
          debugPrint('Accelerometer fallback error: $err');
          if (!ref.mounted) return;
          state = state.copyWith(
            sensorAvailable: false,
            sensorStatusLabel: 'Step Sensor Unavailable',
          );
        },
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        sensorAvailable: true,
        sensorStatusLabel: 'Motion Step Sensor Active',
      );
    }, (e, _) {
      debugPrint('Accelerometer fallback init failed: $e');
      if (!ref.mounted) return;
      state = state.copyWith(
        sensorAvailable: false,
        sensorStatusLabel: 'Step Sensor Unavailable',
      );
    });
  }

  @visibleForTesting
  Future<void> debugProcessHardwareSteps(int rawHardwareSteps) =>
      _handleSensorStepCount(rawHardwareSteps);

  Future<void> _handleSensorStepCount(int rawHardwareSteps) async {
    final uid = _activeUserId.isNotEmpty ? _activeUserId : 'guest';
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    final dayPrefKey = 'pedometer_day_$uid';
    final lastRawKey = 'pedometer_last_raw_$uid';
    final savedDay = prefs.getString(dayPrefKey);
    final prevRaw = prefs.getInt(lastRawKey);

    int delta = 0;
    if (savedDay != todayKey || prevRaw == null || rawHardwareSteps < prevRaw) {
      await prefs.setString(dayPrefKey, todayKey);
      await prefs.setInt(lastRawKey, rawHardwareSteps);
    } else {
      delta = (rawHardwareSteps - prevRaw).clamp(0, 50000);
      if (delta > 0) {
        await prefs.setInt(lastRawKey, rawHardwareSteps);
      }
    }

    if (delta > 0) {
      await _addSensorStepsDelta(delta);
    } else if (!state.sensorAvailable || state.sensorStatusLabel != 'Phone Step Sensor Active') {
      state = state.copyWith(
        sensorAvailable: true,
        sensorStatusLabel: 'Phone Step Sensor Active',
      );
    }
  }

  Future<void> _addSensorStepsDelta(int delta) async {
    if (delta <= 0) return;
    final newSensorSteps = state.sensorSteps + delta;
    final newTotal = state.steps + delta;
    final newDist = double.parse((newTotal * 0.00076).toStringAsFixed(2));
    final newCal = (newTotal * 0.04).round();

    state = state.copyWith(
      sensorAvailable: true,
      sensorSteps: newSensorSteps,
      steps: newTotal,
      distanceKm: math.max(newDist, state.distanceKm),
      caloriesEstimated: math.max(newCal, state.caloriesEstimated),
    );

    if (_activeUserId.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pedometer_day_guest', DateTime.now().toIso8601String().substring(0, 10));
      await prefs.setInt('pedometer_guest_steps', newSensorSteps);
      return;
    }

    final now = DateTime.now();
    final stepDiff = newSensorSteps - _lastSyncedSensorSteps;
    if (_lastAutoSyncAt == null || now.difference(_lastAutoSyncAt!).inSeconds >= 10 || stepDiff >= 10) {
      _lastAutoSyncAt = now;
      _lastSyncedSensorSteps = newSensorSteps;
      await syncSteps(sensorSteps: newSensorSteps);
    }
  }

  Future<void> syncSteps({int? sensorSteps, int? manualStepsDelta}) async {
    if (!ref.mounted) return;
    state = state.copyWith(isSyncing: true);
    try {
      final syncId = 'sync_${DateTime.now().millisecondsSinceEpoch}_${sensorSteps ?? 0}_${manualStepsDelta ?? 0}';
      await api.post('/wellness/fitness/sync', data: {
        'syncId': syncId,
        if (sensorSteps != null) 'sensorSteps': sensorSteps,
        if (manualStepsDelta != null) 'manualStepsDelta': manualStepsDelta,
        'source': state.sensorAvailable ? 'GOOGLE_FIT' : 'MANUAL',
      });
      if (!ref.mounted) return;
      await loadAll();
    } catch (e) {
      debugPrint('syncSteps error: $e');
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSyncing: false);
      }
    }
  }

  Future<bool> logActivitySession({
    required String mode, // WALKING, RUNNING, CYCLING, WORKOUT
    required String title,
    required String source, // SENSOR, GPS, MANUAL
    required int durationMinutes,
    double distanceKm = 0.0,
    int steps = 0,
    double? paceMinPerKm,
    double? speedKmh,
    int? caloriesEstimated,
    String intensity = 'MODERATE',
    String? notes,
  }) async {
    state = state.copyWith(isSyncing: true);
    try {
      final syncId = 'sess_${DateTime.now().millisecondsSinceEpoch}_$mode';
      final res = await api.post('/wellness/fitness/sessions', data: {
        'syncId': syncId,
        'mode': mode,
        'title': title,
        'source': source,
        'durationMinutes': durationMinutes,
        'distanceKm': distanceKm,
        'steps': steps,
        if (paceMinPerKm != null) 'paceMinPerKm': paceMinPerKm,
        if (speedKmh != null) 'speedKmh': speedKmh,
        if (caloriesEstimated != null) 'caloriesEstimated': caloriesEstimated,
        'intensity': intensity,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      });
      if (res.data['success'] == true) {
        await loadAll();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('logActivitySession error: $e');
      return false;
    } finally {
      state = state.copyWith(isSyncing: false);
    }
  }

  Future<bool> updateGoals({
    required int stepGoal,
    required double distanceGoalKm,
    required int activeMinutesGoal,
  }) async {
    try {
      final res = await api.put('/wellness/fitness/goals', data: {
        'dailyStepGoal': stepGoal,
        'dailyDistanceGoalKm': distanceGoalKm,
        'dailyActiveMinutesGoal': activeMinutesGoal,
      });
      if (res.data['success'] == true) {
        await loadAll();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('updateGoals error: $e');
      return false;
    }
  }

  Future<void> toggleChallenge(String challengeId) async {
    try {
      await api.post('/wellness/challenges/$challengeId/toggle');
      final res = await api.get('/wellness/challenges');
      if (res.data['success'] == true) {
        state = state.copyWith(challenges: _toMapList(res.data['data']));
      }
    } catch (e) {
      debugPrint('toggleChallenge error: $e');
    }
  }

  Future<void> fetchLeaderboard(String scope, {String period = 'week'}) async {
    try {
      final res = await api.get('/wellness/leaderboard?scope=$scope&period=$period');
      if (res.data['success'] == true) {
        final data = res.data['data'] as Map<String, dynamic>? ?? {};
        state = state.copyWith(
          leaderboardOptIn: data['optIn'] != false,
          myLeaderboardRank: (data['myRank'] as num?)?.toInt(),
          myLeaderboardSteps: (data['mySteps'] as num?)?.toInt() ?? 0,
          totalLeaderboardParticipants: (data['totalParticipants'] as num?)?.toInt() ?? 0,
          leaderboardEntries: _toMapList(data['entries']),
        );
      }
    } catch (e) {
      debugPrint('fetchLeaderboard error: $e');
    }
  }

  Future<bool> updateLeaderboardOptIn({
    required bool optIn,
    String? alias,
    String? group,
  }) async {
    try {
      final res = await api.put('/wellness/leaderboard/opt-in', data: {
        'optIn': optIn,
        if (alias != null && alias.trim().isNotEmpty) 'alias': alias.trim(),
        if (group != null && group.trim().isNotEmpty) 'group': group.trim(),
      });
      if (res.data['success'] == true) {
        if (alias != null && alias.trim().isNotEmpty) {
          state = state.copyWith(leaderboardAlias: alias.trim());
        }
        await fetchLeaderboard('all');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('updateLeaderboardOptIn error: $e');
      return false;
    }
  }

  List<Map<String, dynamic>> _toMapList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
  }
}

final fitnessProvider = NotifierProvider<FitnessNotifier, FitnessState>(() {
  return FitnessNotifier();
});
