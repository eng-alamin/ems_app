import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/academic/class_schedule_model.dart';
import '../../../services/academic/class_schedule_service.dart';

class ClassScheduleCreateScreen extends StatefulWidget {
  const ClassScheduleCreateScreen({super.key});

  @override
  State<ClassScheduleCreateScreen> createState() =>
      _ClassScheduleCreateScreenState();
}

class _ClassScheduleCreateScreenState
    extends State<ClassScheduleCreateScreen> {
  final ClassScheduleService _service = ClassScheduleService();

  static const List<String> _dayOptions = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  bool _loadingClasses = true;
  String? _classesError;
  List<ScheduleClassOption> _classes = [];

  int? _selectedClassId;
  int? _selectedSectionId; // null = class-wide, -1 sentinel for "all"
  bool _allSections = false;
  String _selectedDay = 'Sunday';

  bool _loadingSections = false;
  List<ScheduleSectionOption> _sections = [];

  List<ScheduleSubjectOption> _availableSubjects = [];
  List<ScheduleTeacherOption> _availableTeachers = [];

  bool _hasSchedule = false;
  bool _filtering = false;
  bool _saving = false;
  final List<ScheduleRow> _rows = [];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadClasses() async {
    setState(() {
      _loadingClasses = true;
      _classesError = null;
    });
    try {
      final classes = await _service.getClasses();
      if (!mounted) return;
      // Defensive de-duplication: prevents the DropdownButtonFormField
      // assertion crash when the backend accidentally returns the same
      // class id more than once.
      final deduped = <int, ScheduleClassOption>{};
      for (final c in classes) {
        deduped[c.id] = c;
      }
      setState(() {
        _classes = deduped.values.toList();
        if (_selectedClassId != null &&
            !_classes.any((c) => c.id == _selectedClassId)) {
          _selectedClassId = null;
        }
        _loadingClasses = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingClasses = false;
        _classesError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _onClassChanged(int? classId) async {
    setState(() {
      _selectedClassId = classId;
      _selectedSectionId = null;
      _allSections = false;
      _sections = [];
      _availableSubjects = [];
      _availableTeachers = [];
      _hasSchedule = false;
      _rows.clear();
    });

    if (classId == null) return;

    setState(() => _loadingSections = true);
    try {
      final sections = await _service.getSections(classId);
      if (!mounted) return;
      // Defensive de-duplication (same reasoning as _loadClasses above).
      final deduped = <int, ScheduleSectionOption>{};
      for (final s in sections) {
        deduped[s.id] = s;
      }
      setState(() {
        _sections = deduped.values.toList();
        _loadingSections = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingSections = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _onSectionChanged(int? sectionId, {bool all = false}) {
    setState(() {
      _allSections = all;
      _selectedSectionId = all ? null : sectionId;
      _hasSchedule = false;
      _rows.clear();
    });
  }

  Future<void> _filter() async {
    if (_selectedClassId == null) {
      _showSnack('Age Class select koro.');
      return;
    }

    setState(() => _filtering = true);

    try {
      final formData = await _service.getSubjectsAndTeachers(
        classId: _selectedClassId!,
        sectionId: _allSections ? null : _selectedSectionId,
        allSections: _allSections,
      );

      final daySchedule = await _service.getDaySchedule(
        classId: _selectedClassId!,
        sectionId: _allSections ? null : _selectedSectionId,
        day: _selectedDay,
      );

      if (!mounted) return;

      setState(() {
        _availableSubjects = formData.subjects;
        _availableTeachers = formData.teachers;
        _rows.clear();

        if (daySchedule.exists && daySchedule.rows.isNotEmpty) {
          _rows.addAll(daySchedule.rows);
        } else {
          final rowCount =
              formData.subjects.isNotEmpty ? formData.subjects.length : 1;
          for (var i = 0; i < rowCount; i++) {
            final subject = i < formData.subjects.length
                ? formData.subjects[i]
                : null;
            _rows.add(ScheduleRow(
              subject: subject?.name ?? '',
              teacher: subject?.defaultTeacher ?? '',
              startTime: '09:00',
              endTime: '10:00',
              classRoom: '',
            ));
          }
        }

        _hasSchedule = true;
        _filtering = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _filtering = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _onSubjectChanged(int index, String? subjectName) {
    if (subjectName == null) return;
    setState(() {
      _rows[index].subject = subjectName;
      final match = _availableSubjects.where((s) => s.name == subjectName);
      if (match.isNotEmpty && match.first.defaultTeacher.isNotEmpty) {
        _rows[index].teacher = match.first.defaultTeacher;
      }
    });
  }

  void _addRow() {
    setState(() => _rows.add(ScheduleRow.empty()));
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() => _rows.removeAt(index));
  }

  Future<void> _pickTime(int index, {required bool isStart}) async {
    final current = isStart ? _rows[index].startTime : _rows[index].endTime;
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '9') ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );

    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

    setState(() {
      if (isStart) {
        _rows[index].startTime = formatted;
      } else {
        _rows[index].endTime = formatted;
      }
    });
  }

  bool _validateRows() {
    for (final row in _rows) {
      if (row.subject.isEmpty || row.teacher.isEmpty) {
        _showSnack('Shob row-e Subject ar Teacher select koro.');
        return false;
      }
      if (row.startTime.compareTo(row.endTime) >= 0) {
        _showSnack('End time start time-er por hote hobe.');
        return false;
      }
    }
    return true;
  }

  Future<void> _save() async {
    if (_selectedClassId == null) {
      _showSnack('Age Class select koro.');
      return;
    }
    if (_rows.isEmpty || !_validateRows()) return;

    setState(() => _saving = true);
    try {
      await _service.saveSchedule(
        classId: _selectedClassId!,
        sectionId: _allSections ? null : _selectedSectionId,
        day: _selectedDay,
        rows: _rows,
      );
      if (!mounted) return;
      _showSnack('Class schedule save hoyeche.');
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _resetForm() {
    setState(() {
      _selectedClassId = null;
      _selectedSectionId = null;
      _allSections = false;
      _selectedDay = 'Sunday';
      _sections = [];
      _availableSubjects = [];
      _availableTeachers = [];
      _hasSchedule = false;
      _rows.clear();
    });
  }

  /// Prevents the DropdownButtonFormField assertion crash by only ever
  /// returning a value that is guaranteed to exist in the current items.
  String? _safeSectionDropdownValue() {
    if (_allSections) return 'all';
    if (_selectedSectionId == null) return null;
    final exists = _sections.any((s) => s.id == _selectedSectionId);
    return exists ? _selectedSectionId.toString() : null;
  }

  int? _safeClassDropdownValue() {
    if (_selectedClassId == null) return null;
    final exists = _classes.any((c) => c.id == _selectedClassId);
    return exists ? _selectedClassId : null;
  }

  /// Same safety guard for the per-row Subject dropdown: if the row's
  /// current subject text isn't in _availableSubjects (e.g. loaded from
  /// a saved schedule whose subject was later removed from the assign),
  /// fall back to null instead of crashing.
  String? _safeSubjectValue(String subject) {
    if (subject.isEmpty) return null;
    final exists = _availableSubjects.any((s) => s.name == subject);
    return exists ? subject : null;
  }

  String? _safeTeacherValue(String teacher) {
    if (teacher.isEmpty) return null;
    final exists = _availableTeachers.any((t) => t.name == teacher);
    return exists ? teacher : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Class Schedule')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/class-schedules/create'),
      body: _loadingClasses
          ? const Center(child: CircularProgressIndicator())
          : _classesError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 12),
                        Text(_classesError!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadClasses,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Abar try koro'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Ground',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      _classes.isEmpty
                          ? const Text(
                              'Kono Class Assign nei. Age Class Assign koro.',
                              style: TextStyle(color: Colors.grey),
                            )
                          : DropdownButtonFormField<int>(
                              value: _safeClassDropdownValue(),
                              decoration: const InputDecoration(
                                labelText: 'Class',
                                border: OutlineInputBorder(),
                              ),
                              items: _classes
                                  .map((c) => DropdownMenuItem(
                                      value: c.id, child: Text(c.name)))
                                  .toList(),
                              onChanged: _onClassChanged,
                            ),
                      const SizedBox(height: 12),
                      if (_loadingSections)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: _safeSectionDropdownValue(),
                          decoration: InputDecoration(
                            labelText: _selectedClassId == null
                                ? 'Select Class First'
                                : 'Section',
                            border: const OutlineInputBorder(),
                          ),
                          items: _selectedClassId == null
                              ? const []
                              : [
                                  const DropdownMenuItem(
                                      value: 'all', child: Text('All Section')),
                                  ..._sections.map((s) => DropdownMenuItem(
                                      value: s.id.toString(),
                                      child: Text(s.name))),
                                ],
                          onChanged: _selectedClassId == null
                              ? null
                              : (value) {
                                  if (value == 'all') {
                                    _onSectionChanged(null, all: true);
                                  } else {
                                    _onSectionChanged(
                                        value == null ? null : int.tryParse(value));
                                  }
                                },
                        ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedDay,
                        decoration: const InputDecoration(
                          labelText: 'Day',
                          border: OutlineInputBorder(),
                        ),
                        items: _dayOptions
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedDay = value;
                              _hasSchedule = false;
                              _rows.clear();
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _filtering ? null : _filter,
                          icon: _filtering
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.filter_alt),
                          label: Text(_filtering ? 'Filtering...' : 'Filter'),
                        ),
                      ),
                      if (_hasSchedule) ...[
                        const SizedBox(height: 24),
                        Text('Schedule Details',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ..._rows.asMap().entries.map((entry) {
                          final index = entry.key;
                          final row = entry.value;
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DropdownButtonFormField<String>(
                                          value: _safeSubjectValue(row.subject),
                                          isExpanded: true,
                                          decoration: const InputDecoration(
                                            labelText: 'Subject *',
                                            border: OutlineInputBorder(),
                                          ),
                                          items: _availableSubjects
                                              .map((s) => DropdownMenuItem(
                                                  value: s.name,
                                                  child: Text(s.name)))
                                              .toList(),
                                          onChanged: (value) =>
                                              _onSubjectChanged(index, value),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (_rows.length > 1)
                                        IconButton(
                                          icon: const Icon(Icons.close,
                                              color: Colors.red),
                                          onPressed: () => _removeRow(index),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    value: _safeTeacherValue(row.teacher),
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Teacher *',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _availableTeachers
                                        .map((t) => DropdownMenuItem(
                                            value: t.name, child: Text(t.name)))
                                        .toList(),
                                    onChanged: (value) => setState(
                                        () => row.teacher = value ?? ''),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              _pickTime(index, isStart: true),
                                          child: Text('Start: ${row.startTime}'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              _pickTime(index, isStart: false),
                                          child: Text('End: ${row.endTime}'),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    initialValue: row.classRoom,
                                    decoration: const InputDecoration(
                                      labelText: 'Class Room',
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (value) =>
                                        row.classRoom = value,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _addRow,
                          icon: const Icon(Icons.add),
                          label: const Text('Add More'),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _resetForm,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Reset'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _saving ? null : _save,
                                icon: _saving
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Icon(Icons.save),
                                label: Text(_saving ? 'Saving...' : 'Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}