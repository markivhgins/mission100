import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/fitness_provider.dart';

class ManualActivitySheet extends ConsumerStatefulWidget {
  final String initialMode; // WALKING, RUNNING, CYCLING, WORKOUT

  const ManualActivitySheet({super.key, this.initialMode = 'WALKING'});

  @override
  ConsumerState<ManualActivitySheet> createState() => _ManualActivitySheetState();
}

class _ManualActivitySheetState extends ConsumerState<ManualActivitySheet> {
  late String _mode;
  String _intensity = 'MODERATE';
  bool _isSaving = false;

  final _titleController = TextEditingController();
  final _durationController = TextEditingController(text: '30');
  final _distanceController = TextEditingController(text: '2.5');
  final _stepsController = TextEditingController(text: '3000');
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _applyDefaultTitle();
  }

  void _applyDefaultTitle() {
    switch (_mode) {
      case 'RUNNING':
        _titleController.text = 'Morning Run';
        break;
      case 'CYCLING':
        _titleController.text = 'Outdoor Cycling';
        break;
      case 'WORKOUT':
        _titleController.text = 'Gym Strength & Mobility';
        break;
      default:
        _titleController.text = 'Brisk Walk';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _distanceController.dispose();
    _stepsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int _estimateCalories() {
    final mins = int.tryParse(_durationController.text.trim()) ?? 0;
    final multiplier = _mode == 'RUNNING'
        ? 9.5
        : _mode == 'CYCLING'
            ? 7.5
            : _mode == 'WORKOUT'
                ? 6.5
                : 4.2;
    final intensityFactor = _intensity == 'VERY_HIGH'
        ? 1.25
        : _intensity == 'HIGH'
            ? 1.15
            : _intensity == 'LOW'
                ? 0.8
                : 1.0;
    return (mins * multiplier * intensityFactor).round();
  }

  Future<void> _submit() async {
    final mins = int.tryParse(_durationController.text.trim()) ?? 0;
    if (mins <= 0 || mins > 600) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid duration between 1 and 600 minutes.')),
      );
      return;
    }

    final dist = double.tryParse(_distanceController.text.trim()) ?? 0.0;
    final steps = _mode == 'WALKING' || _mode == 'RUNNING'
        ? (int.tryParse(_stepsController.text.trim()) ?? 0)
        : 0;
    final estCal = _estimateCalories();

    double? pace;
    double? speed;
    if (dist > 0 && mins > 0) {
      if (_mode == 'RUNNING') pace = mins / dist;
      if (_mode == 'CYCLING') speed = dist / (mins / 60.0);
    }

    setState(() => _isSaving = true);
    final ok = await ref.read(fitnessProvider.notifier).logActivitySession(
          mode: _mode,
          title: _titleController.text.trim().isEmpty ? _mode : _titleController.text.trim(),
          source: 'MANUAL',
          durationMinutes: mins,
          distanceKm: dist,
          steps: steps,
          paceMinPerKm: pace,
          speedKmh: speed,
          caloriesEstimated: estCal,
          intensity: _intensity,
          notes: _notesController.text,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logged ${_titleController.text} (Manual Entry • ~$estCal Est. kcal)'),
          backgroundColor: const Color(0xFF059669),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save activity. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final estCalories = _estimateCalories();
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Log Manual Activity',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'MANUAL ENTRY',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFB45309)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Use this when phone sensors are unavailable or after gym workouts.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),

            // Activity Mode Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _modeChip('WALKING', 'Walking', Icons.directions_walk_rounded),
                _modeChip('RUNNING', 'Running', Icons.directions_run_rounded),
                _modeChip('CYCLING', 'Cycling', Icons.directions_bike_rounded),
                _modeChip('WORKOUT', 'Gym / Workout', Icons.fitness_center_rounded),
              ],
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Activity Title',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Duration (mins)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _distanceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _mode == 'WORKOUT' ? 'Distance (optional km)' : 'Distance (km)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),

            if (_mode == 'WALKING' || _mode == 'RUNNING') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _stepsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Steps (if known)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],

            const SizedBox(height: 14),
            const Text('Intensity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
            const SizedBox(height: 8),
            Row(
              children: ['LOW', 'MODERATE', 'HIGH', 'VERY_HIGH'].map((lvl) {
                final selected = _intensity == lvl;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        lvl == 'VERY_HIGH' ? 'Max' : lvl[0] + lvl.substring(1).toLowerCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : const Color(0xFF475569),
                        ),
                      ),
                      selected: selected,
                      selectedColor: const Color(0xFF059669),
                      onSelected: (_) => setState(() => _intensity = lvl),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes / Sets & Reps (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),

            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: Color(0xFFD97706)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '~$estCalories kcal (Estimated)',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF065F46)),
                        ),
                        const Text(
                          'Calorie burn is an estimate based on activity type, duration & intensity.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF047857)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check_circle_rounded, color: Colors.white),
                label: Text(
                  _isSaving ? 'Saving...' : 'Save Activity Log',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(String mode, String label, IconData icon) {
    final selected = _mode == mode;
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF059669)),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : const Color(0xFF1E293B),
        ),
      ),
      selected: selected,
      selectedColor: const Color(0xFF059669),
      backgroundColor: const Color(0xFFF1F5F9),
      onSelected: (_) {
        setState(() {
          _mode = mode;
          _applyDefaultTitle();
        });
      },
    );
  }
}
