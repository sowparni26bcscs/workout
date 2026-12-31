import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onThemeChanged});

  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _timerSounds = true;
  bool _voiceAnnouncements = true;
  bool _dailyReminder = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _themeMode = preferences.getString('profile_theme') == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      _timerSounds = preferences.getBool('settings_timer_sounds') ?? true;
      _voiceAnnouncements =
          preferences.getBool('settings_voice_announcements') ?? true;
      _dailyReminder =
          preferences.getBool('profile_reminder_enabled') ?? false;
    });
  }

  Future<void> _saveSetting(String key, Object value) async {
    final preferences = await SharedPreferences.getInstance();
    if (value is bool) {
      await preferences.setBool(key, value);
    } else if (value is String) {
      await preferences.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text(
            'Settings',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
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
                final mode = selection.first;
                setState(() => _themeMode = mode);
                _saveSetting(
                  'profile_theme',
                  mode == ThemeMode.dark ? 'dark' : 'light',
                );
                widget.onThemeChanged(mode);
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Notifications',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _SettingsToggle(
            icon: Icons.volume_up_rounded,
            title: 'Timer sounds',
            subtitle: 'Play interval and completion sounds',
            value: _timerSounds,
            onChanged: (value) {
              setState(() => _timerSounds = value);
              _saveSetting('settings_timer_sounds', value);
            },
          ),
          const SizedBox(height: 10),
          _SettingsToggle(
            icon: Icons.record_voice_over_rounded,
            title: 'Voice announcements',
            subtitle: 'Speak workout and rest instructions',
            value: _voiceAnnouncements,
            onChanged: (value) {
              setState(() => _voiceAnnouncements = value);
              _saveSetting('settings_voice_announcements', value);
            },
          ),
          const SizedBox(height: 10),
          _SettingsToggle(
            icon: Icons.notifications_active_outlined,
            title: 'Daily workout reminder',
            subtitle: 'Send a reminder at your chosen time',
            value: _dailyReminder,
            onChanged: (value) {
              setState(() => _dailyReminder = value);
              _saveSetting('profile_reminder_enabled', value);
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  const _SettingsToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon, color: const Color(0xFFFFA94D)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        activeThumbColor: const Color(0xFFFFA94D),
      ),
    );
  }
}
