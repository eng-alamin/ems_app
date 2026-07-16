int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Employee Designation model — simple single-field entity (name).
class DesignationModel {
  final int id;
  final String name;

  DesignationModel({
    required this.id,
    required this.name,
  });

  factory DesignationModel.fromJson(Map<String, dynamic> json) {
    return DesignationModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
    };
  }

  DesignationModel copyWith({int? id, String? name}) {
    return DesignationModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}