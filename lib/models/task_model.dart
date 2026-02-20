class Task {
  int? id;
  String title;
  String description;
  String imagePath;
  String location;
  int isCompleted;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.location,
    this.isCompleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'location': location,
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      imagePath: map['imagePath'],
      location: map['location'],
      isCompleted: map['isCompleted'],
    );
  }
}
