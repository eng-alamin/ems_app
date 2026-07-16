int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Employee Department model — simple single-field entity (name).
class DepartmentModel {
  final int id;
  final String name;

  DepartmentModel({
    required this.id,
    required this.name,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
    };
  }

  DepartmentModel copyWith({int? id, String? name}) {
    return DepartmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}