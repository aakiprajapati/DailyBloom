import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/quote.dart';

enum GameMode { author, complete }

class GameScreen extends StatefulWidget {
  final AppUser user;
  const GameScreen({super.key, required this.user});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameMode _mode = GameMode.author;
  final _rand = Random();

  Quote? _currentQuote;
  String? _correctAnswer;
  List<String> _options = [];
  String? _selectedAnswer;
  bool _answered = false;
  String _feedback = '';
  bool _feedbackGood = false;

  final List<String> _fillDistractors = [
    'silence', 'courage', 'patience', 'wonder', 'shadow', 'light'
  ];

  @override
  void initState() {
    super.initState();
    _nextQuestion();
  }

  List<T> _pickRandom<T>(List<T> source, int n) {
    final copy = [...source];
    final out = <T>[];
    while (out.length < n && copy.isNotEmpty) {
      out.add(copy.removeAt(_rand.nextInt(copy.length)));
    }
    return out;
  }

  void _setMode(GameMode m) {
    setState(() {
      _mode = m;
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    final published = quotes.where((q) => q.status == 'Published').toList();
    if (published.length < 2) {
      setState(() {
        _currentQuote = null;
        _options = [];
        _feedback = '';
      });
      return;
    }

    final q = published[_rand.nextInt(published.length)];
    _answered = false;
    _selectedAnswer = null;
    _feedback = '';

    if (_mode == GameMode.author) {
      final correct = authors.firstWhere((a) => a.id == q.authorId);
      final distractors = _pickRandom(
        authors.where((a) => a.id != q.authorId).toList(),
        3,
      ).map((a) => a.name).toList();
      final opts = [...distractors, correct.name]..shuffle();
      setState(() {
        _currentQuote = q;
        _correctAnswer = correct.name;
        _options = opts;
      });
    } else {
      final words = q.text.split(' ');
      final blankIdx = max(1, min(words.length - 1, (words.length / 2).floor()));
      final answer = words[blankIdx].replaceAll(RegExp(r'[.,]'), '');
      final distractorPool = _fillDistractors
          .where((w) => w.toLowerCase() != answer.toLowerCase())
          .toList();
      final opts = [..._pickRandom(distractorPool, 3), answer]..shuffle();
      setState(() {
        _currentQuote = q;
        _correctAnswer = answer;
        _options = opts;
      });
    }
  }

  String _maskedPrompt() {
    if (_currentQuote == null) return '';
    if (_mode == GameMode.author) {
      return '"${_currentQuote!.text}" — who said this?';
    } else {
      final words = _currentQuote!.text.split(' ');
      final blankIdx = max(1, min(words.length - 1, (words.length / 2).floor()));
      final masked = [...words];
      masked[blankIdx] = '_____';
      return masked.join(' ');
    }
  }

  void _answer(String option) {
    if (_answered) return;
    final correct = option.toLowerCase() == _correctAnswer!.toLowerCase();
    setState(() {
      _answered = true;
      _selectedAnswer = option;
      if (correct) {
        widget.user.gameStreak++;
        final pts = 10 + widget.user.gameStreak * 2;
        widget.user.score += pts;
        widget.user.xp += pts;
        _feedback = '+$pts points — nicely done';
        _feedbackGood = true;
      } else {
        widget.user.gameStreak = 0;
        _feedback = 'Not quite — streak reset';
        _feedbackGood = false;
      }
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(_nextQuestion);
    });
  }

  ({String name, int xp}) _currentLevel() {
    final levels = [
      (name: 'Seedling', xp: 0),
      (name: 'Sprout', xp: 40),
      (name: 'Bloom', xp: 100),
      (name: 'Evergreen', xp: 200),
    ];
    var current = levels[0];
    for (final l in levels) {
      if (widget.user.xp >= l.xp) current = l;
    }
    return current;
  }

  ({String name, int xp}) _nextLevel() {
    final levels = [
      (name: 'Seedling', xp: 0),
      (name: 'Sprout', xp: 40),
      (name: 'Bloom', xp: 100),
      (name: 'Evergreen', xp: 200),
    ];
    final currentIdx = levels.indexWhere((l) => l.name == _currentLevel().name);
    return currentIdx < levels.length - 1 ? levels[currentIdx + 1] : levels[currentIdx];
  }

  @override
  Widget build(BuildContext context) {
    final level = _currentLevel();
    final next = _nextLevel();
    final span = (next.xp - level.xp) == 0 ? 1 : (next.xp - level.xp);
    final pct = ((widget.user.xp - level.xp) / span).clamp(0.0, 1.0);
    final xpLeft = max(0, next.xp - widget.user.xp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quote Quest', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statText('Score', '${widget.user.score}'),
                  _statText('Streak', '${widget.user.gameStreak}'),
                  _statText('Level', level.name),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(child: _modeButton('Guess author', GameMode.author)),
              const SizedBox(width: 8),
              Expanded(child: _modeButton('Complete it', GameMode.complete)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentQuote == null
                      ? 'Add at least 2 published quotes in Admin to play.'
                      : _maskedPrompt(),
                  style: const TextStyle(fontSize: 18, height: 1.4, fontFamily: 'serif'),
                ),
                const SizedBox(height: 18),
                ..._options.map((opt) => _optionButton(opt)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 18,
                  child: Text(
                    _feedback,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _feedbackGood ? AppColors.mossDark : AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Next level in $xpLeft XP', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  backgroundColor: AppColors.line,
                  valueColor: const AlwaysStoppedAnimation(AppColors.amber),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statText(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _modeButton(String label, GameMode mode) {
    final active = _mode == mode;
    return GestureDetector(
      onTap: () => _setMode(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.dusk : Colors.white,
          border: Border.all(color: active ? AppColors.dusk : AppColors.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: active ? Colors.white : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }

  Widget _optionButton(String opt) {
    Color borderColor = AppColors.line;
    Color bgColor = Colors.white;
    Color textColor = AppColors.ink;

    if (_answered) {
      if (opt.toLowerCase() == _correctAnswer!.toLowerCase()) {
        borderColor = AppColors.moss;
        bgColor = AppColors.mossPale;
        textColor = AppColors.mossDark;
      } else if (opt == _selectedAnswer) {
        borderColor = AppColors.danger;
        bgColor = const Color(0xFFFBE8E5);
        textColor = AppColors.danger;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GestureDetector(
        onTap: () => _answer(opt),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            opt,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
          ),
        ),
      ),
    );
  }
}