import '../models/category.dart';
import '../models/author.dart';
import '../models/quote.dart';

final List<Category> categories = [
  Category(id: 1, name: 'Motivation', icon: '🔥', desc: 'Get up and go.'),
  Category(id: 2, name: 'Mindfulness', icon: '🧘', desc: 'Presence and breath.'),
  Category(id: 3, name: 'Love', icon: '💛', desc: 'Connection and warmth.'),
  Category(id: 4, name: 'Stoicism', icon: '⛰', desc: 'Calm under pressure.'),
  Category(id: 5, name: 'Healing', icon: '🌿', desc: 'Grief and recovery.'),
  Category(id: 6, name: 'Humor', icon: '😄', desc: 'A lighter outlook.'),
];

final List<Author> authors = [
  Author(id: 1, name: 'Marcus Aurelius', tag: 'Stoic philosopher', bio: 'Roman emperor and Stoic philosopher, author of Meditations.'),
  Author(id: 2, name: 'Maya Angelou', tag: 'Poet & memoirist', bio: 'American poet and civil rights figure known for lyrical resilience.'),
  Author(id: 3, name: 'Thich Nhat Hanh', tag: 'Zen teacher', bio: 'Vietnamese Zen monk and mindfulness teacher.'),
  Author(id: 4, name: 'Rumi', tag: 'Sufi poet', bio: '13th-century Persian poet of love and longing.'),
  Author(id: 5, name: 'Anonymous', tag: 'Folk wisdom', bio: 'Wisdom passed down without a single owner.'),
];

// NOTE: rename these two paths to match whatever you actually named your
// two uploaded mp3 files inside assets/audio/
final List<Quote> quotes = [
  Quote(id: 1, text: 'You have power over your mind, not outside events. Realize this, and you will find strength.', authorId: 1, cats: [4], img: true, audioPath: 'audio/aboutyou.mp3', status: 'Published'),
  Quote(id: 2, text: 'Breathing in, I calm my body. Breathing out, I smile.', authorId: 3, cats: [2], img: true, audioPath: 'audio/cominguproses.mp3', status: 'Published'),
  Quote(id: 3, text: 'We may encounter many defeats but we must not be defeated.', authorId: 2, cats: [1, 5], img: true, audioPath: null, status: 'Published'),
  Quote(id: 4, text: 'Let yourself be silently drawn by the strange pull of what you really love.', authorId: 4, cats: [3], img: true, audioPath: null, status: 'Published'),
  Quote(id: 5, text: 'The best time to plant a tree was twenty years ago. The second best time is now.', authorId: 5, cats: [1], img: false, audioPath: null, status: 'Published'),
  Quote(id: 6, text: 'Do every act of your life as if it were the last act of your life.', authorId: 1, cats: [4, 1], img: true, audioPath: null, status: 'Draft'),
  Quote(id: 7, text: 'Laughter is the shortest distance between two people.', authorId: 5, cats: [6], img: false, audioPath: null, status: 'Published'),
];

int nextQuoteId = 100;
int nextCategoryId = 100;
int nextAuthorId = 100;

// ---------------- Category CRUD helpers ----------------
void addCategory(Category c) => categories.add(c);

void updateCategoryFields(
    int id, {
      required String name,
      required String icon,
      required String desc,
      required String status,
    }) {
  final c = categories.firstWhere((c) => c.id == id);
  c.name = name;
  c.icon = icon;
  c.desc = desc;
  c.status = status;
}

void deleteCategoryById(int id) {
  categories.removeWhere((c) => c.id == id);
  for (final q in quotes) {
    q.cats.removeWhere((cid) => cid == id);
  }
}

// ---------------- Author CRUD helpers ----------------
void addAuthor(Author a) => authors.add(a);

void updateAuthorFields(
    int id, {
      required String name,
      required String tag,
      required String bio,
    }) {
  final a = authors.firstWhere((a) => a.id == id);
  a.name = name;
  a.tag = tag;
  a.bio = bio;
}

bool authorInUse(int id) => quotes.any((q) => q.authorId == id);

void deleteAuthorById(int id) => authors.removeWhere((a) => a.id == id);

// ---------------- Quote CRUD helpers ----------------
void addQuote(Quote q) => quotes.add(q);

void deleteQuoteById(int id) => quotes.removeWhere((q) => q.id == id);