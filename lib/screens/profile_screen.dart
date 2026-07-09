import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import 'onboarding/auth_screen.dart';
import 'onboarding/preference_picker_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _dailyReminder = true;
  bool _darkMode = false;
  bool _audioAutoplay = false;

  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can log back in anytime.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // close dialog
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (route) => false, // clears the whole nav stack
              );
            },
            child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.user.name, style: const TextStyle(fontSize: 24, fontFamily: 'serif')),
          const SizedBox(height: 4),
          Text(
            '🌱 ${widget.user.streak}-day bloom streak · Level: Seedling',
            style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _Badge(text: 'First quote saved'),
              _Badge(text: '3-day streak'),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'YOUR PREFERENCES',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: categories.map((c) {
              final selected = widget.user.prefs.contains(c.id);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? AppColors.moss : Colors.white,
                  border: Border.all(color: selected ? AppColors.moss : AppColors.line),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${c.icon} ${c.name}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.inkSoft,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PreferencePickerScreen(user: widget.user),
                  ),
                ).then((_) => setState(() {})); // refresh chips on return
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.moss,
                side: const BorderSide(color: AppColors.moss),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Edit preferences'),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'SETTINGS',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
          ),
          _settingsRow(
            'Daily reminder (8:00 PM)',
            _dailyReminder,
                (v) => setState(() => _dailyReminder = v),
          ),
          _settingsRow(
            'Dark mode',
            _darkMode,
                (v) => setState(() => _darkMode = v),
          ),
          _settingsRow(
            'Audio auto-play',
            _audioAutoplay,
                (v) => setState(() => _audioAutoplay = v),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Log out'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13.5)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.moss,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.duskPale,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.dusk),
      ),
    );
  }
}