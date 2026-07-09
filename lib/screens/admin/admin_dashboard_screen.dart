import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';

class AdminDashboardScreen extends StatelessWidget {
  final void Function(int index) onNavigate;
  const AdminDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final publishedCount = quotes.where((q) => q.status == 'Published').length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Dashboard', style: TextStyle(fontSize: 22, fontFamily: 'serif')),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _metric('${categories.length}', 'Categories', () => onNavigate(1)),
            _metric('${authors.length}', 'Authors', () => onNavigate(2)),
            _metric('${quotes.length}', 'Quotes', () => onNavigate(3)),
            _metric('$publishedCount', 'Published', () => onNavigate(3)),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'QUOTES PER CATEGORY',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: categories.map((c) {
              final count = quotes.where((q) => q.cats.contains(c.id)).length;
              final pct = quotes.isEmpty ? 0 : ((count / quotes.length) * 100).round();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.line)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${c.icon} ${c.name}', style: const TextStyle(fontSize: 13)),
                    Text(
                      '$count quotes · $pct%',
                      style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _metric(String value, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'serif'),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: const TextStyle(fontSize: 11, color: AppColors.inkSoft, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}