class Category {
  final int id;
  String name;
  String icon;
  String desc;
  String status;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.desc,
    this.status = 'Published',
  });
}