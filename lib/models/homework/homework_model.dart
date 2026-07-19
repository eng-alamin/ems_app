import '../../config/api_config.dart';

int? _toIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString());
}

int _toInt(dynamic value, [int fallback = 0]) => _toIntOrNull(value) ?? fallback;

String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

String? _toStrOrNull(dynamic value) {
  if (value == null) return null;
  final str = value.toString();
  return str.isEmpty ? null : str;
}

bool _toBool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value.toString() == '1' || value.toString().toLowerCase() == 'true';
}

const List<String> kHomeworkStatuses = ['draft', 'published', 'closed'];

/// Sentinel value ekta "All Sections" option represent korar jonno.
/// Backend-e ei value pathano hoy na — form logic-e শুধু UI-তে use hoy.
const int kAllSectionsOptionId = -1;

class HomeworkModel {
  final int id;
  final int classId;
  final String? className;
  final int? sectionId;
  final String? sectionName;
  final int subjectId;
  final String? subjectName;
  final int? teacherId;
  final String? teacherName;

  final String title;
  final String description;
  final String homeworkDate;
  final String submissionDate;

  final bool publishedLater;
  final String? scheduleDate;

  final String? attachment;
  final bool sendSms;
  final String status;

  const HomeworkModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.title,
    required this.description,
    required this.homeworkDate,
    required this.submissionDate,
    required this.publishedLater,
    required this.scheduleDate,
    required this.attachment,
    required this.sendSms,
    required this.status,
  });

  /// Backend attachment field-e relative storage path thake (e.g. "homeworks/abc.pdf"),
  /// full URL na. Download/preview link banate ei getter use koro.
  String? get attachmentUrl {
    if (attachment == null || attachment!.isEmpty) return null;
    if (attachment!.startsWith('http://') || attachment!.startsWith('https://')) {
      return attachment;
    }
    return '${ApiConfig.storageBaseUrl}/storage/$attachment';
  }

  /// Attachment-er filename UI-te dekhanor jonno (path theke last part).
  String? get attachmentFileName {
    if (attachment == null || attachment!.isEmpty) return null;
    final parts = attachment!.split('/');
    return parts.isNotEmpty ? parts.last : attachment;
  }

  String get statusLabel => status[0].toUpperCase() + status.substring(1);

  factory HomeworkModel.fromJson(Map<String, dynamic> json) {
    final classData = json['class'];
    final sectionData = json['section'];
    final subjectData = json['subject'];
    final teacherData = json['teacher'];

    return HomeworkModel(
      id: _toInt(json['id']),
      classId: _toInt(json['class_id']),
      className: (classData is Map<String, dynamic>) ? _toStrOrNull(classData['name']) : null,
      sectionId: _toIntOrNull(json['section_id']),
      sectionName: (sectionData is Map<String, dynamic>) ? _toStrOrNull(sectionData['name']) : null,
      subjectId: _toInt(json['subject_id']),
      subjectName: (subjectData is Map<String, dynamic>) ? _toStrOrNull(subjectData['name']) : null,
      teacherId: _toIntOrNull(json['teacher_id']),
      teacherName: (teacherData is Map<String, dynamic>) ? _toStrOrNull(teacherData['name']) : null,
      title: _toStr(json['title']),
      description: _toStr(json['description']),
      homeworkDate: _toStr(json['homework_date']),
      submissionDate: _toStr(json['submission_date']),
      publishedLater: _toBool(json['published_later']),
      scheduleDate: _toStrOrNull(json['schedule_date']),
      attachment: _toStrOrNull(json['attachment']),
      sendSms: _toBool(json['send_sms']),
      status: _toStr(json['status'], 'published'),
    );
  }
}

class HomeworkPaginatedResult {
  final List<HomeworkModel> homeworks;
  final int currentPage;
  final int lastPage;
  final int total;

  const HomeworkPaginatedResult({
    required this.homeworks,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

/// Add/Edit form-er dropdown-e use howa generic (id, name) option.
class HomeworkOption {
  final int id;
  final String name;

  const HomeworkOption({required this.id, required this.name});

  factory HomeworkOption.fromJson(Map<String, dynamic> json) {
    return HomeworkOption(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

/// `GET /homeworks/form-data` theke asha shob dropdown data.
class HomeworkFormData {
  final List<HomeworkOption> classes;
  final List<HomeworkOption> teachers;
  final List<HomeworkOption> sections;
  final List<HomeworkOption> subjects;

  const HomeworkFormData({
    required this.classes,
    required this.teachers,
    required this.sections,
    required this.subjects,
  });

  factory HomeworkFormData.fromJson(Map<String, dynamic> json) {
    List<HomeworkOption> parseList(dynamic raw) {
      if (raw is! List) return [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(HomeworkOption.fromJson)
          .toList();
    }

    return HomeworkFormData(
      classes: parseList(json['classes']),
      teachers: parseList(json['teachers']),
      sections: parseList(json['sections']),
      subjects: parseList(json['subjects']),
    );
  }

  static const empty = HomeworkFormData(
    classes: [],
    teachers: [],
    sections: [],
    subjects: [],
  );
}