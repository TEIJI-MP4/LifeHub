class TodoData {
  final String title;

  bool isCompleted;

  DateTime? deadline;

  TodoData({
    required this.title,

    this.isCompleted = false,

    this.deadline,
  });

  factory TodoData.fromJson(
    Map<String, dynamic> json,
  ) {
    return TodoData(
      title: json['title'],

      isCompleted:
          json['isCompleted'] ?? false,

      deadline:
          json['deadline'] != null
              ? DateTime.tryParse(
                  json['deadline'],
                )
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,

      'isCompleted': isCompleted,

      'deadline':
          deadline?.toIso8601String(),
    };
  }
}
