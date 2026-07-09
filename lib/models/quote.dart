class Quote {
  final int id;
  String text;
  int authorId;
  List<int> cats;
  bool img;
  String? audioPath;
  String status;

  Quote({
    required this.id,
    required this.text,
    required this.authorId,
    required this.cats,
    this.img = false,
    this.audioPath,
    this.status = 'Draft',
  });

  bool get hasAudio => audioPath != null;
}