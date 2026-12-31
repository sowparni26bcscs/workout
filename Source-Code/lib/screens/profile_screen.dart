import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onThemeChanged});

  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final Set<String> _selectedCategories = {};
  int _workSeconds = 60;
  int _restSeconds = 15;
  int _totalRounds = 4;
  ThemeMode _themeMode = ThemeMode.light;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 7, minute: 0);

  final List<String> _categories = const [
    'Cardio',
    'Yoga',
    'Running',
    'Strength Training',
    'Cycling',
    'Home Workout',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = preferences.getString('profile_name') ?? '';
      _selectedCategories
        ..clear()
        ..addAll(preferences.getStringList('profile_categories') ?? []);
      _workSeconds = preferences.getInt('profile_work_seconds') ?? 60;
      _restSeconds = preferences.getInt('profile_rest_seconds') ?? 15;
      _totalRounds = preferences.getInt('profile_total_rounds') ?? 4;
      _themeMode = preferences.getString('profile_theme') == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      _reminderEnabled =
          preferences.getBool('profile_reminder_enabled') ?? false;
      _reminderTime = TimeOfDay(
        hour: preferences.getInt('profile_reminder_hour') ?? 7,
        minute: preferences.getInt('profile_reminder_minute') ?? 0,
      );
    });
  }

  Future<void> _saveProfile() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('profile_name', _nameController.text.trim());
    await preferences.setStringList(
      'profile_categories',
      _selectedCategories.toList(),
    );
    await preferences.setInt('profile_work_seconds', _workSeconds);
    await preferences.setInt('profile_rest_seconds', _restSeconds);
    await preferences.setInt('profile_total_rounds', _totalRounds);
    await preferences.setString(
      'profile_theme',
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
    await preferences.setBool(
      'profile_reminder_enabled',
      _reminderEnabled,
    );
    await preferences.setInt('profile_reminder_hour', _reminderTime.hour);
    await preferences.setInt('profile_reminder_minute', _reminderTime.minute);
    widget.onThemeChanged(_themeMode);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes == 0) return '$remainingSeconds sec';
    return remainingSeconds == 0
        ? '$minutes min'
        : '$minutes min $remainingSeconds sec';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8EDF5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 34,
                    color: Color(0xFF31415E),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      hintText: 'Enter your name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Preferred categories',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _categories.map((category) {
              final selected = _selectedCategories.contains(category);
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _selectedCategories.add(category);
                    } else {
                      _selectedCategories.remove(category);
                    }
                  });
                },
                selectedColor: const Color(0xFFFFDDB3),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFFFFA94D)
                      : const Color(0xFFE3E7EE),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'Appearance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_rounded),
                ),
              ],
              selected: {_themeMode},
              onSelectionChanged: (selection) {
                setState(() => _themeMode = selection.first);
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Timer preferences',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _ProfileStepper(
            label: 'Work time',
            value: _formatTime(_workSeconds),
            onDecrease: () => setState(() {
              _workSeconds = (_workSeconds - 5).clamp(5, 900).toInt();
            }),
            onIncrease: () => setState(() {
              _workSeconds = (_workSeconds + 5).clamp(5, 900).toInt();
            }),
          ),
          const SizedBox(height: 10),
          _ProfileStepper(
            label: 'Rest time',
            value: _formatTime(_restSeconds),
            onDecrease: () => setState(() {
              _restSeconds = (_restSeconds - 5).clamp(5, 300).toInt();
            }),
            onIncrease: () => setState(() {
              _restSeconds = (_restSeconds + 5).clamp(5, 300).toInt();
            }),
          ),
          const SizedBox(height: 10),
          _ProfileStepper(
            label: 'Total rounds',
            value: '$_totalRounds rounds',
            onDecrease: () => setState(() {
              _totalRounds = (_totalRounds - 1).clamp(1, 20).toInt();
            }),
            onIncrease: () => setState(() {
              _totalRounds = (_totalRounds + 1).clamp(1, 20).toInt();
            }),
          ),
          const SizedBox(height: 24),
          const Text(
            'Daily workout reminder',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _reminderEnabled,
                  onChanged: (enabled) {
                    setState(() => _reminderEnabled = enabled);
                  },
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: Color(0xFFFFA94D),
                  ),
                  title: const Text(
                    'Daily reminder',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Remind me to complete a workout'),
                  activeThumbColor: const Color(0xFFFFA94D),
                ),
                if (_reminderEnabled)
                  ListTile(
                    enabled: true,
                    leading: const Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFF31415E),
                    ),
                    title: const Text(
                      'Reminder time',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: Text(
                      _reminderTime.format(context),
                      style: const TextStyle(
                        color: Color(0xFFB87932),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    onTap: () async {
                      final selected = await showTimePicker(
                        context: context,
                        initialTime: _reminderTime,
                      );
                      if (selected != null) {
                        setState(() => _reminderTime = selected);
                      }
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB45C),
                foregroundColor: const Color(0xFF25304A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.save_rounded),
              label: const Text(
                'Save profile',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStepper extends StatelessWidget {
  const _ProfileStepper({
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
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8990A1),
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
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
