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

class ParentModel {
  final int id;
  final int userId;
  final String name;
  final String? relation;
  final String? fatherName;
  final String? motherName;
  final String? occupation;
  final String? income;
  final String? education;
  final String mobile;
  final String? email;
  final String? address;
  final String? photo;
  final String username;
  final int studentCount;

  const ParentModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.relation,
    required this.fatherName,
    required this.motherName,
    required this.occupation,
    required this.income,
    required this.education,
    required this.mobile,
    required this.email,
    required this.address,
    required this.photo,
    required this.username,
    required this.studentCount,
  });

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    final students = json['students'];
    final studentCount = (students is List) ? students.length : 0;

    final user = json['user'];
    final username = (user is Map<String, dynamic>)
        ? _toStr(user['username'])
        : _toStr(json['username']);

    return ParentModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      name: _toStr(json['name']),
      relation: _toStrOrNull(json['relation']),
      fatherName: _toStrOrNull(json['father_name']),
      motherName: _toStrOrNull(json['mother_name']),
      occupation: _toStrOrNull(json['occupation']),
      income: _toStrOrNull(json['income']),
      education: _toStrOrNull(json['education']),
      mobile: _toStr(json['mobile']),
      email: _toStrOrNull(json['email']),
      address: _toStrOrNull(json['address']),
      photo: _toStrOrNull(json['photo']),
      username: username,
      studentCount: studentCount,
    );
  }
}

class ParentPaginatedResult {
  final List<ParentModel> parents;
  final int currentPage;
  final int lastPage;
  final int total;

  const ParentPaginatedResult({
    required this.parents,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}