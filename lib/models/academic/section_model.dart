int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Returns null (not 0) when the raw value is missing/empty, so the UI
/// can tell "capacity not set" apart from "capacity is zero".
int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    if (value.trim().isEmpty) return null;
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }
  return null;
}

/// Academic Section model — name + optional capacity.
class SectionModel {
  final int id;
  final String name;
  final int? capacity;

  SectionModel({
    required this.id,
    required this.name,
    this.capacity,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      capacity: _toNullableInt(json['capacity']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
      'capacity': capacity,
    };
  }

  SectionModel copyWith({int? id, String? name, int? capacity}) {
    return SectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
    );
  }
}