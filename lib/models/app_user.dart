class AppUser {
  String name;
  String email;
  List<int> prefs;
  List<int> favorites;
  int streak;
  int xp;
  int score;
  int gameStreak;

  AppUser({
    this.name = '',
    this.email = '',
    List<int>? prefs,
    List<int>? favorites,
    this.streak = 4,
    this.xp = 35,
    this.score = 0,
    this.gameStreak = 0,
  })  : prefs = prefs ?? [],
        favorites = favorites ?? [];
}