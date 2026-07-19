import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/academic/teacher_schedule_model.dart';
import '../../../services/academic/teacher_schedule_service.dart';

class TeacherScheduleScreen extends StatefulWidget {
  const TeacherScheduleScreen({super.key});

  @override
  State<TeacherScheduleScreen> createState() => _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState extends State<TeacherScheduleScreen> {
  final TeacherScheduleService _service = TeacherScheduleService();

  bool _loadingTeachers = true;
  String? _teachersError;
  List<TeacherOption> _teachers = [];

  int? _selectedTeacherId;
  bool _filtering = false;
  bool _filtered = false;
  TeacherScheduleGrid _grid = TeacherScheduleGrid.empty();

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadTeachers() async {
    setState(() {
      _loadingTeachers = true;
      _teachersError = null;
    });
    try {
      final teachers = await _service.getTeachers();
      if (!mounted) return;
      // Defensive de-duplication — prevents DropdownButtonFormField
      // assertion crash if backend ever returns a duplicate id.
      final deduped = <int, TeacherOption>{};
      for (final t in teachers) {
        deduped[t.id] = t;
      }
      setState(() {
        _teachers = deduped.values.toList();
        if (_selectedTeacherId != null &&
            !_teachers.any((t) => t.id == _selectedTeacherId)) {
          _selectedTeacherId = null;
        }
        _loadingTeachers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingTeachers = false;
        _teachersError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onTeacherChanged(int? teacherId) {
    setState(() {
      _selectedTeacherId = teacherId;
      _filtered = false;
      _grid = TeacherScheduleGrid.empty();
    });
  }

  Future<void> _filter() async {
    if (_selectedTeacherId == null) {
      _showSnack('Age Teacher select koro.');
      return;
    }

    setState(() => _filtering = true);
    try {
      final grid = await _service.getSchedule(teacherId: _selectedTeacherId!);
      if (!mounted) return;
      setState(() {
        _grid = grid;
        _filtered = true;
        _filtering = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _filtering = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '';
    final parts = time.split(':');
    if (parts.length != 2) return time;
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:$minute $period';
  }

  int? _safeTeacherDropdownValue() {
    if (_selectedTeacherId == null) return null;
    final exists = _teachers.any((t) => t.id == _selectedTeacherId);
    return exists ? _selectedTeacherId : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Schedule')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/teacher-schedules'),
      body: _loadingTeachers
          ? const Center(child: CircularProgressIndicator())
          : _teachersError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 12),
                        Text(_teachersError!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadTeachers,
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
                      _teachers.isEmpty
                          ? const Text(
                              'Kono Teacher pawa jayni.',
                              style: TextStyle(color: Colors.grey),
                            )
                          : DropdownButtonFormField<int>(
                              value: _safeTeacherDropdownValue(),
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Teacher',
                                border: OutlineInputBorder(),
                              ),
                              items: _teachers
                                  .map((t) => DropdownMenuItem(
                                        value: t.id,
                                        child: Text(
                                          t.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: _onTeacherChanged,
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
                          label: Text(_filtering ? 'Filtering...' : 'View Schedule'),
                        ),
                      ),
                      if (_filtered) ...[
                        const SizedBox(height: 24),
                        _buildResult(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildResult() {
    if (!_grid.hasSchedule || _grid.rows.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: const [
            Icon(Icons.info_outline, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text('Ei teacher-er kono schedule pawa jayni.'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        dataRowMinHeight: 72,
        dataRowMaxHeight: 90,
        headingRowHeight: 48,
        columns: [
          const DataColumn(label: Text('Time')),
          ..._grid.days.map((d) => DataColumn(label: Text(d))),
        ],
        rows: _grid.rows.map((row) {
          return DataRow(cells: [
            DataCell(Text(
              '${_formatTime(row.startTime)}\n${_formatTime(row.endTime)}',
              style: const TextStyle(fontSize: 11),
            )),
            ..._grid.days.map((day) {
              final period = row.byDay[day];
              if (period == null) {
                return const DataCell(Text('—'));
              }
              return DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      period.subject,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      period.sectionName.isEmpty
                          ? period.className
                          : '${period.className} · ${period.sectionName}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((period.classRoom ?? '').isNotEmpty)
                      Text(
                        period.classRoom!,
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              );
            }),
          ]);
        }).toList(),
      ),
    );
  }
}