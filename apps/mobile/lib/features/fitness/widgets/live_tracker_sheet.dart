import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../providers/fitness_provider.dart';

class LiveTrackerSheet extends ConsumerStatefulWidget {
  final String mode; // WALKING, RUNNING, CYCLING, WORKOUT

  const LiveTrackerSheet({super.key, required this.mode});

  @override
  ConsumerState<LiveTrackerSheet> createState() => _LiveTrackerSheetState();
}

class _LiveTrackerSheetState extends ConsumerState<LiveTrackerSheet> {
  bool _isRunning = false;
  bool _isPaused = false;
  bool _isSaving = false;

  // Sensor availability flags
  bool _gpsSupported = false;
  bool _pedometerSupported = false;
  bool _accelSupported = false;
  String _sensorStatus = 'Initializing phone sensors...';

  // Live session metrics
  int _elapsedSeconds = 0;
  double _distanceMeters = 0.0;
  int _sessionSteps = 0;
  int? _stepBaseline;
  String _pedestrianStatus = 'Ready';
  int _motionBursts = 0;
  DateTime? _lastBurstAt;
  String _detectedIntensity = 'MODERATE';

  Position? _lastPosition;
  Timer? _timer;
  StreamSubscription<Position>? _posSub;
  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<PedestrianStatus>? _pedStatusSub;
  StreamSubscription<UserAccelerometerEvent>? _accelSub;

  @override
  void initState() {
    super.initState();
    _initSensors();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _posSub?.cancel();
    _stepSub?.cancel();
    _pedStatusSub?.cancel();
    _accelSub?.cancel();
    super.dispose();
  }

  Future<void> _initSensors() async {
    if (kIsWeb) {
      if (mounted) {
        setState(() {
          _gpsSupported = false;
          _pedometerSupported = false;
          _accelSupported = false;
          _sensorStatus = 'Browser Preview • Timer & Estimate Mode (Hardware sensors active on mobile)';
        });
      }
      return;
    }

    // 1. Check GPS for Walking, Running, Cycling
    if (widget.mode != 'WORKOUT') {
      try {
        final enabled = await Geolocator.isLocationServiceEnabled();
        if (enabled) {
          var perm = await Geolocator.checkPermission();
          if (perm == LocationPermission.denied) {
            perm = await Geolocator.requestPermission();
          }
          if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
            _gpsSupported = true;
          }
        }
      } catch (_) {}
    }

    // 2. Check Pedometer for Walking & Running
    if (widget.mode == 'WALKING' || widget.mode == 'RUNNING') {
      try {
        final actPerm = await Permission.activityRecognition.request();
        if (actPerm.isGranted) {
          _pedometerSupported = true;
        }
      } catch (_) {}
    }

    // 3. Accelerometer motion detection for Workout & cadence fallback
    _accelSupported = true;

    if (mounted) {
      final active = <String>[
        if (_pedometerSupported) 'Step Sensor',
        if (_gpsSupported) 'GPS',
        if (_accelSupported) 'Motion Sensor',
      ];
      setState(() {
        _sensorStatus = active.isEmpty
            ? 'Timer + Estimate Mode'
            : 'Phone Sensors Ready: ${active.join(' • ')}';
      });
    }
  }

  void _startOrResume() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isPaused && mounted) {
        setState(() => _elapsedSeconds++);
      }
    });

    // GPS stream
    if (_gpsSupported && _posSub == null) {
      _posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen((pos) {
        if (_isPaused) {
          _lastPosition = pos;
          return;
        }
        if (_lastPosition != null) {
          final delta = Geolocator.distanceBetween(
            _lastPosition!.latitude,
            _lastPosition!.longitude,
            pos.latitude,
            pos.longitude,
          );
          if (delta > 1 && delta < 200 && mounted) {
            setState(() => _distanceMeters += delta);
          }
        }
        _lastPosition = pos;
      });
    }

    // Hardware Step Counter + Pedestrian Status stream
    if (_pedometerSupported && _stepSub == null) {
      _stepSub = Pedometer.stepCountStream.listen(
        (event) {
          if (_isPaused) return;
          _stepBaseline ??= event.steps;
          final delta = (event.steps - _stepBaseline!).clamp(0, 100000);
          if (mounted && delta != _sessionSteps) {
            setState(() => _sessionSteps = delta);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _pedometerSupported = false);
        },
      );

      _pedStatusSub = Pedometer.pedestrianStatusStream.listen(
        (event) {
          if (mounted && !_isPaused) {
            setState(() => _pedestrianStatus = event.status == 'walking' ? 'Moving' : 'Stationary');
          }
        },
        onError: (_) {},
      );
    }

    // Accelerometer motion burst detection (for Gym/Workout & indoor cadence)
    if (_accelSupported && _accelSub == null) {
      _accelSub = userAccelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 200),
      ).listen(
        (event) {
          if (_isPaused) return;
          final mag = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
          final now = DateTime.now();
          // Threshold ~2.4 m/s^2 detects intentional workout/stride motion while filtering hand jitter
          if (mag > 2.4 && (_lastBurstAt == null || now.difference(_lastBurstAt!).inMilliseconds > 550)) {
            _lastBurstAt = now;
            if (mounted) {
              setState(() {
                _motionBursts++;
                final ratePerMin = _elapsedSeconds > 15 ? (_motionBursts / (_elapsedSeconds / 60.0)) : 20;
                _detectedIntensity = ratePerMin > 45
                    ? 'VERY_HIGH'
                    : ratePerMin > 28
                        ? 'HIGH'
                        : ratePerMin > 12
                            ? 'MODERATE'
                            : 'LOW';
              });
            }
          }
        },
        onError: (_) {
          if (mounted) setState(() => _accelSupported = false);
        },
      );
    }
  }

  void _pause() {
    setState(() {
      _isPaused = true;
      _pedestrianStatus = 'Paused';
    });
  }

  Future<void> _finishAndSave() async {
    _timer?.cancel();
    await _posSub?.cancel();
    await _stepSub?.cancel();
    await _pedStatusSub?.cancel();
    await _accelSub?.cancel();
    _posSub = null;
    _stepSub = null;
    _pedStatusSub = null;
    _accelSub = null;

    final mins = (_elapsedSeconds / 60.0).ceil().clamp(1, 600);
    double km = 0.0;
    if (widget.mode != 'WORKOUT') {
      if (_distanceMeters >= 20) {
        km = _distanceMeters / 1000.0;
      } else if (_sessionSteps > 0) {
        km = _sessionSteps * 0.00076;
      } else {
        km = widget.mode == 'CYCLING'
            ? mins * 0.25
            : widget.mode == 'RUNNING'
                ? mins * 0.14
                : mins * 0.075;
      }
    }

    final int finalSteps = widget.mode == 'CYCLING' || widget.mode == 'WORKOUT'
        ? 0
        : (_sessionSteps > 0
            ? _sessionSteps
            : (km * (widget.mode == 'RUNNING' ? 1150 : 1315)).round());

    final estCal = (mins *
            (widget.mode == 'RUNNING'
                ? 9.5
                : widget.mode == 'CYCLING'
                    ? 7.5
                    : widget.mode == 'WORKOUT'
                        ? 6.5
                        : 4.2))
        .round();

    final double? pace = (widget.mode == 'RUNNING' && km > 0.05) ? (mins / km) : null;
    final double? speed = (widget.mode == 'CYCLING' && km > 0.05) ? (km / (mins / 60.0)) : null;

    final String source = _gpsSupported && _distanceMeters >= 20
        ? 'GPS'
        : (_pedometerSupported && _sessionSteps > 0) || (_accelSupported && _motionBursts > 0)
            ? 'SENSOR'
            : 'MANUAL';

    setState(() => _isSaving = true);
    final ok = await ref.read(fitnessProvider.notifier).logActivitySession(
          mode: widget.mode,
          title: _modeTitle(),
          source: source,
          durationMinutes: mins,
          distanceKm: double.parse(km.toStringAsFixed(2)),
          steps: finalSteps,
          paceMinPerKm: pace,
          speedKmh: speed,
          caloriesEstimated: estCal,
          intensity: widget.mode == 'WORKOUT'
              ? _detectedIntensity
              : (widget.mode == 'RUNNING' ? 'HIGH' : 'MODERATE'),
          notes: widget.mode == 'WORKOUT' && _motionBursts > 0
              ? 'Motion bursts detected: $_motionBursts'
              : null,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_modeTitle()} saved ($source) • ~$estCal Est. kcal'),
          backgroundColor: const Color(0xFF059669),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save session. Check connection and try again.')),
      );
    }
  }

  String _modeTitle() {
    switch (widget.mode) {
      case 'RUNNING':
        return 'Live Run';
      case 'CYCLING':
        return 'Cycling Ride';
      case 'WORKOUT':
        return 'Sensor Workout';
      default:
        return 'Guided Walk';
    }
  }

  Color _modeColor() {
    switch (widget.mode) {
      case 'RUNNING':
        return const Color(0xFFEF4444);
      case 'CYCLING':
        return const Color(0xFF0284C7);
      case 'WORKOUT':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF059669);
    }
  }

  IconData _modeIcon() {
    switch (widget.mode) {
      case 'RUNNING':
        return Icons.directions_run_rounded;
      case 'CYCLING':
        return Icons.directions_bike_rounded;
      case 'WORKOUT':
        return Icons.fitness_center_rounded;
      default:
        return Icons.directions_walk_rounded;
    }
  }

  String _formatClock(int secs) {
    final h = secs ~/ 3600;
    final m = (secs % 3600) ~/ 60;
    final s = secs % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _modeColor();
    final km = _distanceMeters >= 20
        ? _distanceMeters / 1000.0
        : (_sessionSteps > 0 ? _sessionSteps * 0.00076 : 0.0);
    final mins = _elapsedSeconds / 60.0;
    final paceStr = (km > 0.02 && mins > 0) ? '${(mins / km).toStringAsFixed(1)} min/km' : '-- min/km';
    final speedStr = (km > 0.02 && mins > 0) ? '${(km / (mins / 60.0)).toStringAsFixed(1)} km/h' : '-- km/h';
    final estCal = (mins *
            (widget.mode == 'RUNNING'
                ? 9.5
                : widget.mode == 'CYCLING'
                    ? 7.5
                    : widget.mode == 'WORKOUT'
                        ? 6.5
                        : 4.2))
        .round();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(_modeIcon(), color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _modeTitle(),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
                    Text(
                      _sensorStatus,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Big Timer Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.08), color.withValues(alpha: 0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Text(
                  _formatClock(_elapsedSeconds),
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isRunning
                      ? (_isPaused ? 'PAUSED' : 'TRACKING LIVE • $_pedestrianStatus')
                      : 'READY TO START',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: color.withValues(alpha: 0.85),
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Live Metrics Row
          Row(
            children: [
              if (widget.mode == 'WORKOUT') ...[
                _metricTile('Motion Reps', '$_motionBursts', _accelSupported ? 'Accelerometer' : 'Timer'),
                const SizedBox(width: 10),
                _metricTile('Intensity', _detectedIntensity, 'Auto-Detected'),
                const SizedBox(width: 10),
              ] else ...[
                _metricTile('Distance', '${km.toStringAsFixed(2)} km', _gpsSupported ? 'GPS' : (_pedometerSupported ? 'Step Est.' : 'Finish Est.')),
                const SizedBox(width: 10),
                if (widget.mode == 'CYCLING')
                  _metricTile('Avg Speed', speedStr, 'km/h')
                else
                  _metricTile(
                    widget.mode == 'RUNNING' ? 'Pace' : 'Steps',
                    widget.mode == 'RUNNING' ? paceStr : '$_sessionSteps',
                    widget.mode == 'RUNNING' ? 'min/km' : (_pedometerSupported ? 'Sensor' : 'Estimate'),
                  ),
                const SizedBox(width: 10),
              ],
              _metricTile('Calories', '~$estCal kcal', 'Estimate'),
            ],
          ),
          const SizedBox(height: 22),

          // Controls
          Row(
            children: [
              if (!_isRunning || _isPaused)
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _startOrResume,
                      icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                      label: Text(
                        _isPaused ? 'Resume' : 'Start ${_modeTitle()}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _pause,
                      icon: Icon(Icons.pause_rounded, color: color),
                      label: Text(
                        'Pause',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: color, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ),
              if (_isRunning) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _finishAndSave,
                      icon: _isSaving
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.stop_circle_rounded, color: Colors.white),
                      label: Text(
                        _isSaving ? 'Saving...' : 'Finish & Save',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String title, String value, String tag) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
            const SizedBox(height: 4),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text(tag, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF059669))),
          ],
        ),
      ),
    );
  }
}
