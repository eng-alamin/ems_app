import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/academic/session_model.dart';
import '../../../services/academic/session_service.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final SessionService _service = SessionService();
  final TextEditingController _searchController = TextEditingController();

  List<SessionModel> _sessions = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll({String search = ''}) async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final sessions = await _service.getSessions(search: search);
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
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

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '—';
    try {
      final parts = isoDate.split('-'); // YYYY-MM-DD
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final year = parts[0];
      final month = months[int.parse(parts[1]) - 1];
      final day = parts[2];
      return '$day $month $year';
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> _openForm({SessionModel? session}) async {
    final nameCtrl = TextEditingController(text: session?.name ?? '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    String? startDate = session?.startDate;
    String? endDate = session?.endDate;
    bool isCurrent = session?.isCurrent ?? true;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> pickDate({required bool isStart}) async {
              final initial = () {
                final raw = isStart ? startDate : endDate;
                if (raw == null) return DateTime.now();
                return DateTime.tryParse(raw) ?? DateTime.now();
              }();

              final picked = await showDatePicker(
                context: dialogContext,
                initialDate: initial,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (picked == null) return;
              final formatted =
                  '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

              setDialogState(() {
                if (isStart) {
                  startDate = formatted;
                } else {
                  endDate = formatted;
                }
              });
            }

            Future<void> submit() async {
              if (!formKey.currentState!.validate()) return;

              if (startDate != null && endDate != null) {
                final s = DateTime.tryParse(startDate!);
                final e = DateTime.tryParse(endDate!);
                if (s != null && e != null && e.isBefore(s)) {
                  _showSnack('End date, start date-er age hote parbe na');
                  return;
                }
              }

              setDialogState(() => saving = true);

              final payload = SessionModel(
                id: session?.id ?? 0,
                name: nameCtrl.text.trim(),
                startDate: startDate,
                endDate: endDate,
                isCurrent: isCurrent,
              );

              try {
                if (session == null) {
                  await _service.createSession(payload);
                } else {
                  await _service.updateSession(session.id, payload);
                }
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack(
                    session == null ? 'Session create hoyeche' : 'Session update hoyeche');
                _loadAll(search: _searchController.text);
              } catch (e) {
                setDialogState(() => saving = false);
                if (!dialogContext.mounted) return;
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            }

            return AlertDialog(
              title: Text(session == null ? 'Add Session' : 'Edit Session'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Session Name *',
                          hintText: 'e.g. 2024-2025',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Session name lagbe';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: saving ? null : () => pickDate(isStart: true),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Start Date',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          child: Text(_formatDate(startDate)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: saving ? null : () => pickDate(isStart: false),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'End Date',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          child: Text(_formatDate(endDate)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Set as Current Session'),
                        value: isCurrent,
                        onChanged: saving
                            ? null
                            : (value) => setDialogState(() => isCurrent = value),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving ? null : submit,
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(session == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(SessionModel session) {
    if (session.isCurrent) {
      _showSnack('Current session delete kora jabe na');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${session.name}" delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteSession(session.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _showSnack('Session delete hoyeche');
                _loadAll(search: _searchController.text);
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Session name diye search koro...',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadAll();
                  },
                ),
        ),
        onSubmitted: (value) => _loadAll(search: value),
      ),
    );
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
                onPressed: () => _loadAll(search: _searchController.text),
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }

    if (_sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event_note_outlined,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Academic Session nei. Notun Session add koro.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAll(search: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _sessions.length,
        itemBuilder: (context, index) {
          final s = _sessions[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: s.isCurrent
                    ? Colors.green.withValues(alpha: 0.15)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.event_note,
                  color: s.isCurrent ? Colors.green : null,
                ),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(s.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  if (s.isCurrent) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Current',
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Text('${_formatDate(s.startDate)}  →  ${_formatDate(s.endDate)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _openForm(session: s),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete,
                      size: 20,
                      color: s.isCurrent ? Colors.grey : Colors.red,
                    ),
                    onPressed: () => _confirmDelete(s),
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
      appBar: AppBar(title: const Text('Academic Sessions')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/sessions'),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}