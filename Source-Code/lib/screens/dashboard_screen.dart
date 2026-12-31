import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, Alex', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    const Text('Ready to move?', style: TextStyle(color: Color(0xFF697188))),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(color: Color(0xFFE8EDF5), shape: BoxShape.circle),
                child: const Icon(Icons.person_outline, color: Color(0xFF1F2A44)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF31415E), Color(0xFF1E2941)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TODAY’S FOCUS', style: TextStyle(color: Color(0xFFAEBAD1), fontSize: 12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Full Body Strength', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('25 min  •  8 exercises', style: TextStyle(color: Color(0xFFD8DEEA))),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB45C),
                    foregroundColor: const Color(0xFF232B3D),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start workout'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Weekly activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _WeekBar(label: 'Mon', value: 30),
                    _WeekBar(label: 'Tue', value: 62),
                    _WeekBar(label: 'Wed', value: 42),
                    _WeekBar(label: 'Thu', value: 78, active: true),
                    _WeekBar(label: 'Fri', value: 48),
                    _WeekBar(label: 'Sat', value: 68),
                    _WeekBar(label: 'Sun', value: 20),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Quick start', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: _QuickCard(icon: Icons.local_fire_department_outlined, title: 'HIIT', subtitle: '15 min')),
              SizedBox(width: 12),
              Expanded(child: _QuickCard(icon: Icons.self_improvement, title: 'Mobility', subtitle: '10 min')),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.label, required this.value, this.active = false});

  final String label;
  final double value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 26,
          height: value,
          decoration: BoxDecoration(
            color: active ? const Color(0xFFFFA94D) : const Color(0xFFDDE3EC),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 11, color: active ? const Color(0xFF1F2A44) : const Color(0xFF8990A1), fontWeight: active ? FontWeight.w800 : FontWeight.w500)),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFFFA94D)),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(subtitle, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
        ],
      ),
    );
  }
}
