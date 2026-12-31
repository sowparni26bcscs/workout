import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver {
  Timer? _timer;
  int _totalSeconds = 60;
  int _workSeconds = 60;
  int _remainingSeconds = 60;
  bool _running = false;
  bool _paused = false;
  bool _isResting = false;
  int _restSeconds = 15;
  int _completedRounds = 0;
  int _totalRounds = 4;
  bool _preparing = false;
  int _preparationSeconds = 5;
  bool _soundEnabled = true;
  bool _voiceEnabled = true;
  bool _showCompletion = false;
  int _completedDurationSeconds = 0;
  DateTime? _phaseEndsAt;
  List<Map<String, dynamic>> _customWorkouts = [];
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _loadCustomWorkouts();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.removeObserver(this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncElapsedTime();
    }
  }

  void _syncElapsedTime() {
    final endsAt = _phaseEndsAt;
    if (!_running || endsAt == null) return;

    final remaining = endsAt.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _timer?.cancel();
      if (_preparing) {
        setState(() {
          _preparing = false;
          _remainingSeconds = _workSeconds;
          _totalSeconds = _workSeconds;
        });
        _announceNotification('Workout started');
        _showIntervalNotice('Workout starts now');
        _startIntervalTimer();
      } else {
        setState(() => _remainingSeconds = 0);
        _handleIntervalEnd();
      }
    } else if (remaining != _remainingSeconds) {
      setState(() => _remainingSeconds = remaining);
      if (_preparing) {
        _preparationSeconds = remaining;
      }
    }
  }

  Future<void> _announce(String message) async {
    if (!_voiceEnabled) return;
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setVolume(1);
    await _flutterTts.speak(message);
  }

  void _announceNotification(String message) {
    _playNotification();
    _announce(message);
  }

  void _setPreset(int seconds) {
    _timer?.cancel();
    setState(() {
      _totalSeconds = seconds;
      _workSeconds = seconds;
      _remainingSeconds = seconds;
      _running = false;
      _paused = false;
      _isResting = false;
      _completedRounds = 0;
      _preparing = false;
      _preparationSeconds = 5;
    });
  }

  void _setWorkoutPreset(int workSeconds, int restSeconds) {
    _timer?.cancel();
    setState(() {
      _workSeconds = workSeconds;
      _restSeconds = restSeconds;
      _totalSeconds = workSeconds;
      _remainingSeconds = workSeconds;
      _running = false;
      _paused = false;
      _isResting = false;
      _completedRounds = 0;
      _preparing = false;
      _preparationSeconds = 5;
    });
  }

  void _setRestDuration(int seconds) {
    _timer?.cancel();
    setState(() {
      _restSeconds = seconds;
      _isResting = false;
      _remainingSeconds = _workSeconds;
      _totalSeconds = _workSeconds;
      _running = false;
      _paused = false;
      _completedRounds = 0;
      _preparing = false;
      _preparationSeconds = 5;
    });
  }

  void _adjustWorkSeconds(int change) {
    final next = (_workSeconds + change).clamp(5, 900).toInt();
    _setPreset(next);
  }

  void _adjustRestSeconds(int change) {
    final next = (_restSeconds + change).clamp(5, 300).toInt();
    _setRestDuration(next);
  }

  void _adjustRounds(int change) {
    final next = (_totalRounds + change).clamp(1, 20).toInt();
    _setTotalRounds(next);
  }

  void _toggleTimer() {
    if (_preparing) {
      if (_running) {
        _timer?.cancel();
        setState(() {
          _running = false;
          _paused = true;
          _phaseEndsAt = null;
        });
      } else {
        setState(() {
          _running = true;
          _paused = false;
        });
        _startPreparationTimer();
      }
      return;
    }

    if (_running) {
      _timer?.cancel();
      setState(() {
        _running = false;
        _paused = true;
        _phaseEndsAt = null;
      });
      return;
    }

    if (!_paused) {
      setState(() {
        _preparing = true;
        _running = true;
        _paused = false;
        _preparationSeconds = 5;
        _remainingSeconds = 5;
        _totalSeconds = 5;
      });
      _startPreparationTimer();
      return;
    }
    setState(() {
      _running = true;
      _paused = false;
    });
    _startIntervalTimer();
  }

  void _startPreparationTimer() {
    _phaseEndsAt = DateTime.now().add(
      Duration(seconds: _preparationSeconds),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_preparationSeconds <= 1) {
        _timer?.cancel();
        setState(() {
          _preparing = false;
          _running = true;
          _paused = false;
          _remainingSeconds = _workSeconds;
          _totalSeconds = _workSeconds;
        });
        _announceNotification('Workout started');
        _showIntervalNotice('Workout starts now');
        _startIntervalTimer();
      } else {
        setState(() {
          _preparationSeconds--;
          _remainingSeconds = _preparationSeconds;
        });
      }
    });
  }

  void _startIntervalTimer() {
    if (_remainingSeconds == 0) {
      _remainingSeconds = _totalSeconds;
    }
    _phaseEndsAt = DateTime.now().add(
      Duration(seconds: _remainingSeconds),
    );
    setState(() {
      _running = true;
      _paused = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final endsAt = _phaseEndsAt;
      if (endsAt != null) {
        final remaining = endsAt.difference(DateTime.now()).inSeconds;
        if (remaining <= 0) {
          setState(() => _remainingSeconds = 0);
          _handleIntervalEnd();
          return;
        }
        if (remaining != _remainingSeconds) {
          setState(() => _remainingSeconds = remaining);
          return;
        }
      }
      if (_remainingSeconds <= 1) {
        _handleIntervalEnd();
        return;
      }
      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _handleIntervalEnd() {
    _timer?.cancel();
    if (!_isResting) {
      setState(() => _completedRounds++);
      if (_completedRounds >= _totalRounds) {
        setState(() {
          _remainingSeconds = 0;
          _totalSeconds = _workSeconds;
          _running = false;
          _paused = false;
          _isResting = false;
          _phaseEndsAt = null;
        });
        _announceNotification('Workout completed');
        _saveCompletedSession();
      } else {
        setState(() {
          _isResting = true;
          _remainingSeconds = _restSeconds;
          _totalSeconds = _restSeconds;
          _phaseEndsAt = DateTime.now().add(
            Duration(seconds: _restSeconds),
          );
        });
        _announceNotification('Next round');
        _showIntervalNotice('Rest starts now');
        _startIntervalTimer();
      }
    } else {
      setState(() {
        _isResting = false;
        _remainingSeconds = _workSeconds;
        _totalSeconds = _workSeconds;
        _running = true;
        _paused = false;
        _phaseEndsAt = DateTime.now().add(
          Duration(seconds: _workSeconds),
        );
      });
      _announceNotification('Next round');
      _showIntervalNotice('Workout starts now');
      _startIntervalTimer();
    }
  }

  void _showIntervalNotice(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _workSeconds;
      _totalSeconds = _workSeconds;
      _running = false;
      _paused = false;
      _isResting = false;
      _completedRounds = 0;
      _preparing = false;
      _preparationSeconds = 5;
    });
  }

  Future<void> _loadCustomWorkouts() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList('fit_time_custom_workouts') ?? [];
    final workouts = stored
        .map((entry) => jsonDecode(entry) as Map<String, dynamic>)
        .toList();
    if (!mounted) return;
    setState(() => _customWorkouts = workouts);
  }

  Future<void> _persistCustomWorkouts() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      'fit_time_custom_workouts',
      _customWorkouts.map((workout) => jsonEncode(workout)).toList(),
    );
  }

  void _openCustomWorkoutEditor({Map<String, dynamic>? workout}) {
    final nameController = TextEditingController(
      text: workout?['name'] as String? ?? '',
    );
    var workSeconds = workout?['workSeconds'] as int? ?? _workSeconds;
    var restSeconds = workout?['restSeconds'] as int? ?? _restSeconds;
    var rounds = workout?['rounds'] as int? ?? _totalRounds;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(workout == null ? 'Save workout' : 'Edit workout'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Workout name',
                        hintText: 'Morning HIIT',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _EditorStepper(
                      label: 'Work',
                      value: _formatTime(workSeconds),
                      onDecrease: () => setDialogState(() {
                        workSeconds = (workSeconds - 5).clamp(5, 900).toInt();
                      }),
                      onIncrease: () => setDialogState(() {
                        workSeconds = (workSeconds + 5).clamp(5, 900).toInt();
                      }),
                    ),
                    const SizedBox(height: 10),
                    _EditorStepper(
                      label: 'Rest',
                      value: _formatTime(restSeconds),
                      onDecrease: () => setDialogState(() {
                        restSeconds = (restSeconds - 5).clamp(5, 300).toInt();
                      }),
                      onIncrease: () => setDialogState(() {
                        restSeconds = (restSeconds + 5).clamp(5, 300).toInt();
                      }),
                    ),
                    const SizedBox(height: 10),
                    _EditorStepper(
                      label: 'Rounds',
                      value: '$rounds rounds',
                      onDecrease: () => setDialogState(() {
                        rounds = (rounds - 1).clamp(1, 20).toInt();
                      }),
                      onIncrease: () => setDialogState(() {
                        rounds = (rounds + 1).clamp(1, 20).toInt();
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;

                    setState(() {
                      if (workout == null) {
                        _customWorkouts.insert(0, {
                          'id': DateTime.now().microsecondsSinceEpoch.toString(),
                          'name': name,
                          'workSeconds': workSeconds,
                          'restSeconds': restSeconds,
                          'rounds': rounds,
                        });
                      } else {
                        final index = _customWorkouts.indexWhere(
                          (item) => item['id'] == workout['id'],
                        );
                        if (index >= 0) {
                          _customWorkouts[index] = {
                            ...workout,
                            'name': name,
                            'workSeconds': workSeconds,
                            'restSeconds': restSeconds,
                            'rounds': rounds,
                          };
                        }
                      }
                    });
                    _persistCustomWorkouts();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _loadCustomWorkout(Map<String, dynamic> workout) {
    _timer?.cancel();
    setState(() {
      _workSeconds = workout['workSeconds'] as int;
      _restSeconds = workout['restSeconds'] as int;
      _totalRounds = workout['rounds'] as int;
      _workSeconds = (_workSeconds).clamp(5, 900).toInt();
      _restSeconds = (_restSeconds).clamp(5, 300).toInt();
      _totalRounds = (_totalRounds).clamp(1, 20).toInt();
      _totalSeconds = _workSeconds;
      _remainingSeconds = _workSeconds;
      _completedRounds = 0;
      _running = false;
      _paused = false;
      _isResting = false;
      _preparing = false;
    });
  }

  void _deleteCustomWorkout(Map<String, dynamic> workout) {
    setState(() {
      _customWorkouts.removeWhere((item) => item['id'] == workout['id']);
    });
    _persistCustomWorkouts();
  }

  void _playNotification() {
    if (_soundEnabled) {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  Future<void> _saveCompletedSession() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList('fit_time_workout_history') ?? <String>[];
    final durationSeconds =
        (_workSeconds * _totalRounds) + (_restSeconds * (_totalRounds - 1));
    if (mounted) {
      setState(() {
        _completedDurationSeconds = durationSeconds;
        _showCompletion = true;
      });
    }
    final session = {
      'date': DateTime.now().toIso8601String(),
      'durationSeconds': durationSeconds,
      'completedRounds': _completedRounds,
      'totalRounds': _totalRounds,
      'title': 'Custom Workout',
    };
    stored.insert(0, jsonEncode(session));
    await preferences.setStringList('fit_time_workout_history', stored.take(50).toList());
  }

  void _setTotalRounds(int rounds) {
    _timer?.cancel();
    setState(() {
      _totalRounds = rounds;
      _completedRounds = 0;
      _isResting = false;
      _remainingSeconds = _workSeconds;
      _totalSeconds = _workSeconds;
      _running = false;
      _paused = false;
      _preparing = false;
      _preparationSeconds = 5;
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  String get _statusText {
    if (_preparing) return _running ? 'GET READY' : 'PREPARATION PAUSED';
    if (_isResting) return _running ? 'REST TIMER' : 'REST PAUSED';
    if (_running) return 'TIMER RUNNING';
    if (_paused) return 'PAUSED';
    if (_remainingSeconds == 0) return 'COMPLETE';
    return 'READY';
  }

  String get _actionText {
    if (_running) return 'Pause';
    if (_paused) return 'Resume';
    return 'Start';
  }

  int get _currentRound =>
      _completedRounds >= _totalRounds ? _totalRounds : _completedRounds + 1;

  double get _sessionProgress {
    if (_totalRounds == 0) return 0;
    return (_completedRounds / _totalRounds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    if (_showCompletion) {
      return _WorkoutCompletionScreen(
        durationSeconds: _completedDurationSeconds,
        completedRounds: _completedRounds,
        totalRounds: _totalRounds,
        onFinish: () {
          setState(() {
            _showCompletion = false;
            _remainingSeconds = _workSeconds;
            _totalSeconds = _workSeconds;
            _completedRounds = 0;
          });
        },
      );
    }

    final progress = _totalSeconds == 0 ? 0.0 : _remainingSeconds / _totalSeconds;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text('Workout timer', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 32),
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: const Color(0xFFE4E8EF),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFA94D)),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 58,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(_statusText, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.autorenew_rounded, color: Color(0xFFFFA94D)),
                    const SizedBox(width: 8),
                    Text(
                      'Round $_currentRound of $_totalRounds',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$_completedRounds complete',
                      style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _sessionProgress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE8EDF5),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFA94D)),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Session ${(_sessionProgress * 100).round()}%',
                    style: const TextStyle(color: Color(0xFF8990A1), fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: _reset,
                style: IconButton.styleFrom(backgroundColor: const Color(0xFFE9EDF3), foregroundColor: const Color(0xFF31415E), minimumSize: const Size(54, 54)),
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 18),
              ElevatedButton.icon(
                onPressed: _toggleTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _running ? const Color(0xFF31415E) : const Color(0xFFFFA94D),
                  foregroundColor: _running ? Colors.white : const Color(0xFF242D3F),
                  minimumSize: const Size(150, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(_actionText, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Preset timers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WorkoutPresetCard(
                  title: 'Quick rounds',
                  workLabel: '20 sec workout',
                  restLabel: '10 sec rest',
                  onTap: () => _setWorkoutPreset(20, 10),
                  selected: _workSeconds == 20 && _restSeconds == 10,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WorkoutPresetCard(
                  title: 'Balanced',
                  workLabel: '30 sec workout',
                  restLabel: '30 sec rest',
                  onTap: () => _setWorkoutPreset(30, 30),
                  selected: _workSeconds == 30 && _restSeconds == 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'My workouts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openCustomWorkoutEditor(),
                icon: const Icon(Icons.add),
                label: const Text('Save'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_customWorkouts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No custom workouts yet',
                style: TextStyle(color: Color(0xFF8990A1)),
              ),
            )
          else
            ..._customWorkouts.map((workout) {
              final workSeconds = workout['workSeconds'] as int;
              final restSeconds = workout['restSeconds'] as int;
              final rounds = workout['rounds'] as int;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _loadCustomWorkout(workout),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workout['name'] as String,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_formatTime(workSeconds)} work • ${_formatTime(restSeconds)} rest • $rounds rounds',
                              style: const TextStyle(
                                color: Color(0xFF8990A1),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit workout',
                      onPressed: () => _openCustomWorkoutEditor(workout: workout),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete workout',
                      onPressed: () => _deleteCustomWorkout(workout),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 24),
          const Text('Set timer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PresetChip(label: '30 sec', seconds: 30, selected: _totalSeconds == 30, onTap: _setPreset),
              _PresetChip(label: '45 sec', seconds: 45, selected: _totalSeconds == 45, onTap: _setPreset),
              _PresetChip(label: '1 min', seconds: 60, selected: _totalSeconds == 60, onTap: _setPreset),
              _PresetChip(label: '3 min', seconds: 180, selected: _totalSeconds == 180, onTap: _setPreset),
              _PresetChip(label: '5 min', seconds: 300, selected: _totalSeconds == 300, onTap: _setPreset),
            ],
          ),
          const SizedBox(height: 10),
          _CustomStepper(
            label: 'Custom work',
            value: _formatTime(_workSeconds),
            onDecrease: () => _adjustWorkSeconds(-5),
            onIncrease: () => _adjustWorkSeconds(5),
          ),
          const SizedBox(height: 24),
          const Text('Rest interval', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PresetChip(label: '15 sec', seconds: 15, selected: _restSeconds == 15, onTap: _setRestDuration),
              _PresetChip(label: '30 sec', seconds: 30, selected: _restSeconds == 30, onTap: _setRestDuration),
              _PresetChip(label: '60 sec', seconds: 60, selected: _restSeconds == 60, onTap: _setRestDuration),
              _PresetChip(label: '90 sec', seconds: 90, selected: _restSeconds == 90, onTap: _setRestDuration),
            ],
          ),
          const SizedBox(height: 10),
          _CustomStepper(
            label: 'Custom rest',
            value: _formatTime(_restSeconds),
            onDecrease: () => _adjustRestSeconds(-5),
            onIncrease: () => _adjustRestSeconds(5),
          ),
          const SizedBox(height: 24),
          const Text('Total rounds', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PresetChip(label: '3 rounds', seconds: 3, selected: _totalRounds == 3, onTap: _setTotalRounds),
              _PresetChip(label: '4 rounds', seconds: 4, selected: _totalRounds == 4, onTap: _setTotalRounds),
              _PresetChip(label: '5 rounds', seconds: 5, selected: _totalRounds == 5, onTap: _setTotalRounds),
              _PresetChip(label: '8 rounds', seconds: 8, selected: _totalRounds == 8, onTap: _setTotalRounds),
            ],
          ),
          const SizedBox(height: 10),
          _CustomStepper(
            label: 'Custom rounds',
            value: '$_totalRounds rounds',
            onDecrease: () => _adjustRounds(-1),
            onIncrease: () => _adjustRounds(1),
          ),
          const SizedBox(height: 24),
          const Text('Sound settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              value: _soundEnabled,
              onChanged: (enabled) => setState(() => _soundEnabled = enabled),
              secondary: Icon(
                _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: const Color(0xFFFFA94D),
              ),
              title: const Text('Timer sounds', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Workout, rest and completion alerts'),
              activeThumbColor: const Color(0xFFFFA94D),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              value: _voiceEnabled,
              onChanged: (enabled) => setState(() => _voiceEnabled = enabled),
              secondary: Icon(
                _voiceEnabled ? Icons.record_voice_over_rounded : Icons.voice_over_off_rounded,
                color: const Color(0xFFFFA94D),
              ),
              title: const Text('Voice announcements', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Workout, rest, round and completion messages'),
              activeThumbColor: const Color(0xFFFFA94D),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorStepper extends StatelessWidget {
  const _EditorStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF8990A1),
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _WorkoutCompletionScreen extends StatelessWidget {
  const _WorkoutCompletionScreen({
    required this.durationSeconds,
    required this.completedRounds,
    required this.totalRounds,
    required this.onFinish,
  });

  final int durationSeconds;
  final int completedRounds;
  final int totalRounds;
  final VoidCallback onFinish;

  String get _formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    if (minutes == 0) return '$seconds sec';
    return seconds == 0 ? '$minutes min' : '$minutes min $seconds sec';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFB45C),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 62,
                  color: Color(0xFF25304A),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Congratulations!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'You completed your workout.',
                style: TextStyle(color: Color(0xFF697188), fontSize: 15),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _CompletionStat(
                        icon: Icons.timer_outlined,
                        value: _formattedDuration,
                        label: 'Total time',
                      ),
                    ),
                    Container(width: 1, height: 52, color: const Color(0xFFE3E7EE)),
                    Expanded(
                      child: _CompletionStat(
                        icon: Icons.autorenew_rounded,
                        value: '$completedRounds/$totalRounds',
                        label: 'Rounds',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: onFinish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF31415E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Finish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionStat extends StatelessWidget {
  const _CompletionStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFFA94D)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
      ],
    );
  }
}

class _WorkoutPresetCard extends StatelessWidget {
  const _WorkoutPresetCard({
    required this.title,
    required this.workLabel,
    required this.restLabel,
    required this.onTap,
    required this.selected,
  });

  final String title;
  final String workLabel;
  final String restLabel;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 118,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFDDB3) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFFFFA94D) : const Color(0xFFE3E7EE),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(workLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(restLabel, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _CustomStepper extends StatelessWidget {
  const _CustomStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 11)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            onPressed: onIncrease,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.seconds, required this.selected, required this.onTap});

  final String label;
  final int seconds;
  final bool selected;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(seconds),
      selectedColor: const Color(0xFFFFDDB3),
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? const Color(0xFFFFA94D) : const Color(0xFFE3E7EE)),
      labelStyle: TextStyle(color: selected ? const Color(0xFF8A5515) : const Color(0xFF697188), fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
