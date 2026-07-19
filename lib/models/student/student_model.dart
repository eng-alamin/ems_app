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

/// Web admin panel (Livewire)-e ja status option gula ache, oi exact list.
/// Backend validation-er sathe mile thakte hobe.
const List<String> kStudentStatuses = [
  'active',
  'inactive',
  'graduated',
  'transferred',
  'dropped_out',
];

class StudentModel {
  final int id;
  final int userId;
  final String studentId;
  final String? registrationNo;
  final String? rollNo;
  final String name;
  final String? gender;
  final String status;
  final String? photo;
  final int? classId;
  final String? className;
  final int? sectionId;
  final String? sectionName;
  final String? guardianName;
  final String username;

  const StudentModel({
    required this.id,
    required this.userId,
    required this.studentId,
    required this.registrationNo,
    required this.rollNo,
    required this.name,
    required this.gender,
    required this.status,
    required this.photo,
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    required this.guardianName,
    required this.username,
  });

  /// Parent module-er moto ekhane-o `photo` field backend-e relative
  /// storage path (e.g. "students/abc.jpg") hishebe save thake, full URL na.
  /// Direct NetworkImage-e `photo` na diye এই getter use koro.
  String? get photoUrl {
    if (photo == null || photo!.isEmpty) return null;
    if (photo!.startsWith('http://') || photo!.startsWith('https://')) {
      return photo;
    }
    return '${ApiConfig.storageBaseUrl}/storage/$photo';
  }

  String get statusLabel => status.replaceAll('_', ' ');

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    final classData = json['class'];
    final sectionData = json['section'];
    final user = json['user'];
    final guardians = json['guardians'];

    String? firstGuardianName;
    if (guardians is List && guardians.isNotEmpty) {
      final first = guardians.first;
      if (first is Map<String, dynamic>) {
        firstGuardianName = _toStrOrNull(first['name']);
      }
    }

    return StudentModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      studentId: _toStr(json['student_id']),
      registrationNo: _toStrOrNull(json['registration_no']),
      rollNo: _toStrOrNull(json['roll_no']),
      name: _toStr(json['name']),
      gender: _toStrOrNull(json['gender']),
      status: _toStr(json['status'], 'active'),
      photo: _toStrOrNull(json['photo']),
      classId: (classData is Map<String, dynamic>) ? _toIntOrNull(classData['id']) : null,
      className: (classData is Map<String, dynamic>) ? _toStrOrNull(classData['name']) : null,
      sectionId: (sectionData is Map<String, dynamic>) ? _toIntOrNull(sectionData['id']) : null,
      sectionName: (sectionData is Map<String, dynamic>) ? _toStrOrNull(sectionData['name']) : null,
      guardianName: firstGuardianName,
      username: (user is Map<String, dynamic>) ? _toStr(user['username']) : '',
    );
  }
}

class StudentPaginatedResult {
  final List<StudentModel> students;
  final int currentPage;
  final int lastPage;
  final int total;

  const StudentPaginatedResult({
    required this.students,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}