class Task {
  int? id;
  String? title;
  String? description;
  int? categoryId;
  bool isCompleted;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    this.isCompleted = false,
  });

  factory Task.fromMap(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    categoryId: json['category_id'],
    isCompleted: json['is_completed'] == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'category_id': categoryId,
    'is_completed': isCompleted ? 1 : 0,
  };
}
