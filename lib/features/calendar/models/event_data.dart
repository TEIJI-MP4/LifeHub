enum RepeatType {
  none,
  daily,
  weekly,
  monthly,
}

class EventData {
  final String id;
  final String title;
  final DateTime date;
  final String? startTime;
  final RepeatType repeatType;
  final String category;

  const EventData({
    required this.id,
    required this.title,
    required this.date,
    this.startTime,
    this.repeatType = RepeatType.none,
    this.category = 'プライベート',
  });

  bool occursOn(DateTime target) {
    final sameDate =
        date.year == target.year &&
        date.month == target.month &&
        date.day == target.day;

    if (sameDate) {
      return true;
    }

    switch (repeatType) {
      case RepeatType.none:
        return false;

      case RepeatType.daily:
        return target.isAfter(date);

      case RepeatType.weekly:
        return target.isAfter(date) &&
            target.weekday == date.weekday;

      case RepeatType.monthly:
        return target.isAfter(date) &&
            target.day == date.day;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'repeatType': repeatType.name,
      'category': category,
    };
  }

  factory EventData.fromJson(
    Map<String, dynamic> json,
  ) {
    return EventData(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(
        json['date'] as String,
      ),
      startTime:
          json['startTime'] as String?,
      category: json['category'] as String? ?? 'プライベート',
      repeatType: RepeatType.values.firstWhere(
        (type) =>
            type.name == json['repeatType'],
        orElse: () => RepeatType.none,
      ),
    );
  }
}
