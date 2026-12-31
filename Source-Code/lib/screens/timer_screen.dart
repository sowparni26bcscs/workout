import 'dart:async';

import 'package:material_ui/material_ui.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _timer;
  int _totalSeconds = 60;
  int _remainingSeconds = 60;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setPreset(int seconds) {
    _timer?.cancel();
    setState(() {
      _totalSeconds = seconds;
      _remainingSeconds = seconds;
      _running = false;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    if (_remainingSeconds == 0) {
      _remainingSeconds = _totalSeconds;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _running = false;
        });
        return;
      }
      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _running = false;
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  Widget build(BuildContext context) {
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
                      Text(_formatTime(_remainingSeconds), style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, letterSpacing: -2)),
                      const SizedBox(height: 6),
                      Text(_running ? 'IN PROGRESS' : 'READY', style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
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
                label: Text(_running ? 'Pause' : 'Start', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Set timer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PresetChip(label: '30 sec', seconds: 30, selected: _totalSeconds == 30, onTap: _setPreset),
              _PresetChip(label: '1 min', seconds: 60, selected: _totalSeconds == 60, onTap: _setPreset),
              _PresetChip(label: '3 min', seconds: 180, selected: _totalSeconds == 180, onTap: _setPreset),
              _PresetChip(label: '5 min', seconds: 300, selected: _totalSeconds == 300, onTap: _setPreset),
            ],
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
