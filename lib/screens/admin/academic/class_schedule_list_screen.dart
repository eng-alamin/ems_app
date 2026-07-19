import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/academic/class_schedule_model.dart';
import '../../../services/academic/class_schedule_service.dart';
import 'class_schedule_create_screen.dart';

class ClassScheduleListScreen extends StatefulWidget {
  const ClassScheduleListScreen({super.key});

  @override
  State<ClassScheduleListScreen> createState() =>
      _ClassScheduleListScreenState();
}

class _ClassScheduleListScreenState extends State<ClassScheduleListScreen> {
  final ClassScheduleService _service = ClassScheduleService();

  bool _loadingClasses = true;
  String? _classesError;
  List<ScheduleClassOption> _classes = [];

  int? _selectedClassId;
  int? _selectedSectionId;
  bool _allSections = false;

  bool _loadingSections = false;
  List<ScheduleSectionOption> _sections = [];

  bool _filtering = false;
  bool _hasSchedule = false;
  WeekSchedule? _weekSchedule;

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
      // Defensive: remove any duplicate ids so DropdownButtonFormField
      // never sees two items with the same value (prevents assertion crash).
      final deduped = <int, ScheduleClassOption>{};
      for (final c in classes) {
        deduped[c.id] = c;
      }
      setState(() {
        _classes = deduped.values.toList();
        // If previously selected class no longer exists, clear it.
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
      _hasSchedule = false;
      _weekSchedule = null;
    });

    if (classId == null) return;

    setState(() => _loadingSections = true);
    try {
      final sections = await _service.getSections(classId);
      if (!mounted) return;
      // Defensive de-duplication (same reason as classes above).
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

  Future<void> _filter() async {
    if (_selectedClassId == null) {
      _showSnack('Age Class select koro.');
      return;
    }

    setState(() => _filtering = true);
    try {
      final week = await _service.getWeekSchedule(
        classId: _selectedClassId!,
        sectionId: _allSections ? null : _selectedSectionId,
      );
      if (!mounted) return;
      setState(() {
        _weekSchedule = week;
        _hasSchedule = true;
        _filtering = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _filtering = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return time;
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:$minute $period';
  }

  /// Returns the current section dropdown value ONLY if it actually exists
  /// in the current items list. This prevents the
  /// "There should be exactly one item with [DropdownButton]'s value" crash
  /// when the value and the items list get momentarily out of sync.
  String? _safeSectionDropdownValue() {
    if (_allSections) return 'all';
    if (_selectedSectionId == null) return null;
    final exists = _sections.any((s) => s.id == _selectedSectionId);
    return exists ? _selectedSectionId.toString() : null;
  }

  /// Same safety check for the class dropdown.
  int? _safeClassDropdownValue() {
    if (_selectedClassId == null) return null;
    final exists = _classes.any((c) => c.id == _selectedClassId);
    return exists ? _selectedClassId : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Class Schedules')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/class-schedules'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const ClassScheduleCreateScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Schedule'),
      ),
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
                                  setState(() {
                                    if (value == 'all') {
                                      _allSections = true;
                                      _selectedSectionId = null;
                                    } else {
                                      _allSections = false;
                                      _selectedSectionId =
                                          value == null ? null : int.tryParse(value);
                                    }
                                    _hasSchedule = false;
                                    _weekSchedule = null;
                                  });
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
                      if (_hasSchedule && _weekSchedule != null) ...[
                        const SizedBox(height: 24),
                        _buildGrid(_weekSchedule!),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildGrid(WeekSchedule week) {
    final maxPeriods = week.maxPeriods;

    if (maxPeriods == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No schedule found', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        // Fixed: default DataTable row height (56px) was too short for the
        // 3-line cell content (subject + teacher + time), causing the
        // "BOTTOM OVERFLOWED BY 5 PIXELS" error. Giving the row an explicit
        // min/max height range that fits the content solves it cleanly.
        dataRowMinHeight: 72,
        dataRowMaxHeight: 84,
        headingRowHeight: 48,
        columns: [
          const DataColumn(label: Text('Period')),
          ...week.days.map((d) => DataColumn(label: Text(d))),
        ],
        rows: List.generate(maxPeriods, (periodIndex) {
          return DataRow(cells: [
            DataCell(Text('${periodIndex + 1}')),
            ...week.days.map((day) {
              final rows = week.week[day] ?? [];
              if (periodIndex >= rows.length) {
                return const DataCell(Text('—'));
              }
              final row = rows[periodIndex];
              return DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      row.subject,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      row.teacher,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${_formatTime(row.startTime)} - ${_formatTime(row.endTime)}'
                      '${row.classRoom.isNotEmpty ? ' \u2022 ${row.classRoom}' : ''}',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }),
          ]);
        }),
      ),
    );
  }
}