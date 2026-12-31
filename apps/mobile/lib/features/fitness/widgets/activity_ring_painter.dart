import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConcentricActivityRings extends StatelessWidget {
  final double stepsProgress;
  final double activeMinutesProgress;
  final double distanceProgress;
  final int steps;
  final int stepGoal;
  final double size;

  const ConcentricActivityRings({
    super.key,
    required this.stepsProgress,
    required this.activeMinutesProgress,
    required this.distanceProgress,
    required this.steps,
    required this.stepGoal,
    this.size = 190,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (stepsProgress * 100).clamp(0, 999).round();
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: stepsProgress.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, animSteps, _) {
            return CustomPaint(
              painter: _RingsPainter(
                stepsProgress: animSteps,
                activeProgress: activeMinutesProgress.clamp(0.0, 1.0),
                distanceProgress: distanceProgress.clamp(0.0, 1.0),
              ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions_walk_rounded, color: Color(0xFF10B981), size: 22),
                  const SizedBox(height: 2),
                  Text(
                    _formatInt(steps),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.8,
                    ),
                  ),
                  Text(
                    'of ${_formatInt(stepGoal)} steps',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$pct% Goal',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
    );
  }

  String _formatInt(int val) {
    final s = val.toString();
    if (s.length <= 3) return s;
    return s.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}

class _RingsPainter extends CustomPainter {
  final double stepsProgress;
  final double activeProgress;
  final double distanceProgress;

  _RingsPainter({
    required this.stepsProgress,
    required this.activeProgress,
    required this.distanceProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const startAngle = -math.pi / 2;

    void drawRing({
      required double radius,
      required double strokeWidth,
      required Color bgColor,
      required List<Color> gradientColors,
      required double progress,
    }) {
      final bgPaint = Paint()
        ..color = bgColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(center, radius, bgPaint);

      if (progress <= 0.005) return;

      final rect = Rect.fromCircle(center: center, radius: radius);
      final sweep = 2 * math.pi * progress;
      final fgPaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + 2 * math.pi,
          colors: gradientColors,
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweep, false, fgPaint);
    }

    // Outer ring: Steps (Emerald)
    drawRing(
      radius: size.width / 2 - 10,
      strokeWidth: 13,
      bgColor: const Color(0xFFD1FAE5),
      gradientColors: const [Color(0xFF34D399), Color(0xFF059669), Color(0xFF34D399)],
      progress: stepsProgress,
    );

    // Middle ring: Active Minutes (Teal/Sky)
    drawRing(
      radius: size.width / 2 - 27,
      strokeWidth: 10,
      bgColor: const Color(0xFFE0F2FE),
      gradientColors: const [Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF38BDF8)],
      progress: activeProgress,
    );

    // Inner ring: Distance (Amber/Coral)
    drawRing(
      radius: size.width / 2 - 41,
      strokeWidth: 8,
      bgColor: const Color(0xFFFEF3C7),
      gradientColors: const [Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFFFBBF24)],
      progress: distanceProgress,
    );
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) {
    return oldDelegate.stepsProgress != stepsProgress ||
        oldDelegate.activeProgress != activeProgress ||
        oldDelegate.distanceProgress != distanceProgress;
  }
}

class ActivityHistoryChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final int goal;
  final bool isMonthly;
  final String metricKey; // 'steps', 'distance', 'activeMinutes'

  const ActivityHistoryChart({
    super.key,
    required this.items,
    required this.goal,
    required this.isMonthly,
    this.metricKey = 'steps',
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(
        height: 150,
        child: Center(
          child: Text('No activity history yet. Start walking or log a session!',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
        ),
      );
    }

    double maxVal = goal.toDouble();
    for (final item in items) {
      final v = (item[metricKey] as num?)?.toDouble() ?? 0;
      if (v > maxVal) maxVal = v;
    }
    if (maxVal <= 0) maxVal = 1;

    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(items.length, (i) {
          final item = items[i];
          final val = (item[metricKey] as num?)?.toDouble() ?? 0;
          final ratio = (val / maxVal).clamp(0.04, 1.0);
          final hitGoal = val >= goal && goal > 0;
          final label = isMonthly
              ? (i % 5 == 0 || i == items.length - 1 ? '${item['dayNum'] ?? ''}' : '')
              : '${item['day'] ?? ''}';

          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMonthly ? 1.5 : 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!isMonthly && val > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        val >= 1000 ? '${(val / 1000).toStringAsFixed(1)}k' : '${val.round()}',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                      ),
                    ),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: ratio,
                      child: Tooltip(
                        message: '${item['date'] ?? label}: ${val.round()} $metricKey',
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 450),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: hitGoal
                                  ? const [Color(0xFF059669), Color(0xFF34D399)]
                                  : val > 0
                                      ? const [Color(0xFF60A5FA), Color(0xFF93C5FD)]
                                      : const [Color(0xFFE2E8F0), Color(0xFFF1F5F9)],
                            ),
                            borderRadius: BorderRadius.circular(isMonthly ? 3 : 8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 14,
                    child: Text(
                      label,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
