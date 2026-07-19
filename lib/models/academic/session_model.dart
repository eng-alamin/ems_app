int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

bool _toBool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return false;
}

/// Returns null if the raw value is null/empty, otherwise the raw
/// 'YYYY-MM-DD' string as sent by the API (kept as String, not DateTime,
/// so the UI layer decides how/when to parse or format it).
String? _toDateStr(dynamic value) {
  if (value == null) return null;
  final str = value.toString().trim();
  if (str.isEmpty) return null;
  // API may send full datetime (YYYY-MM-DD HH:mm:ss) or just date.
  return str.length >= 10 ? str.substring(0, 10) : str;
}

/// Academic Session model — name + start_date + end_date + is_current.
class SessionModel {
  final int id;
  final String name;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;

  SessionModel({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    required this.isCurrent,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      startDate: _toDateStr(json['start_date']),
      endDate: _toDateStr(json['end_date']),
      isCurrent: _toBool(json['is_current']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
      'start_date': startDate,
      'end_date': endDate,
      'is_current': isCurrent,
    };
  }

  SessionModel copyWith({
    int? id,
    String? name,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return SessionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }
}