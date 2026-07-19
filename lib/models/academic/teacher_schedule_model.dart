int _toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

class TeacherOption {
  final int id;
  final String name;

  const TeacherOption({required this.id, required this.name});

  factory TeacherOption.fromJson(Map<String, dynamic> json) {
    return TeacherOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class TeacherSchedulePeriod {
  final String day;
  final String className;
  final String sectionName;
  final String subject;
  final String teacher;
  final String? startTime;
  final String? endTime;
  final String? classRoom;

  const TeacherSchedulePeriod({
    required this.day,
    required this.className,
    required this.sectionName,
    required this.subject,
    required this.teacher,
    required this.startTime,
    required this.endTime,
    required this.classRoom,
  });

  factory TeacherSchedulePeriod.fromJson(Map<String, dynamic> json) {
    return TeacherSchedulePeriod(
      day: _toStr(json['day']),
      className: _toStr(json['class'], '—'),
      sectionName: _toStr(json['section']),
      subject: _toStr(json['subject'], '—'),
      teacher: _toStr(json['teacher'], '—'),
      startTime: json['start_time'] == null ? null : _toStr(json['start_time']),
      endTime: json['end_time'] == null ? null : _toStr(json['end_time']),
      classRoom: json['class_room'] == null ? null : _toStr(json['class_room']),
    );
  }
}

class TeacherScheduleRow {
  final String? startTime;
  final String? endTime;

  /// day name -> period (nullable, e.g. {"Sunday": TeacherSchedulePeriod?}).
  final Map<String, TeacherSchedulePeriod?> byDay;

  const TeacherScheduleRow({
    required this.startTime,
    required this.endTime,
    required this.byDay,
  });

  factory TeacherScheduleRow.fromJson(
    Map<String, dynamic> json,
    List<String> days,
  ) {
    final byDay = <String, TeacherSchedulePeriod?>{};
    for (final day in days) {
      final raw = json[day];
      byDay[day] = (raw is Map<String, dynamic>)
          ? TeacherSchedulePeriod.fromJson(raw)
          : null;
    }
    return TeacherScheduleRow(
      startTime: json['start_time'] == null ? null : _toStr(json['start_time']),
      endTime: json['end_time'] == null ? null : _toStr(json['end_time']),
      byDay: byDay,
    );
  }
}

class TeacherScheduleGrid {
  final bool hasSchedule;
  final List<String> days;
  final List<TeacherScheduleRow> rows;

  const TeacherScheduleGrid({
    required this.hasSchedule,
    required this.days,
    required this.rows,
  });

  factory TeacherScheduleGrid.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final days = <String>[];
    if (rawDays is List) {
      for (final d in rawDays) {
        days.add(d.toString());
      }
    }

    final rawGrid = json['grid'];
    final rows = <TeacherScheduleRow>[];
    if (rawGrid is List) {
      for (final item in rawGrid) {
        if (item is Map<String, dynamic>) {
          rows.add(TeacherScheduleRow.fromJson(item, days));
        }
      }
    }

    return TeacherScheduleGrid(
      hasSchedule: json['has_schedule'] == true,
      days: days,
      rows: rows,
    );
  }

  factory TeacherScheduleGrid.empty() {
    return const TeacherScheduleGrid(hasSchedule: false, days: [], rows: []);
  }
}