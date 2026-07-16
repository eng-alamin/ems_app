int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

String? _toNullableStr(dynamic value) {
  if (value == null) return null;
  final str = value.toString();
  return str.isEmpty ? null : str;
}

/// Nested "designation" / "department" object jei API response e ashe
/// (id + name), Employee list/detail e dekhanor jonno.
class SimpleRefModel {
  final int id;
  final String name;

  SimpleRefModel({required this.id, required this.name});

  factory SimpleRefModel.fromJson(Map<String, dynamic> json) {
    return SimpleRefModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

class EmployeeModel {
  final int id;
  final int userId;
  final String employeeId;

  // Job Details
  final String role;
  final String joiningDate;
  final int designationId;
  final int departmentId;
  final String? qualification;
  final String? experienceDetail;
  final String? totalExperience;

  // Employee Details
  final String name;
  final String? dob;
  final String? religion;
  final String? mobile;
  final String? email;
  final String? presentAddress;
  final String? permanentAddress;
  final String? photo;

  // Login Details
  final String username;

  // Bank Info
  final String? bankName;
  final String? holderName;
  final String? bankBranch;
  final String? bankAddress;
  final String? ifscCode;
  final String? accountNo;

  final String status;

  // Nested relations (list/detail response e thake, form submit e lage na)
  final SimpleRefModel? designation;
  final SimpleRefModel? department;

  EmployeeModel({
    required this.id,
    required this.userId,
    required this.employeeId,
    required this.role,
    required this.joiningDate,
    required this.designationId,
    required this.departmentId,
    this.qualification,
    this.experienceDetail,
    this.totalExperience,
    required this.name,
    this.dob,
    this.religion,
    this.mobile,
    this.email,
    this.presentAddress,
    this.permanentAddress,
    this.photo,
    required this.username,
    this.bankName,
    this.holderName,
    this.bankBranch,
    this.bankAddress,
    this.ifscCode,
    this.accountNo,
    this.status = 'active',
    this.designation,
    this.department,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : null;

    return EmployeeModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      employeeId: _toStr(json['employee_id']),
      role: _toStr(user?['role'] ?? json['role']),
      joiningDate: _toStr(json['joining_date']),
      designationId: _toInt(json['designation_id']),
      departmentId: _toInt(json['department_id']),
      qualification: _toNullableStr(json['qualification']),
      experienceDetail: _toNullableStr(json['experience_detail']),
      totalExperience: _toNullableStr(json['total_experience']),
      name: _toStr(json['name']),
      dob: _toNullableStr(json['dob']),
      religion: _toNullableStr(json['religion']),
      mobile: _toNullableStr(json['mobile']),
      email: _toNullableStr(json['email']),
      presentAddress: _toNullableStr(json['present_address']),
      permanentAddress: _toNullableStr(json['permanent_address']),
      photo: _toNullableStr(json['photo']),
      username: _toStr(user?['username'] ?? json['username']),
      bankName: _toNullableStr(json['bank_name']),
      holderName: _toNullableStr(json['holder_name']),
      bankBranch: _toNullableStr(json['bank_branch']),
      bankAddress: _toNullableStr(json['bank_address']),
      ifscCode: _toNullableStr(json['ifsc_code']),
      accountNo: _toNullableStr(json['account_no']),
      status: _toStr(json['status']).isEmpty ? 'active' : _toStr(json['status']),
      designation: json['designation'] is Map<String, dynamic>
          ? SimpleRefModel.fromJson(json['designation'] as Map<String, dynamic>)
          : null,
      department: json['department'] is Map<String, dynamic>
          ? SimpleRefModel.fromJson(json['department'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Multipart form fields (photo file alada kore attach korte hobe service e).
  /// Password ba empty value gula bad dey (backend e nullable/optional).
  Map<String, String> toFormFields({String? password}) {
    final fields = <String, String>{
      'role': role,
      'joining_date': joiningDate,
      'designation_id': designationId.toString(),
      'department_id': departmentId.toString(),
      'name': name,
      'username': username,
    };

    void addIfNotNull(String key, String? value) {
      if (value != null && value.isNotEmpty) {
        fields[key] = value;
      }
    }

    addIfNotNull('qualification', qualification);
    addIfNotNull('experience_detail', experienceDetail);
    addIfNotNull('total_experience', totalExperience);
    addIfNotNull('dob', dob);
    addIfNotNull('religion', religion);
    addIfNotNull('mobile', mobile);
    addIfNotNull('email', email);
    addIfNotNull('present_address', presentAddress);
    addIfNotNull('permanent_address', permanentAddress);
    addIfNotNull('bank_name', bankName);
    addIfNotNull('holder_name', holderName);
    addIfNotNull('bank_branch', bankBranch);
    addIfNotNull('bank_address', bankAddress);
    addIfNotNull('ifsc_code', ifscCode);
    addIfNotNull('account_no', accountNo);
    addIfNotNull('password', password);

    return fields;
  }

  EmployeeModel copyWith({
    int? id,
    int? userId,
    String? employeeId,
    String? role,
    String? joiningDate,
    int? designationId,
    int? departmentId,
    String? qualification,
    String? experienceDetail,
    String? totalExperience,
    String? name,
    String? dob,
    String? religion,
    String? mobile,
    String? email,
    String? presentAddress,
    String? permanentAddress,
    String? photo,
    String? username,
    String? bankName,
    String? holderName,
    String? bankBranch,
    String? bankAddress,
    String? ifscCode,
    String? accountNo,
    String? status,
    SimpleRefModel? designation,
    SimpleRefModel? department,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      employeeId: employeeId ?? this.employeeId,
      role: role ?? this.role,
      joiningDate: joiningDate ?? this.joiningDate,
      designationId: designationId ?? this.designationId,
      departmentId: departmentId ?? this.departmentId,
      qualification: qualification ?? this.qualification,
      experienceDetail: experienceDetail ?? this.experienceDetail,
      totalExperience: totalExperience ?? this.totalExperience,
      name: name ?? this.name,
      dob: dob ?? this.dob,
      religion: religion ?? this.religion,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      presentAddress: presentAddress ?? this.presentAddress,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      photo: photo ?? this.photo,
      username: username ?? this.username,
      bankName: bankName ?? this.bankName,
      holderName: holderName ?? this.holderName,
      bankBranch: bankBranch ?? this.bankBranch,
      bankAddress: bankAddress ?? this.bankAddress,
      ifscCode: ifscCode ?? this.ifscCode,
      accountNo: accountNo ?? this.accountNo,
      status: status ?? this.status,
      designation: designation ?? this.designation,
      department: department ?? this.department,
    );
  }
}

/// /employee/form-data response wrap kore (departments + designations dropdown).
class EmployeeFormDataModel {
  final List<SimpleRefModel> departments;
  final List<SimpleRefModel> designations;

  EmployeeFormDataModel({required this.departments, required this.designations});

  factory EmployeeFormDataModel.fromJson(Map<String, dynamic> json) {
    final departmentsList = json['departments'] is List ? json['departments'] as List : [];
    final designationsList = json['designations'] is List ? json['designations'] as List : [];

    return EmployeeFormDataModel(
      departments: departmentsList
          .map((e) => SimpleRefModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      designations: designationsList
          .map((e) => SimpleRefModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}