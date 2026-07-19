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

class ScheduleClassOption {
  final int id;
  final String name;

  const ScheduleClassOption({required this.id, required this.name});

  factory ScheduleClassOption.fromJson(Map<String, dynamic> json) {
    return ScheduleClassOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class ScheduleSectionOption {
  final int id;
  final String name;

  const ScheduleSectionOption({required this.id, required this.name});

  factory ScheduleSectionOption.fromJson(Map<String, dynamic> json) {
    return ScheduleSectionOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class ScheduleSubjectOption {
  final String name;
  final String defaultTeacher;

  const ScheduleSubjectOption({
    required this.name,
    required this.defaultTeacher,
  });

  factory ScheduleSubjectOption.fromJson(Map<String, dynamic> json) {
    return ScheduleSubjectOption(
      name: _toStr(json['name']),
      defaultTeacher: _toStr(json['default_teacher']),
    );
  }
}

class ScheduleTeacherOption {
  final String name;

  const ScheduleTeacherOption({required this.name});

  factory ScheduleTeacherOption.fromJson(Map<String, dynamic> json) {
    return ScheduleTeacherOption(name: _toStr(json['name']));
  }
}

class ClassScheduleFormData {
  final List<ScheduleSubjectOption> subjects;
  final List<ScheduleTeacherOption> teachers;

  const ClassScheduleFormData({
    required this.subjects,
    required this.teachers,
  });

  factory ClassScheduleFormData.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      final result = <T>[];
      if (raw is List) {
        for (final item in raw) {
          if (item is Map<String, dynamic>) {
            result.add(fromJson(item));
          }
        }
      }
      return result;
    }

    return ClassScheduleFormData(
      subjects: parseList(json['subjects'], ScheduleSubjectOption.fromJson),
      teachers: parseList(json['teachers'], ScheduleTeacherOption.fromJson),
    );
  }
}

class ScheduleRow {
  String subject;
  String teacher;
  String startTime;
  String endTime;
  String classRoom;

  ScheduleRow({
    required this.subject,
    required this.teacher,
    required this.startTime,
    required this.endTime,
    required this.classRoom,
  });

  factory ScheduleRow.empty() {
    return ScheduleRow(
      subject: '',
      teacher: '',
      startTime: '09:00',
      endTime: '10:00',
      classRoom: '',
    );
  }

  factory ScheduleRow.fromJson(Map<String, dynamic> json) {
    return ScheduleRow(
      subject: _toStr(json['subject']),
      teacher: _toStr(json['teacher']),
      startTime: _toStr(json['start_time'], '09:00'),
      endTime: _toStr(json['end_time'], '10:00'),
      classRoom: _toStr(json['class_room']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'teacher': teacher,
      'start_time': startTime,
      'end_time': endTime,
      'class_room': classRoom,
    };
  }
}

class DaySchedule {
  final bool exists;
  final List<ScheduleRow> rows;

  const DaySchedule({required this.exists, required this.rows});

  factory DaySchedule.fromJson(Map<String, dynamic> json) {
    final rawRows = json['rows'];
    final rows = <ScheduleRow>[];
    if (rawRows is List) {
      for (final item in rawRows) {
        if (item is Map<String, dynamic>) {
          rows.add(ScheduleRow.fromJson(item));
        }
      }
    }
    return DaySchedule(exists: json['exists'] == true, rows: rows);
  }
}

class WeekSchedule {
  final List<String> days;
  final Map<String, List<ScheduleRow>> week;

  const WeekSchedule({required this.days, required this.week});

  int get maxPeriods {
    var max = 0;
    for (final rows in week.values) {
      if (rows.length > max) max = rows.length;
    }
    return max;
  }

  factory WeekSchedule.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final days = <String>[];
    if (rawDays is List) {
      for (final d in rawDays) {
        days.add(d.toString());
      }
    }

    final rawWeek = json['week'];
    final week = <String, List<ScheduleRow>>{};
    if (rawWeek is Map<String, dynamic>) {
      rawWeek.forEach((day, rows) {
        final list = <ScheduleRow>[];
        if (rows is List) {
          for (final item in rows) {
            if (item is Map<String, dynamic>) {
              list.add(ScheduleRow.fromJson(item));
            }
          }
        }
        week[day] = list;
      });
    }

    return WeekSchedule(days: days, week: week);
  }
}