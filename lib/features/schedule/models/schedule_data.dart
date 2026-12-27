enum ScheduleType {
  normal,
  partTime,
}

class ScheduleData {
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String title;

  // 予定の種類
  final ScheduleType type;

  // 移動時間（分）
  final int travelTimeMinutes;
  final String repeat;
  final String calendar;

  const ScheduleData({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.title,
    required this.type,
    required this.travelTimeMinutes,
    this.repeat = 'しない',
    this.calendar = '自宅',
  });

  int get startMinutes {
    return startHour * 60 + startMinute;
  }

  int get endMinutes {
    return endHour * 60 + endMinute;
  }

  int get departureMinutes {
    return startMinutes - travelTimeMinutes;
  }

  String get startTime {
    return '${startHour.toString().padLeft(2, '0')}:'
        '${startMinute.toString().padLeft(2, '0')}';
  }

  String get endTime {
    return '${endHour.toString().padLeft(2, '0')}:'
        '${endMinute.toString().padLeft(2, '0')}';
  }

  String get departureTime {
    var hour = departureMinutes ~/ 60;
    var minute = departureMinutes % 60;

    if (minute < 0) {
      hour -= 1;
      minute += 60;
    }

    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  // JSONに変換
  Map<String, dynamic> toJson() {
    return {
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
      'title': title,
      'type': type.name,
      'travelTimeMinutes': travelTimeMinutes,
      'repeat': repeat,
      'calendar': calendar,
    };
  }

  // JSONからScheduleDataを作成
  factory ScheduleData.fromJson(
    Map<String, dynamic> json,
  ) {
    final typeName =
        json['type'] as String?;

    final type =
        ScheduleType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => ScheduleType.normal,
    );

    return ScheduleData(
      startHour:
          json['startHour'] as int,

      startMinute:
          json['startMinute'] as int,

      endHour:
          json['endHour'] as int,

      endMinute:
          json['endMinute'] as int,

      title:
          json['title'] as String,

      type:
          type,

      travelTimeMinutes:
          json['travelTimeMinutes'] as int? ??
          0,
      repeat: json['repeat'] as String? ?? 'しない',
      calendar: json['calendar'] as String? ?? '自宅',
    );
  }
}
