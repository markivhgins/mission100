import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/exercise_library_data.dart';
import '../providers/fitness_provider.dart';
import '../widgets/activity_ring_painter.dart';
import '../widgets/live_tracker_sheet.dart';
import '../widgets/manual_activity_sheet.dart';

class FitnessHubScreen extends ConsumerStatefulWidget {
  const FitnessHubScreen({super.key});

  @override
  ConsumerState<FitnessHubScreen> createState() => _FitnessHubScreenState();
}

class _FitnessHubScreenState extends ConsumerState<FitnessHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // History view state
  String _historyPeriod = 'WEEKLY'; // DAILY, WEEKLY, MONTHLY
  String _historyMetric = 'steps'; // steps, distance, activeMinutes

  // Exercise library state
  String _exerciseCategory = 'All';
  String _exerciseSearch = '';

  // Challenges & Leaderboard state
  String _challengePeriod = 'ALL'; // ALL, DAILY, WEEKLY, MONTHLY
  String _leaderboardScope = 'all'; // all, friends, groups
  String _leaderboardPeriod = 'week'; // today, week, month

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openLiveTracker(String mode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LiveTrackerSheet(mode: mode),
    );
  }

  void _openManualLogger([String initialMode = 'WALKING']) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ManualActivitySheet(initialMode: initialMode),
    );
  }

  void _openGoalsDialog(FitnessState state) {
    int stepGoal = state.stepGoal;
    double distGoal = state.distanceGoalKm;
    int activeGoal = state.activeMinutesGoal;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Personal Walking & Activity Goals', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daily Step Goal: ${stepGoal.toString()} steps', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: stepGoal.toDouble(),
                min: 2000,
                max: 20000,
                divisions: 18,
                activeColor: const Color(0xFF059669),
                onChanged: (v) => setDialogState(() => stepGoal = v.round()),
              ),
              const SizedBox(height: 8),
              Text('Daily Distance Goal: ${distGoal.toStringAsFixed(1)} km', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: distGoal,
                min: 1,
                max: 20,
                divisions: 19,
                activeColor: const Color(0xFFD97706),
                onChanged: (v) => setDialogState(() => distGoal = v),
              ),
              const SizedBox(height: 8),
              Text('Daily Active Minutes: $activeGoal mins', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: activeGoal.toDouble(),
                min: 15,
                max: 120,
                divisions: 7,
                activeColor: const Color(0xFF0284C7),
                onChanged: (v) => setDialogState(() => activeGoal = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final ok = await ref.read(fitnessProvider.notifier).updateGoals(
                      stepGoal: stepGoal,
                      distanceGoalKm: distGoal,
                      activeMinutesGoal: activeGoal,
                    );
                if (mounted && ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Personal goals updated!'), backgroundColor: Color(0xFF059669)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669)),
              child: const Text('Save Goals', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(fitnessProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 192,
            pinned: true,
            backgroundColor: const Color(0xFF064E3B),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Personal Goals',
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                onPressed: () => _openGoalsDialog(state),
              ),
              IconButton(
                tooltip: 'Refresh Activity',
                icon: state.isSyncing
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: () => ref.read(fitnessProvider.notifier).loadAll(),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F172A), Color(0xFF065F46), Color(0xFF10B981)],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Daily Fitness & Activity',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                state.sensorAvailable ? Icons.sensors_rounded : Icons.edit_note_rounded,
                                size: 14,
                                color: state.sensorAvailable ? const Color(0xFF6EE7B7) : const Color(0xFFFDE68A),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                state.sensorStatusLabel,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF6EE7B7),
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Track & Log'),
                Tab(text: 'Exercises'),
                Tab(text: 'Challenges'),
              ],
            ),
          ),
        ],
        body: state.isLoading && state.weeklyHistory.isEmpty
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF059669)))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(state),
                  _buildTrackTab(state),
                  _buildExercisesTab(),
                  _buildChallengesTab(state),
                ],
              ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // TAB 1: OVERVIEW
  // ═══════════════════════════════════════════════════════════════════════
  Widget _buildOverviewTab(FitnessState state) {
    final stepsProgress = state.stepGoal > 0 ? state.steps / state.stepGoal : 0.0;
    final activeProgress = state.activeMinutesGoal > 0 ? state.activeMinutes / state.activeMinutesGoal : 0.0;
    final distProgress = state.distanceGoalKm > 0 ? state.distanceKm / state.distanceGoalKm : 0.0;

    return RefreshIndicator(
      color: const Color(0xFF059669),
      onRefresh: () => ref.read(fitnessProvider.notifier).loadAll(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          // 1. Hero Ring Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 18, offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ConcentricActivityRings(
                      stepsProgress: stepsProgress,
                      activeMinutesProgress: activeProgress,
                      distanceProgress: distProgress,
                      steps: state.steps,
                      stepGoal: state.stepGoal,
                      size: 175,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ringLegend(
                            color: const Color(0xFF059669),
                            label: 'Distance',
                            value: '${state.distanceKm.toStringAsFixed(2)} / ${state.distanceGoalKm.toStringAsFixed(0)} km',
                          ),
                          const SizedBox(height: 12),
                          _ringLegend(
                            color: const Color(0xFF0284C7),
                            label: 'Active Time',
                            value: '${state.activeMinutes} / ${state.activeMinutesGoal} mins',
                          ),
                          const SizedBox(height: 12),
                          _ringLegend(
                            color: const Color(0xFFD97706),
                            label: 'Calories (Estimate)',
                            value: '~${state.caloriesEstimated} kcal',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Source transparency bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFF64748B)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sensor: ${state.sensorSteps} steps • Manual: ${state.manualSteps} steps • Calories shown are estimates.',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Quick Launch Buttons
                Row(
                  children: [
                    _quickActionBtn('Walk', Icons.directions_walk_rounded, const Color(0xFF059669), () => _openLiveTracker('WALKING')),
                    const SizedBox(width: 8),
                    _quickActionBtn('Run', Icons.directions_run_rounded, const Color(0xFFEF4444), () => _openLiveTracker('RUNNING')),
                    const SizedBox(width: 8),
                    _quickActionBtn('Cycle', Icons.directions_bike_rounded, const Color(0xFF0284C7), () => _openLiveTracker('CYCLING')),
                    const SizedBox(width: 8),
                    _quickActionBtn('Manual', Icons.add_circle_outline_rounded, const Color(0xFFD97706), () => _openManualLogger()),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Quick Steps Leaderboard Banner
          InkWell(
            onTap: () => _tabController.animateTo(3),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFA7F3D0)),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF059669).withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.emoji_events_rounded, color: Color(0xFFD97706), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Global Steps Leaderboard', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                        const SizedBox(height: 2),
                        Text(
                          state.myLeaderboardRank != null
                              ? 'Your Rank: #${state.myLeaderboardRank} of ${state.totalLeaderboardParticipants} • ${state.myLeaderboardSteps} steps this week'
                              : 'Compete with all walkers & view live rankings',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF059669)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xFF059669)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Walking Streaks & Milestones
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFBBF24), size: 22),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Walking Streaks & Milestones',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openGoalsDialog(state),
                      child: const Text('Edit Goal', style: TextStyle(color: Color(0xFFA7F3D0), fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _streakBox('${state.currentStreak} days', 'Current Streak'),
                    const SizedBox(width: 10),
                    _streakBox('${state.longestStreak} days', 'Best Streak'),
                    const SizedBox(width: 10),
                    _streakBox('${state.goalHitDays}/30', '30d Goal Hits'),
                  ],
                ),
                if (state.milestones.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 86,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.milestones.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        final m = state.milestones[idx];
                        final unlocked = m['unlocked'] == true;
                        final target = (m['target'] as num?)?.toDouble() ?? 1;
                        final current = (m['current'] as num?)?.toDouble() ?? 0;
                        final prog = (current / target).clamp(0.0, 1.0);
                        return Container(
                          width: 170,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: unlocked ? Colors.white.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: unlocked ? const Color(0xFFFBBF24) : Colors.white.withValues(alpha: 0.15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                                    size: 16,
                                    color: unlocked ? const Color(0xFFFBBF24) : Colors.white60,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${m['title']}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${m['description']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, color: Colors.white70),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: prog,
                                  minHeight: 5,
                                  backgroundColor: Colors.white24,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    unlocked ? const Color(0xFFFBBF24) : const Color(0xFF6EE7B7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. Daily / Weekly / Monthly Activity History
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Activity History',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
                    ),
                    SegmentedButton<String>(
                      style: SegmentedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        selectedBackgroundColor: const Color(0xFF059669),
                        selectedForegroundColor: Colors.white,
                      ),
                      segments: const [
                        ButtonSegment(value: 'DAILY', label: Text('Day', style: TextStyle(fontSize: 11))),
                        ButtonSegment(value: 'WEEKLY', label: Text('7D', style: TextStyle(fontSize: 11))),
                        ButtonSegment(value: 'MONTHLY', label: Text('30D', style: TextStyle(fontSize: 11))),
                      ],
                      selected: {_historyPeriod},
                      onSelectionChanged: (s) => setState(() => _historyPeriod = s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    _metricChip('steps', 'Steps'),
                    _metricChip('distance', 'Distance (km)'),
                    _metricChip('activeMinutes', 'Active Mins'),
                  ],
                ),
                const SizedBox(height: 16),
                if (_historyPeriod == 'DAILY')
                  _buildDailyBreakdown(state)
                else
                  RepaintBoundary(
                    child: ActivityHistoryChart(
                      items: _historyPeriod == 'MONTHLY' ? state.monthlyHistory : state.weeklyHistory,
                      goal: _historyMetric == 'steps'
                          ? state.stepGoal
                          : _historyMetric == 'distance'
                              ? state.distanceGoalKm.round()
                              : state.activeMinutesGoal,
                      isMonthly: _historyPeriod == 'MONTHLY',
                      metricKey: _historyMetric,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 4. Today's Sessions
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Today's Activity Log",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openManualLogger(),
                icon: const Icon(Icons.add_rounded, size: 18, color: Color(0xFF059669)),
                label: const Text('Add Manual', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (state.todaySessions.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.directions_run_rounded, size: 34, color: Color(0xFF94A3B8)),
                  SizedBox(height: 8),
                  Text('No workout or tracked sessions today yet',
                      style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                  SizedBox(height: 4),
                  Text('Tap Walk, Run, Cycle, or Manual above to log your activity.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            )
          else
            ...state.todaySessions.map(_buildSessionCard),
        ],
      ),
    );
  }

  Widget _buildDailyBreakdown(FitnessState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _dailyRow('Total Steps Today', '${state.steps} steps', 'Goal: ${state.stepGoal}'),
          const Divider(height: 18),
          _dailyRow('Sensor vs Manual', '${state.sensorSteps} sensor / ${state.manualSteps} manual', 'Distinguished source'),
          const Divider(height: 18),
          _dailyRow('Estimated Distance', '${state.distanceKm.toStringAsFixed(2)} km', 'Goal: ${state.distanceGoalKm.toStringAsFixed(1)} km'),
          const Divider(height: 18),
          _dailyRow('Active Duration', '${state.activeMinutes} mins', 'Goal: ${state.activeMinutesGoal} mins'),
          const Divider(height: 18),
          _dailyRow('Estimated Calories Burned', '~${state.caloriesEstimated} kcal', 'Labelled as estimate'),
        ],
      ),
    );
  }

  Widget _dailyRow(String label, String val, String sub) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            Text(sub, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        ),
        Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF059669))),
      ],
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> s) {
    final mode = s['mode']?.toString() ?? 'WALKING';
    final source = s['source']?.toString() ?? 'MANUAL';
    final duration = s['durationMinutes'] ?? 0;
    final dist = (s['distanceKm'] as num?)?.toDouble() ?? 0.0;
    final cal = s['caloriesEstimated'] ?? 0;
    final pace = (s['paceMinPerKm'] as num?)?.toDouble();
    final speed = (s['speedKmh'] as num?)?.toDouble();

    final IconData icon = mode == 'RUNNING'
        ? Icons.directions_run_rounded
        : mode == 'CYCLING'
            ? Icons.directions_bike_rounded
            : mode == 'WORKOUT'
                ? Icons.fitness_center_rounded
                : Icons.directions_walk_rounded;

    final Color color = mode == 'RUNNING'
        ? const Color(0xFFEF4444)
        : mode == 'CYCLING'
            ? const Color(0xFF0284C7)
            : mode == 'WORKOUT'
                ? const Color(0xFFF59E0B)
                : const Color(0xFF059669);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${s['title'] ?? mode}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: source == 'MANUAL' ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        source == 'MANUAL' ? 'MANUAL' : source,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: source == 'MANUAL' ? const Color(0xFFB45309) : const Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$duration mins'
                  '${dist > 0 ? ' • ${dist.toStringAsFixed(2)} km' : ''}'
                  '${pace != null ? ' • ${pace.toStringAsFixed(1)} min/km' : ''}'
                  '${speed != null ? ' • ${speed.toStringAsFixed(1)} km/h' : ''}'
                  ' • ~$cal Est. kcal',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // TAB 2: TRACK & LOG
  // ═══════════════════════════════════════════════════════════════════════
  Widget _buildTrackTab(FitnessState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        _trackerLaunchCard(
          title: 'Walking Tracker',
          subtitle: 'Track live walk duration, estimated distance, and steps.',
          icon: Icons.directions_walk_rounded,
          color: const Color(0xFF059669),
          badge: state.sensorAvailable ? 'Sensor + Timer' : 'Timer + Estimate',
          onTap: () => _openLiveTracker('WALKING'),
        ),
        _trackerLaunchCard(
          title: 'Running Tracker',
          subtitle: 'Live GPS distance, duration, and running pace (min/km) where supported.',
          icon: Icons.directions_run_rounded,
          color: const Color(0xFFEF4444),
          badge: 'Distance & Pace',
          onTap: () => _openLiveTracker('RUNNING'),
        ),
        _trackerLaunchCard(
          title: 'Cycling Activity Tracker',
          subtitle: 'Track outdoor rides with duration, distance, and speed (km/h).',
          icon: Icons.directions_bike_rounded,
          color: const Color(0xFF0284C7),
          badge: 'Distance & Speed',
          onTap: () => _openLiveTracker('CYCLING'),
        ),
        _trackerLaunchCard(
          title: 'Live Sensor Workout (Gym & Home)',
          subtitle: 'Uses phone accelerometer motion sensor & timer to detect workout bursts and intensity.',
          icon: Icons.fitness_center_rounded,
          color: const Color(0xFFF59E0B),
          badge: 'Motion Sensor',
          onTap: () => _openLiveTracker('WORKOUT'),
        ),
        _trackerLaunchCard(
          title: 'Manual Workout & Gym Log',
          subtitle: 'Log strength training, yoga, stretching, or cardio machines with sets/reps notes.',
          icon: Icons.assignment_add,
          color: const Color(0xFFD97706),
          badge: 'Manual Entry',
          onTap: () => _openManualLogger('WORKOUT'),
        ),
        _trackerLaunchCard(
          title: 'Manual Activity Entry',
          subtitle: 'When phone sensors are unavailable, manually add steps, walks, or workouts.',
          icon: Icons.edit_note_rounded,
          color: const Color(0xFF6366F1),
          badge: 'Clearly Labelled Manual',
          onTap: () => _openManualLogger('WALKING'),
        ),
        const SizedBox(height: 8),
        // Quick Manual Steps Adder
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Manual Step Add', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              const SizedBox(height: 4),
              const Text('Adds steps clearly marked as manual entry to your daily total.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              Row(
                children: [500, 1000, 2500].map((delta) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: OutlinedButton(
                        onPressed: () async {
                          await ref.read(fitnessProvider.notifier).syncSteps(manualStepsDelta: delta);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added +$delta manual steps'), backgroundColor: const Color(0xFF059669)),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF059669),
                          side: const BorderSide(color: Color(0xFFA7F3D0)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('+$delta', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _trackerLaunchCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String badge,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // TAB 3: EXERCISE LIBRARY
  // ═══════════════════════════════════════════════════════════════════════
  Widget _buildExercisesTab() {
    final filtered = exerciseLibrary.where((ex) {
      final matchesCat = _exerciseCategory == 'All' || ex.category == _exerciseCategory;
      final q = _exerciseSearch.toLowerCase();
      final matchesQ = q.isEmpty ||
          ex.name.toLowerCase().contains(q) ||
          ex.targetMuscles.toLowerCase().contains(q) ||
          ex.category.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        TextField(
          onChanged: (v) => setState(() => _exerciseSearch = v.trim()),
          decoration: InputDecoration(
            hintText: 'Search exercises, muscles, or senior-safe...',
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF059669)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', 'Cardio', 'Strength', 'Flexibility', 'Senior-Friendly'].map((cat) {
              final selected = _exerciseCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFF059669),
                  backgroundColor: Colors.white,
                  onSelected: (_) => setState(() => _exerciseCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...filtered.map((ex) => _buildExerciseCard(ex)),
      ],
    );
  }

  Widget _buildExerciseCard(ExerciseItem ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openExerciseDemo(ex),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: ex.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(ex.icon, color: ex.accentColor, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: ex.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${ex.category} • ${ex.difficulty}',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: ex.accentColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(ex.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    const SizedBox(height: 3),
                    Text(
                      '${ex.durationMinutes} mins • ~${ex.estimatedCalories} Est. kcal • ${ex.equipment}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF059669), size: 30),
            ],
          ),
        ),
      ),
    );
  }

  void _openExerciseDemo(ExerciseItem ex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExerciseDemoSheet(
        exercise: ex,
        onLogComplete: () async {
          final ok = await ref.read(fitnessProvider.notifier).logActivitySession(
                mode: 'WORKOUT',
                title: ex.name,
                source: 'MANUAL',
                durationMinutes: ex.durationMinutes,
                caloriesEstimated: ex.estimatedCalories,
                intensity: ex.difficulty == 'Intermediate' ? 'HIGH' : 'MODERATE',
                notes: 'Guided from Exercise Library',
              );
          if (mounted && ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Completed & logged: ${ex.name}'), backgroundColor: const Color(0xFF059669)),
            );
          }
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // TAB 4: STEPS LEADERBOARD & CHALLENGES
  // ═══════════════════════════════════════════════════════════════════════
  void _openEditAliasDialog(FitnessState state) {
    final aliasCtrl = TextEditingController(text: state.leaderboardAlias);
    final groupCtrl = TextEditingController(text: state.leaderboardGroup);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Leaderboard Profile', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: aliasCtrl,
              decoration: InputDecoration(
                labelText: 'Public Display Name / Alias',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: groupCtrl,
              decoration: InputDecoration(
                labelText: 'Team / Group Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(fitnessProvider.notifier).updateLeaderboardOptIn(
                    optIn: true,
                    alias: aliasCtrl.text,
                    group: groupCtrl.text,
                  );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669)),
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengesTab(FitnessState state) {
    final challenges = state.challenges.where((c) {
      if (_challengePeriod == 'ALL') return true;
      return c['period'] == _challengePeriod;
    }).toList();

    final entries = state.leaderboardEntries;
    final topThree = _leaderboardScope != 'groups' && entries.length >= 2 ? entries.take(3).toList() : const <Map<String, dynamic>>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        // ── GLOBAL STEPS LEADERBOARD ──
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 14, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded, color: Color(0xFFD97706), size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Steps Leaderboard',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openEditAliasDialog(state),
                    icon: const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF059669)),
                    label: const Text('Edit Name', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF059669))),
                  ),
                ],
              ),
              if (state.myLeaderboardRank != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF064E3B), Color(0xFF059669)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFFFBBF24),
                        child: Text('#${state.myLeaderboardRank}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Rank (${state.leaderboardAlias})',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            Text(
                              'Out of ${state.totalLeaderboardParticipants} active participants',
                              style: const TextStyle(fontSize: 10, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${state.myLeaderboardSteps} steps',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFFA7F3D0)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // Period Switcher
              Row(
                children: [
                  _periodPill('today', 'Today'),
                  const SizedBox(width: 6),
                  _periodPill('week', '7 Days'),
                  const SizedBox(width: 6),
                  _periodPill('month', '30 Days'),
                ],
              ),
              const SizedBox(height: 8),
              // Scope Switcher
              Row(
                children: [
                  _scopePill('all', 'All People'),
                  const SizedBox(width: 8),
                  _scopePill('friends', 'Friends'),
                  const SizedBox(width: 8),
                  _scopePill('groups', 'Groups'),
                ],
              ),
              if (topThree.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  children: List.generate(topThree.length, (i) {
                    final e = topThree[i];
                    final medalColor = i == 0
                        ? const Color(0xFFF59E0B)
                        : i == 1
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFFB45309);
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: i < topThree.length - 1 ? 8 : 0),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: medalColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: medalColor.withValues(alpha: 0.4)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.workspace_premium_rounded, color: medalColor, size: 22),
                            const SizedBox(height: 4),
                            Text(
                              '#${i + 1} ${e['name']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              '${e['weeklySteps'] ?? 0}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: medalColor),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
              const SizedBox(height: 14),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'No step records for this period yet. Start walking to claim #1!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ),
                )
              else
                ...entries.map((entry) => _buildLeaderboardRow(entry)),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ── FITNESS CHALLENGES ──
        const Text('Fitness Challenges', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['ALL', 'DAILY', 'WEEKLY', 'MONTHLY'].map((p) {
              final selected = _challengePeriod == p;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    p == 'ALL' ? 'All' : p[0] + p.substring(1).toLowerCase(),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : const Color(0xFF334155)),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFF059669),
                  backgroundColor: Colors.white,
                  onSelected: (_) => setState(() => _challengePeriod = p),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (challenges.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No challenges in this filter.', style: TextStyle(color: Color(0xFF64748B))),
          )
        else
          ...challenges.map((c) => _buildChallengeCard(c)),
      ],
    );
  }

  Widget _buildChallengeCard(Map<String, dynamic> c) {
    final joined = c['joined'] == true;
    final completed = c['completed'] == true;
    final progress = (c['progress'] as num?)?.toDouble() ?? 0.0;
    final period = c['period']?.toString() ?? 'DAILY';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: joined ? const Color(0xFF10B981) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(period, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF059669))),
              ),
              const SizedBox(width: 8),
              Text('+${c['points']} pts', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFD97706))),
              const Spacer(),
              OutlinedButton(
                onPressed: () => ref.read(fitnessProvider.notifier).toggleChallenge('${c['id']}'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: joined ? const Color(0xFF059669) : Colors.transparent,
                  foregroundColor: joined ? Colors.white : const Color(0xFF059669),
                  side: const BorderSide(color: Color(0xFF059669)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(joined ? (completed ? 'Completed ✓' : 'Joined ✓') : 'Join', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${c['title']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text('${c['subtitle']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${c['current']} / ${c['target']} ${c['unit']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
              Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF059669))),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardRow(Map<String, dynamic> entry) {
    final rank = entry['rank'] ?? 1;
    final isMe = entry['isCurrentUser'] == true;
    final isGroup = _leaderboardScope == 'groups';
    final name = isGroup ? '${entry['group']}' : '${entry['name']}';
    final steps = isGroup ? (entry['totalSteps'] ?? 0) : (entry['weeklySteps'] ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isMe ? const Color(0xFF10B981) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: rank <= 3 ? const Color(0xFFFBBF24) : const Color(0xFFE2E8F0),
            child: Text('$rank', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '$name (You)' : name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
                Text(
                  isGroup ? '${entry['members']} opted-in members' : '${entry['group']}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Text('$steps steps', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF059669))),
        ],
      ),
    );
  }

  Widget _periodPill(String period, String label) {
    final selected = _leaderboardPeriod == period;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _leaderboardPeriod = period);
          ref.read(fitnessProvider.notifier).fetchLeaderboard(_leaderboardScope, period: period);
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFECFDF5) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? const Color(0xFF059669) : const Color(0xFFE2E8F0)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: selected ? const Color(0xFF059669) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scopePill(String scope, String label) {
    final selected = _leaderboardScope == scope;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _leaderboardScope = scope);
          ref.read(fitnessProvider.notifier).fetchLeaderboard(scope, period: _leaderboardPeriod);
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF059669) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SMALL HELPERS
  // ═══════════════════════════════════════════════════════════════════════
  Widget _ringLegend({required Color color, required String label, required String value}) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _streakBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _metricChip(String key, String label) {
    final selected = _historyMetric == key;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selected ? const Color(0xFF065F46) : const Color(0xFF475569)),
      ),
      selected: selected,
      selectedColor: const Color(0xFFD1FAE5),
      backgroundColor: const Color(0xFFF1F5F9),
      onSelected: (_) => setState(() => _historyMetric = key),
    );
  }
}

class _ExerciseDemoSheet extends StatefulWidget {
  final ExerciseItem exercise;
  final VoidCallback onLogComplete;

  const _ExerciseDemoSheet({required this.exercise, required this.onLogComplete});

  @override
  State<_ExerciseDemoSheet> createState() => _ExerciseDemoSheetState();
}

class _ExerciseDemoSheetState extends State<_ExerciseDemoSheet> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _activeStep = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(height: 16),
          // Animated visual demonstration header
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final scale = 1.0 + (_pulseController.value * 0.12);
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ex.accentColor.withValues(alpha: 0.15), ex.accentColor.withValues(alpha: 0.04)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Transform.scale(
                      scale: scale,
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: ex.accentColor,
                        child: Icon(ex.icon, color: Colors.white, size: 30),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ex.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                          const SizedBox(height: 4),
                          Text('${ex.durationMinutes} mins • ~${ex.estimatedCalories} Est. kcal • ${ex.difficulty}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ex.accentColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              children: [
                Text(ex.summary, style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4)),
                const SizedBox(height: 12),
                Text('Target Muscles: ${ex.targetMuscles}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                const SizedBox(height: 14),
                const Text('Step-by-Step Instructions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                ...List.generate(ex.steps.length, (i) {
                  final active = i == _activeStep;
                  return InkWell(
                    onTap: () => setState(() => _activeStep = i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: active ? ex.accentColor.withValues(alpha: 0.08) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: active ? ex.accentColor : const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: active ? ex.accentColor : const Color(0xFFCBD5E1),
                            child: Text('${i + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(ex.steps[i], style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), height: 1.4))),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.air_rounded, color: Color(0xFF059669), size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Breathing: ${ex.breathingCue}', style: const TextStyle(fontSize: 12, color: Color(0xFF065F46)))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.health_and_safety_rounded, color: Color(0xFFB45309), size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Safety: ${ex.safetyNote}', style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                widget.onLogComplete();
              },
              icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
              label: const Text('Complete & Log Exercise', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
