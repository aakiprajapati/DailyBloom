import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/app_user.dart';
import '../main_shell.dart';

class PreferencePickerScreen extends StatefulWidget {
  final AppUser user;
  const PreferencePickerScreen({super.key, required this.user});

  @override
  State<PreferencePickerScreen> createState() => _PreferencePickerScreenState();
}

class _PreferencePickerScreenState extends State<PreferencePickerScreen> {
  void _toggle(int catId) {
    setState(() {
      if (widget.user.prefs.contains(catId)) {
        widget.user.prefs.remove(catId);
      } else {
        widget.user.prefs.add(catId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final published = categories.where((c) => c.status == 'Published').toList();
    final enough = widget.user.prefs.length >= 3;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What lifts you up?',
                style: GoogleFonts.lora(fontSize: 24, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pick at least 3 categories. Daily Bloom will lead with these — and still surprise you sometimes.',
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.4),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: published.map((c) {
                      final selected = widget.user.prefs.contains(c.id);
                      return GestureDetector(
                        onTap: () => _toggle(c.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.moss : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected ? AppColors.moss : AppColors.line,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '${c.icon} ${c.name}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppColors.inkSoft,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                enough
                    ? '${widget.user.prefs.length} selected — nice mix.'
                    : 'Select at least 3 to continue.',
                style: const TextStyle(fontSize: 11, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: enough
                      ? () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => MainShell(user: widget.user),
                        ),
                      );
                    }
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.moss,
                    disabledBackgroundColor: const Color(0xFFB9C4B4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}