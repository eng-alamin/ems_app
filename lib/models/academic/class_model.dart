int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Returns null (not 0) when the raw value is missing/empty, so the UI
/// can tell "numeric not set" apart from "numeric is zero".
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

/// Minimal read-only reference to a Section, as nested inside a Class
/// response (id + name only — the full SectionModel lives in its own file).
class ClassSectionRef {
  final int id;
  final String name;

  ClassSectionRef({required this.id, required this.name});

  factory ClassSectionRef.fromJson(Map<String, dynamic> json) {
    return ClassSectionRef(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
    );
  }
}

/// Academic Class model — name, optional numeric order, and the list of
/// sections attached to it (many-to-many via academic_class_sections).
class ClassModel {
  final int id;
  final String name;
  final int? numeric;
  final List<ClassSectionRef> sections;

  ClassModel({
    required this.id,
    required this.name,
    this.numeric,
    this.sections = const [],
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    final sections = <ClassSectionRef>[];
    if (rawSections is List) {
      for (final s in rawSections) {
        if (s is Map<String, dynamic>) {
          sections.add(ClassSectionRef.fromJson(s));
        }
      }
    }

    return ClassModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      numeric: _toNullableInt(json['numeric']),
      sections: sections,
    );
  }

  /// List of section ids currently attached — used to pre-select
  /// checkboxes when opening the edit form.
  List<int> get sectionIds => sections.map((s) => s.id).toList();

  Map<String, dynamic> toPayload({required List<int> sectionIds}) {
    return {
      'name': name,
      'numeric': numeric,
      'section_ids': sectionIds,
    };
  }

  ClassModel copyWith({
    int? id,
    String? name,
    int? numeric,
    List<ClassSectionRef>? sections,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      numeric: numeric ?? this.numeric,
      sections: sections ?? this.sections,
    );
  }
}