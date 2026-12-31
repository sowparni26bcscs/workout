import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= 700 ? 32.0 : 20.0;
    final categoryCardWidth = width >= 700 ? 150.0 : 112.0;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.fromLTRB(horizontalPadding, 14, horizontalPadding, 28),
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB45C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.bolt_rounded, color: Color(0xFF25304A)),
              ),
              const SizedBox(width: 10),
              const Text('Fit time', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              const Spacer(),
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(color: Color(0xFFE8EDF5), shape: BoxShape.circle),
                child: const Icon(Icons.notifications_none_rounded, color: Color(0xFF1F2A44)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Good morning, Alex', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('Let’s make today stronger.', style: TextStyle(color: Color(0xFF697188), fontSize: 15)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF31415E), Color(0xFF1D2942)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TODAY’S WORKOUT', style: TextStyle(color: Color(0xFFAEBAD1), fontSize: 12, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Full Body\nStrength', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.05, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      const Text('25 min  •  8 exercises', style: TextStyle(color: Color(0xFFD8DEEA))),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: onStart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFB45C),
                          foregroundColor: const Color(0xFF232B3D),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start workout', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 94,
                  height: 150,
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF42516D),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.accessibility_new_rounded, size: 72, color: Color(0xFFFFC979)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Workout categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CategoryCard(width: categoryCardWidth, icon: Icons.fitness_center, title: 'Strength', color: const Color(0xFF31415E)),
                const SizedBox(width: 10),
                _CategoryCard(width: categoryCardWidth, icon: Icons.local_fire_department_outlined, title: 'Cardio', color: const Color(0xFFE98A5A)),
                const SizedBox(width: 10),
                _CategoryCard(width: categoryCardWidth, icon: Icons.self_improvement, title: 'Yoga', color: const Color(0xFF6B8A78)),
                const SizedBox(width: 10),
                _CategoryCard(width: categoryCardWidth, icon: Icons.air, title: 'Mobility', color: const Color(0xFF7994B8)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Today’s summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: _SummaryCard(value: '25', unit: 'min', label: 'Duration', color: Color(0xFFFFB45C))),
              SizedBox(width: 10),
              Expanded(child: _SummaryCard(value: '180', unit: 'kcal', label: 'Burned', color: Color(0xFFE98A5A))),
              SizedBox(width: 10),
              Expanded(child: _SummaryCard(value: '8', unit: 'moves', label: 'Exercises', color: Color(0xFF7994B8))),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.color,
  });

  final double width;
  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 104,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 21),
          ),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.value, required this.unit, required this.label, required this.color});

  final String value;
  final String unit;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          Text(unit, style: const TextStyle(color: Color(0xFF697188), fontSize: 11)),
          const Spacer(),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
