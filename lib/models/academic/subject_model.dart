int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Returns null instead of an empty string so the UI can distinguish
/// "field not set" from "field set to empty" (used for optional fields).
String? _toNullableStr(dynamic value) {
  if (value == null) return null;
  final str = value.toString();
  return str.isEmpty ? null : str;
}

/// Allowed values for [SubjectModel.type], kept here so the UI (dropdown)
/// and the model stay in sync with a single source of truth.
const List<String> kSubjectTypes = ['Theory', 'Practical', 'Optional', 'Mandatory'];

/// Academic Subject model — name, code, author, type.
class SubjectModel {
  final int id;
  final String name;
  final String? code;
  final String? author;
  final String? type;

  SubjectModel({
    required this.id,
    required this.name,
    this.code,
    this.author,
    this.type,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      code: _toNullableStr(json['code']),
      author: _toNullableStr(json['author']),
      type: _toNullableStr(json['type']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
      'code': code,
      'author': author,
      'type': type,
    };
  }

  SubjectModel copyWith({
    int? id,
    String? name,
    String? code,
    String? author,
    String? type,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      author: author ?? this.author,
      type: type ?? this.type,
    );
  }
}