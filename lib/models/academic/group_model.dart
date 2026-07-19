int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Academic Group model — simple single-field entity (name).
class GroupModel {
  final int id;
  final String name;

  GroupModel({
    required this.id,
    required this.name,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
    };
  }

  GroupModel copyWith({int? id, String? name}) {
    return GroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}