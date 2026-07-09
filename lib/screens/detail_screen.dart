import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';

class DetailScreen extends StatefulWidget {
  final AppUser user;
  final int quoteId;
  const DetailScreen({super.key, required this.user, required this.quoteId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();

    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(String audioPath) async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      // path is relative to the assets/ folder, e.g. 'audio/marcus_1.mp3'
      await _player.play(AssetSource(audioPath));
      setState(() => _isPlaying = true);
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final quote = quotes.firstWhere((q) => q.id == widget.quoteId);
    final author = authors.firstWhere((a) => a.id == quote.authorId);
    final isFav = widget.user.favorites.contains(quote.id);

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        foregroundColor: AppColors.ink,
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.danger : AppColors.inkSoft),
            onPressed: () {
              setState(() {
                if (isFav) {
                  widget.user.favorites.remove(quote.id);
                } else {
                  widget.user.favorites.add(quote.id);
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.inkSoft),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Shareable image generated (mock).')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: quote.img ? AppColors.mossPale : AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text(
                  '"${quote.text}"',
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    fontFamily: 'serif',
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(author.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(author.tag,
                  style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
              const SizedBox(height: 10),
              Text(author.bio,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.inkSoft)),
              const SizedBox(height: 24),

              if (quote.hasAudio) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _togglePlay(quote.audioPath!),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.moss,
                              ),
                              child: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              ),
                              child: Slider(
                                value: _position.inMilliseconds
                                    .toDouble()
                                    .clamp(0, _duration.inMilliseconds.toDouble() == 0
                                    ? 1
                                    : _duration.inMilliseconds.toDouble()),
                                min: 0,
                                max: _duration.inMilliseconds.toDouble() == 0
                                    ? 1
                                    : _duration.inMilliseconds.toDouble(),
                                activeColor: AppColors.moss,
                                inactiveColor: AppColors.line,
                                onChanged: (v) async {
                                  final pos = Duration(milliseconds: v.toInt());
                                  await _player.seek(pos);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 58),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_fmt(_position),
                                style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                            Text(_fmt(_duration),
                                style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else
                const Text(
                  'No narration available for this quote.',
                  style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontStyle: FontStyle.italic),
                ),
            ],
          ),
        ),
      ),
    );
  }
}