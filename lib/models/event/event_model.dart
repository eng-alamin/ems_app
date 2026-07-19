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

const List<String> kEventAudiences = ['everyone', 'class', 'section'];

class EventModel {
  final int id;
  final String title;
  final bool isHoliday;
  final int eventTypeId;
  final String? eventTypeName;
  final String audience;
  final String dateFrom;
  final String? dateTo;
  final String? description;
  final bool showWebsite;
  final String? image;

  final List<SelectedClassItem> selectedClasses;
  final List<SelectedSectionItem> selectedSections;

  const EventModel({
    required this.id,
    required this.title,
    required this.isHoliday,
    required this.eventTypeId,
    required this.eventTypeName,
    required this.audience,
    required this.dateFrom,
    required this.dateTo,
    required this.description,
    required this.showWebsite,
    required this.image,
    required this.selectedClasses,
    required this.selectedSections,
  });

  /// Backend `image` field-e relative storage path thake, full URL na.
  String? get imageUrl {
    if (image == null || image!.isEmpty) return null;
    if (image!.startsWith('http://') || image!.startsWith('https://')) return image;
    return '${ApiConfig.storageBaseUrl}/storage/$image';
  }

  String get audienceLabel {
    switch (audience) {
      case 'everyone':
        return 'Everybody';
      case 'class':
        return 'Selected Class';
      case 'section':
        return 'Selected Section';
      default:
        return audience;
    }
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final eventTypeData = json['event_type'];

    List<SelectedClassItem> classes = [];
    if (json['event_classes'] is List) {
      classes = (json['event_classes'] as List)
          .whereType<Map<String, dynamic>>()
          .map(SelectedClassItem.fromJson)
          .toList();
    }

    List<SelectedSectionItem> sections = [];
    if (json['event_sections'] is List) {
      sections = (json['event_sections'] as List)
          .whereType<Map<String, dynamic>>()
          .map(SelectedSectionItem.fromJson)
          .toList();
    }

    return EventModel(
      id: _toInt(json['id']),
      title: _toStr(json['title']),
      isHoliday: _toBool(json['is_holiday']),
      eventTypeId: _toInt(json['event_type_id']),
      eventTypeName: (eventTypeData is Map<String, dynamic>) ? _toStrOrNull(eventTypeData['name']) : null,
      audience: _toStr(json['audience'], 'everyone'),
      dateFrom: _toStr(json['date_from']),
      dateTo: _toStrOrNull(json['date_to']),
      description: _toStrOrNull(json['description']),
      showWebsite: _toBool(json['show_website']),
      image: _toStrOrNull(json['image']),
      selectedClasses: classes,
      selectedSections: sections,
    );
  }
}

class EventPaginatedResult {
  final List<EventModel> events;
  final int currentPage;
  final int lastPage;
  final int total;

  const EventPaginatedResult({
    required this.events,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

class SelectedClassItem {
  final int classId;
  final String className;

  const SelectedClassItem({required this.classId, required this.className});

  factory SelectedClassItem.fromJson(Map<String, dynamic> json) {
    return SelectedClassItem(
      classId: _toInt(json['class_id']),
      className: _toStr(json['class_name']),
    );
  }

  Map<String, dynamic> toJson() => {'class_id': classId, 'class_name': className};
}

class SelectedSectionItem {
  final int classId;
  final String className;
  final int sectionId;
  final String sectionName;

  const SelectedSectionItem({
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
  });

  factory SelectedSectionItem.fromJson(Map<String, dynamic> json) {
    return SelectedSectionItem(
      classId: _toInt(json['class_id']),
      className: _toStr(json['class_name']),
      sectionId: _toInt(json['section_id']),
      sectionName: _toStr(json['section_name']),
    );
  }

  Map<String, dynamic> toJson() => {
        'class_id': classId,
        'class_name': className,
        'section_id': sectionId,
        'section_name': sectionName,
      };
}

class EventTypeOption {
  final int id;
  final String name;

  const EventTypeOption({required this.id, required this.name});

  factory EventTypeOption.fromJson(Map<String, dynamic> json) {
    return EventTypeOption(id: _toInt(json['id']), name: _toStr(json['name']));
  }
}

class ClassOption {
  final int id;
  final String name;

  const ClassOption({required this.id, required this.name});

  factory ClassOption.fromJson(Map<String, dynamic> json) {
    return ClassOption(id: _toInt(json['id']), name: _toStr(json['name']));
  }
}

class SectionOption {
  final int id;
  final String name;

  const SectionOption({required this.id, required this.name});

  factory SectionOption.fromJson(Map<String, dynamic> json) {
    return SectionOption(id: _toInt(json['id']), name: _toStr(json['name']));
  }
}

/// Ekta class ar tar under-e assigned sections gulor list (audience=section
/// dropdown-er jonno).
class ClassWithSections {
  final int id;
  final String name;
  final List<SectionOption> sections;

  const ClassWithSections({required this.id, required this.name, required this.sections});

  factory ClassWithSections.fromJson(Map<String, dynamic> json) {
    List<SectionOption> sections = [];
    if (json['sections'] is List) {
      sections = (json['sections'] as List)
          .whereType<Map<String, dynamic>>()
          .map(SectionOption.fromJson)
          .toList();
    }
    return ClassWithSections(id: _toInt(json['id']), name: _toStr(json['name']), sections: sections);
  }
}

class EventFormData {
  final List<EventTypeOption> eventTypes;
  final List<ClassOption> classes;
  final List<ClassWithSections> classesWithSections;

  const EventFormData({
    required this.eventTypes,
    required this.classes,
    required this.classesWithSections,
  });

  factory EventFormData.fromJson(Map<String, dynamic> json) {
    List<EventTypeOption> parseEventTypes(dynamic raw) {
      if (raw is! List) return [];
      return raw.whereType<Map<String, dynamic>>().map(EventTypeOption.fromJson).toList();
    }

    List<ClassOption> parseClasses(dynamic raw) {
      if (raw is! List) return [];
      return raw.whereType<Map<String, dynamic>>().map(ClassOption.fromJson).toList();
    }

    List<ClassWithSections> parseClassesWithSections(dynamic raw) {
      if (raw is! List) return [];
      return raw.whereType<Map<String, dynamic>>().map(ClassWithSections.fromJson).toList();
    }

    return EventFormData(
      eventTypes: parseEventTypes(json['event_types']),
      classes: parseClasses(json['classes']),
      classesWithSections: parseClassesWithSections(json['classes_with_sections']),
    );
  }

  static const empty = EventFormData(eventTypes: [], classes: [], classesWithSections: []);
}