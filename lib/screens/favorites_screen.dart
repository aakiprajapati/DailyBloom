import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../widgets/quote_cart.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final AppUser user;
  const FavoritesScreen({super.key, required this.user});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  void _toggleFav(int quoteId) {
    setState(() {
      if (widget.user.favorites.contains(quoteId)) {
        widget.user.favorites.remove(quoteId);
      } else {
        widget.user.favorites.add(quoteId);
      }
    });
  }

  void _shareToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shareable image generated (mock).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favQuotes = quotes.where((q) => widget.user.favorites.contains(q.id)).toList();

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Saved quotes', style: TextStyle(fontSize: 20)),
          ),
        ),
        Expanded(
          child: favQuotes.isEmpty
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'Nothing saved yet. Tap the heart on a quote you love.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
              ),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: favQuotes.length,
            itemBuilder: (context, index) {
              final q = favQuotes[index];
              return QuoteCard(
                quote: q,
                user: widget.user,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(user: widget.user, quoteId: q.id),
                    ),
                  );
                },
                onToggleFav: () => _toggleFav(q.id),
                onShare: _shareToast,
              );
            },
          ),
        ),
      ],
    );
  }
}