import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/student/student_model.dart';
import '../../../services/student/student_service.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final StudentService _service = StudentService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<StudentModel> _students = [];
  bool _loading = true;
  bool _loadingMore = false;
  String? _errorMessage;

  int _currentPage = 1;
  bool _hasMore = false;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loadingMore || !_hasMore) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadAll({String? search}) async {
    setState(() {
      _loading = true;
      _errorMessage = null;
      if (search != null) _search = search;
    });
    try {
      final result = await _service.getStudents(search: _search, page: 1);
      if (!mounted) return;
      setState(() {
        _students = result.students;
        _currentPage = result.currentPage;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final result = await _service.getStudents(
        search: _search,
        page: _currentPage + 1,
      );
      if (!mounted) return;
      setState(() {
        _students.addAll(result.students);
        _currentPage = result.currentPage;
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _confirmDelete(StudentModel student) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${student.name}" ke delete kore dile ei action undo kora jabe na.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                // Consistent id use kora hocche: student.id (user id na),
                // backend-e user delete/cascade internally handle korbe.
                await _service.deleteStudent(student.id);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack('Student delete hoyeche');
                _loadAll();
              } catch (e) {
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openStatusDialog(StudentModel student) {
    String selectedStatus = student.status;
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Change Status'),
          content: DropdownButtonFormField<String>(
            initialValue: selectedStatus,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: kStudentStatuses
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.replaceAll('_', ' ')),
                    ))
                .toList(),
            onChanged: saving
                ? null
                : (value) {
                    if (value != null) {
                      setDialogState(() => selectedStatus = value);
                    }
                  },
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      try {
                        await _service.updateStudentStatus(
                          id: student.id,
                          status: selectedStatus,
                        );
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        _showSnack('Status update hoyeche');
                        _loadAll();
                      } catch (e) {
                        setDialogState(() => saving = false);
                        _showSnack(e.toString().replaceFirst('Exception: ', ''));
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Name, registration no diye search koro...',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadAll(search: '');
                  },
                ),
        ),
        onSubmitted: (value) => _loadAll(search: value.trim()),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'graduated':
        return Colors.blue;
      case 'transferred':
        return Colors.orange;
      case 'dropped_out':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _loadAll(),
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }

    if (_students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school, size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Student nei.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAll(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _students.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _students.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final student = _students[index];
          final classSection = [
            if (student.className != null) student.className,
            if (student.sectionName != null) student.sectionName,
          ].whereType<String>().join(' • ');

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage:
                    student.photoUrl != null ? NetworkImage(student.photoUrl!) : null,
                child: student.photoUrl == null ? const Icon(Icons.person) : null,
              ),
              title: Text(
                student.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${student.studentId}'
                '${classSection.isNotEmpty ? ' • $classSection' : ''}\n'
                '${student.guardianName != null ? 'Guardian: ${student.guardianName}' : 'Guardian: —'}',
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(student.status).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      student.statusLabel,
                      style: TextStyle(
                        color: _statusColor(student.status),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.toggle_on, size: 20),
                    tooltip: 'Change Status',
                    onPressed: () => _openStatusDialog(student),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(student),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      drawer: const AdminDrawer(currentRoute: 'admin/student'),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildBody()),
        ],
      ),
      // Note: Add/Edit Student form onek field-heavy (class/section/guardian
      // shoho), tai eta separate task hishebe pore banano hobe. Ekhon FAB
      // add kori nai jate bhul assumption-e incomplete form navigate na kore.
    );
  }
}