import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/quote.dart';
import '../widgets/quote_cart.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppUser user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _toggleFav(int quoteId) {
    setState(() {
      if (widget.user.favorites.contains(quoteId)) {
        widget.user.favorites.remove(quoteId);
      } else {
        widget.user.favorites.add(quoteId);
      }
    });
  }

  void _shareToast(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shareable image generated (mock).')),
    );
  }

  // Mirrors the prototype's mixed feed: every 3rd preferred quote,
  // interleave one wildcard (a quote outside the user's prefs).
  List<_FeedEntry> _buildFeed() {
    final published = quotes.where((q) => q.status == 'Published').toList();
    final preferred = published
        .where((q) => q.cats.any((c) => widget.user.prefs.contains(c)))
        .toList();
    final wildcards = published
        .where((q) => !q.cats.any((c) => widget.user.prefs.contains(c)))
        .toList();

    final mixed = <_FeedEntry>[];
    for (int i = 0; i < preferred.length; i++) {
      mixed.add(_FeedEntry(preferred[i], false));
      if (i % 3 == 2 && wildcards.isNotEmpty) {
        mixed.add(_FeedEntry(wildcards[i % wildcards.length], true));
      }
    }
    if (mixed.isEmpty) {
      mixed.addAll(wildcards.map((q) => _FeedEntry(q, true)));
    }
    return mixed;
  }

  @override
  Widget build(BuildContext context) {
    final feed = _buildFeed();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hello, ${widget.user.name.split(' ').first}',
                style: const TextStyle(fontSize: 20, fontFamily: 'serif'),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '🌱 ${widget.user.streak}-day bloom',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4A3313)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: feed.isEmpty
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'No published quotes yet. Add some from the Admin panel.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
              ),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: feed.length,
            itemBuilder: (context, index) {
              final entry = feed[index];
              return QuoteCard(
                quote: entry.quote,
                isWildcard: entry.isWildcard,
                user: widget.user,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(
                        user: widget.user,
                        quoteId: entry.quote.id,
                      ),
                    ),
                  );
                },
                onToggleFav: () => _toggleFav(entry.quote.id),
                onShare: () => _shareToast(context),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FeedEntry {
  final Quote quote;
  final bool isWildcard;
  _FeedEntry(this.quote, this.isWildcard);
}