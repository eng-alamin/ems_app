int _toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString());
}

String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

String? _toNullableStr(dynamic value) {
  if (value == null) return null;
  final result = value.toString();
  return result.isEmpty ? null : result;
}

class ClassSectionOption {
  final int id;
  final String name;

  const ClassSectionOption({
    required this.id,
    required this.name,
  });

  factory ClassSectionOption.fromJson(Map<String, dynamic> json) {
    return ClassSectionOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class ClassOption {
  final int id;
  final String name;
  final List<ClassSectionOption> sections;

  const ClassOption({
    required this.id,
    required this.name,
    required this.sections,
  });

  factory ClassOption.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    final sections = <ClassSectionOption>[];

    if (rawSections is List) {
      for (final item in rawSections) {
        if (item is Map<String, dynamic>) {
          sections.add(ClassSectionOption.fromJson(item));
        }
      }
    }

    return ClassOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      sections: sections,
    );
  }
}

class SubjectOption {
  final int id;
  final String name;

  const SubjectOption({
    required this.id,
    required this.name,
  });

  factory SubjectOption.fromJson(Map<String, dynamic> json) {
    return SubjectOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class TeacherOption {
  final int id;
  final String name;

  const TeacherOption({
    required this.id,
    required this.name,
  });

  factory TeacherOption.fromJson(Map<String, dynamic> json) {
    return TeacherOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class ClassAssignFormData {
  final List<ClassOption> classes;
  final List<SubjectOption> subjects;
  final List<TeacherOption> teachers;

  const ClassAssignFormData({
    required this.classes,
    required this.subjects,
    required this.teachers,
  });

  factory ClassAssignFormData.fromJson(Map<String, dynamic> json) {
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

    return ClassAssignFormData(
      classes: parseList(json['classes'], ClassOption.fromJson),
      subjects: parseList(json['subjects'], SubjectOption.fromJson),
      teachers: parseList(json['teachers'], TeacherOption.fromJson),
    );
  }
}

class ClassAssignDetailModel {
  final int? subjectId;
  final String subjectName;
  final int? teacherId;
  final String? teacherName;

  const ClassAssignDetailModel({
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
  });

  factory ClassAssignDetailModel.fromJson(Map<String, dynamic> json) {
    final subject = json['subject'];
    final teacher = json['teacher'];

    return ClassAssignDetailModel(
      subjectId: _toNullableInt(json['subject_id']),
      subjectName:
          subject is Map<String, dynamic> ? _toStr(subject['name']) : '',
      teacherId: _toNullableInt(json['teacher_id']),
      teacherName:
          teacher is Map<String, dynamic> ? _toNullableStr(teacher['name']) : null,
    );
  }
}

class ClassAssignModel {
  final int id;
  final int classId;
  final String className;
  final int? sectionId;
  final String? sectionName;
  final List<ClassAssignDetailModel> details;

  const ClassAssignModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    required this.details,
  });

  factory ClassAssignModel.fromJson(Map<String, dynamic> json) {
    final academicClass = json['class'];
    final section = json['section'];

    final rawDetails = json['details'];
    final details = <ClassAssignDetailModel>[];

    if (rawDetails is List) {
      for (final item in rawDetails) {
        if (item is Map<String, dynamic>) {
          details.add(ClassAssignDetailModel.fromJson(item));
        }
      }
    }

    return ClassAssignModel(
      id: _toInt(json['id']),
      classId: _toInt(json['class_id']),
      className:
          academicClass is Map<String, dynamic> ? _toStr(academicClass['name']) : '',
      sectionId: _toNullableInt(json['section_id']),
      sectionName:
          section is Map<String, dynamic> ? _toNullableStr(section['name']) : null,
      details: details,
    );
  }
}