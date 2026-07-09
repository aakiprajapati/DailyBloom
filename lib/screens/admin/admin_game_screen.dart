import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';

class AdminGameScreen extends StatelessWidget {
  const AdminGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final published = quotes.where((q) => q.status == 'Published').toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Game content', style: TextStyle(fontSize: 22, fontFamily: 'serif')),
          const SizedBox(height: 10),
          const Text(
            'Quote Quest questions are generated from your published quotes automatically — '
                '4 random authors as distractors for "Guess the author," and a blanked keyword for '
                '"Complete the quote." A future iteration could let admins hand-author distractor '
                'options here for trickier levels.',
            style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft, height: 1.5),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: published.isEmpty
                ? const Center(
              child: Text(
                'No published quotes yet — publish some in the Quotes tab to enable Quote Quest.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
              ),
            )
                : ListView.builder(
              itemCount: published.length,
              itemBuilder: (context, index) {
                final q = published[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.text.length > 90 ? '${q.text.substring(0, 90)}…' : q.text,
                        style: const TextStyle(fontSize: 13, fontFamily: 'serif'),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: const [
                          _ModeTag('Guess author'),
                          _ModeTag('Complete the quote'),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTag extends StatelessWidget {
  final String label;
  const _ModeTag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.duskPale,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.dusk),
      ),
    );
  }
}