import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/quote.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final bool isWildcard;
  final AppUser user;
  final VoidCallback onTap;
  final VoidCallback onToggleFav;
  final VoidCallback onShare;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.user,
    required this.onTap,
    required this.onToggleFav,
    required this.onShare,
    this.isWildcard = false,
  });

  @override
  Widget build(BuildContext context) {
    final author = authors.firstWhere((a) => a.id == quote.authorId);
    final category = categories.firstWhere((c) => c.id == quote.cats.first);
    final liked = user.favorites.contains(quote.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: isWildcard ? AppColors.duskPale : AppColors.mossPale,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${category.icon} ${category.name}'.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: isWildcard ? AppColors.dusk : AppColors.moss,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '"${quote.text}"',
              style: GoogleFonts.lora(fontSize: 17, height: 1.4, color: AppColors.ink),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '— ${author.name}',
                  style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: onToggleFav,
                      child: Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: liked ? AppColors.danger : AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onShare,
                      child: const Icon(Icons.ios_share, size: 16, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ],
            ),
            if (isWildcard) ...[
              const SizedBox(height: 8),
              const Text(
                'Outside your usual picks — a little discovery.',
                style: TextStyle(fontSize: 11, color: AppColors.dusk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}