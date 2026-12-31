import 'package:material_ui/material_ui.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  final Set<String> _selectedExercises = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text('Workouts', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          const Text('Exercise categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _CategoryChip(label: 'Cardio', icon: Icons.favorite_outline),
              _CategoryChip(label: 'Yoga', icon: Icons.self_improvement),
              _CategoryChip(label: 'Running', icon: Icons.directions_run),
              _CategoryChip(label: 'Strength Training', icon: Icons.fitness_center),
              _CategoryChip(label: 'Cycling', icon: Icons.directions_bike),
              _CategoryChip(label: 'Home Workout', icon: Icons.home_outlined),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Popular workouts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const _WorkoutCard(title: 'Full Body Strength', detail: '8 exercises • 25 min', level: 'Intermediate', color: Color(0xFF31415E), icon: Icons.fitness_center),
          const _WorkoutCard(title: 'Morning HIIT', detail: '6 rounds • 15 min', level: 'High intensity', color: Color(0xFFE98A5A), icon: Icons.local_fire_department),
          const _WorkoutCard(title: 'Mobility Flow', detail: '10 moves • 12 min', level: 'Recovery', color: Color(0xFF6B8A78), icon: Icons.self_improvement),
          const _WorkoutCard(title: 'Core & Abs', detail: '7 exercises • 20 min', level: 'Beginner', color: Color(0xFF7994B8), icon: Icons.accessibility_new),
          const SizedBox(height: 10),
          const Text('Choose exercises', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          _ExerciseTile(
            name: 'Jumping Jacks',
            detail: 'Cardio • 30 sec',
            icon: Icons.directions_run,
            selected: _selectedExercises.contains('Jumping Jacks'),
            onTap: () => _toggleExercise('Jumping Jacks'),
          ),
          _ExerciseTile(
            name: 'Squats',
            detail: 'Strength • 12 reps',
            icon: Icons.fitness_center,
            selected: _selectedExercises.contains('Squats'),
            onTap: () => _toggleExercise('Squats'),
          ),
          _ExerciseTile(
            name: 'Push Ups',
            detail: 'Strength • 10 reps',
            icon: Icons.accessibility_new,
            selected: _selectedExercises.contains('Push Ups'),
            onTap: () => _toggleExercise('Push Ups'),
          ),
          _ExerciseTile(
            name: 'Lunges',
            detail: 'Lower body • 12 reps',
            icon: Icons.directions_walk,
            selected: _selectedExercises.contains('Lunges'),
            onTap: () => _toggleExercise('Lunges'),
          ),
          _ExerciseTile(
            name: 'Planks',
            detail: 'Core • 30 sec',
            icon: Icons.self_improvement,
            selected: _selectedExercises.contains('Planks'),
            onTap: () => _toggleExercise('Planks'),
          ),
          _ExerciseTile(
            name: 'Stretching',
            detail: 'Mobility • 60 sec',
            icon: Icons.accessibility,
            selected: _selectedExercises.contains('Stretching'),
            onTap: () => _toggleExercise('Stretching'),
          ),
          if (_selectedExercises.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF31415E), borderRadius: BorderRadius.circular(16)),
              child: Text(
                '${_selectedExercises.length} exercise${_selectedExercises.length == 1 ? '' : 's'} selected',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _toggleExercise(String exercise) {
    setState(() {
      if (_selectedExercises.contains(exercise)) {
        _selectedExercises.remove(exercise);
      } else {
        _selectedExercises.add(exercise);
      }
    });
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.name,
    required this.detail,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String detail;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF1DE) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? const Color(0xFFFFA94D) : const Color(0xFFE3E7EE)),
          ),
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
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(detail, style: const TextStyle(color: Color(0xFF8990A1), fontSize: 12)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? const Color(0xFFFFA94D) : const Color(0xFFADB4C2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3E7EE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: const Color(0xFFFFA94D)),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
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
