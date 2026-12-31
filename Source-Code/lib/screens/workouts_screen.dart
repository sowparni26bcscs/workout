import 'package:material_ui/material_ui.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text('Workouts', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          const _WorkoutCard(title: 'Full Body Strength', detail: '8 exercises • 25 min', level: 'Intermediate', color: Color(0xFF31415E), icon: Icons.fitness_center),
          const _WorkoutCard(title: 'Morning HIIT', detail: '6 rounds • 15 min', level: 'High intensity', color: Color(0xFFE98A5A), icon: Icons.local_fire_department),
          const _WorkoutCard(title: 'Mobility Flow', detail: '10 moves • 12 min', level: 'Recovery', color: Color(0xFF6B8A78), icon: Icons.self_improvement),
          const _WorkoutCard(title: 'Core & Abs', detail: '7 exercises • 20 min', level: 'Beginner', color: Color(0xFF7994B8), icon: Icons.accessibility_new),
        ],
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.title, required this.detail, required this.level, required this.color, required this.icon});

  final String title;
  final String detail;
  final String level;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(detail, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
              ],
            ),
          ),
          Text(level, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
