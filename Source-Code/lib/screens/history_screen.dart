import 'package:material_ui/material_ui.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text('Progress', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1F2A44), borderRadius: BorderRadius.circular(24)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('This week', style: TextStyle(color: Color(0xFFBAC3D4), fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('4', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                    SizedBox(width: 8),
                    Padding(padding: EdgeInsets.only(bottom: 7), child: Text('workouts', style: TextStyle(color: Colors.white))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Recent sessions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const _SessionTile(title: 'Full Body Strength', detail: 'Today • 25 min', icon: Icons.fitness_center),
          const _SessionTile(title: 'Morning HIIT', detail: 'Yesterday • 18 min', icon: Icons.local_fire_department_outlined),
          const _SessionTile(title: 'Mobility Flow', detail: 'Mon • 12 min', icon: Icons.self_improvement),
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
