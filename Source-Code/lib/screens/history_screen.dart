import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _sessions = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList('fit_time_workout_history') ?? <String>[];
    final sessions = stored
        .map((entry) => jsonDecode(entry) as Map<String, dynamic>)
        .toList();
    if (!mounted) return;
    setState(() => _sessions = sessions);
  }

  String _formatDate(String isoDate) {
    final date = DateTime.tryParse(isoDate);
    if (date == null) return 'Recent';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes == 0) return '$remainingSeconds sec';
    return remainingSeconds == 0 ? '$minutes min' : '$minutes min $remainingSeconds sec';
  }

  String _dayKey(String isoDate) {
    final date = DateTime.tryParse(isoDate);
    if (date == null) return 'Recent';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, Map<String, int>> _dailyActivity() {
    final activity = <String, Map<String, int>>{};
    for (final session in _sessions) {
      final key = _dayKey(session['date'] as String? ?? '');
      final duration = session['durationSeconds'] as int? ?? 0;
      final rounds = session['completedRounds'] as int? ?? 0;
      final day = activity.putIfAbsent(
        key,
        () => {'workouts': 0, 'duration': 0, 'rounds': 0},
      );
      day['workouts'] = (day['workouts'] ?? 0) + 1;
      day['duration'] = (day['duration'] ?? 0) + duration;
      day['rounds'] = (day['rounds'] ?? 0) + rounds;
    }
    return activity;
  }

  @override
  Widget build(BuildContext context) {
    final totalMinutes = _sessions.fold<int>(
      0,
      (sum, session) =>
          sum + ((session['durationSeconds'] as int? ?? 0) ~/ 60),
    );
    final dailyActivity = _dailyActivity();
    final sortedDays = dailyActivity.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text('Progress', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1F2A44), borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('This week', style: TextStyle(color: Color(0xFFBAC3D4), fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_sessions.length}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    const Padding(padding: EdgeInsets.only(bottom: 7), child: Text('workouts', style: TextStyle(color: Colors.white))),
                  ],
                ),
                const SizedBox(height: 6),
                Text('$totalMinutes total minutes', style: const TextStyle(color: Color(0xFFBAC3D4))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Daily activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (sortedDays.isEmpty)
            const _EmptyDailyActivity()
          else
            ...sortedDays.map((day) {
              final data = dailyActivity[day]!;
              return _DailyActivityTile(
                date: day,
                workouts: data['workouts']!,
                durationSeconds: data['duration']!,
                rounds: data['rounds']!,
              );
            }),
          const SizedBox(height: 20),
          const Text('Recent sessions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (_sessions.isEmpty)
            const _EmptyHistory()
          else
            ..._sessions.map((session) {
              final completedRounds = session['completedRounds'] as int? ?? 0;
              final totalRounds = session['totalRounds'] as int? ?? 0;
              final duration = session['durationSeconds'] as int? ?? 0;
              return _SessionTile(
                title: session['title'] as String? ?? 'Workout',
                detail:
                    '${_formatDate(session['date'] as String? ?? '')} • ${_formatDuration(duration)} • $completedRounds/$totalRounds rounds',
                icon: Icons.fitness_center,
              );
            }),
        ],
      ),
    );
  }
}

class _EmptyDailyActivity extends StatelessWidget {
  const _EmptyDailyActivity();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: const Text(
        'No daily activity recorded',
        style: TextStyle(color: Color(0xFF8990A1)),
      ),
    );
  }
}

class _DailyActivityTile extends StatelessWidget {
  const _DailyActivityTile({
    required this.date,
    required this.workouts,
    required this.durationSeconds,
    required this.rounds,
  });

  final String date;
  final int workouts;
  final int durationSeconds;
  final int rounds;

  @override
  Widget build(BuildContext context) {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    final duration = minutes == 0
        ? '$seconds sec'
        : seconds == 0
            ? '$minutes min'
            : '$minutes min $seconds sec';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: const Color(0xFFFFEDD2), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.calendar_today_outlined, color: Color(0xFFB87932)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  '$workouts workout${workouts == 1 ? '' : 's'} • $duration • $rounds round${rounds == 1 ? '' : 's'}',
                  style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: const Column(
        children: [
          Icon(Icons.history_toggle_off, size: 38, color: Color(0xFFADB4C2)),
          SizedBox(height: 8),
          Text('No completed workouts yet', style: TextStyle(fontWeight: FontWeight.w800)),
          SizedBox(height: 4),
          Text('Finished sessions will appear here.', style: TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.title, required this.detail, required this.icon});

  final String title;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: const Color(0xFFEFF2F7), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: const Color(0xFF31415E)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(detail, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFFADB4C2)),
        ],
      ),
    );
  }
}
