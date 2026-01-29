class Category {
  int? id;
  String? name;
  int? taskCount;
  Category({this.id, required this.name, this.taskCount = 0});

  factory Category.fromMap(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      taskCount: json['task_count'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}
