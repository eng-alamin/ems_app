import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../widgets/academic/academic_nav_tabs.dart';
import '../../../models/academic/group_model.dart';
import '../../../services/academic/group_service.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  final GroupService _service = GroupService();
  final TextEditingController _searchController = TextEditingController();

  List<GroupModel> _groups = [];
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
      final groups = await _service.getGroups(search: search);
      if (!mounted) return;
      setState(() {
        _groups = groups;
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

  void _openForm({GroupModel? group}) {
    final nameCtrl = TextEditingController(text: group?.name ?? '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> submit() async {
              if (!formKey.currentState!.validate()) return;

              setDialogState(() => saving = true);
              try {
                if (group == null) {
                  await _service.createGroup(nameCtrl.text.trim());
                } else {
                  await _service.updateGroup(group.id, nameCtrl.text.trim());
                }
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack(
                    group == null ? 'Group create hoyeche' : 'Group update hoyeche');
                _loadAll(search: _searchController.text);
              } catch (e) {
                setDialogState(() => saving = false);
                if (!dialogContext.mounted) return;
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            }

            return AlertDialog(
              title: Text(group == null ? 'Add Group' : 'Edit Group'),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Group Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Group name lagbe';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => saving ? null : submit(),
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
                      : Text(group == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(GroupModel group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${group.name}" delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteGroup(group.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _showSnack('Group delete hoyeche');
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
          hintText: 'Group name diye search koro...',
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

    if (_groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.groups_outlined,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Group nei. Notun Group add koro.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAll(search: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _groups.length,
        itemBuilder: (context, index) {
          final g = _groups[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.groups)),
              title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _openForm(group: g),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _confirmDelete(g),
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
      appBar: AppBar(title: const Text('Academic Groups')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/groups'),
      body: Column(
        children: [
          const AcademicNavTabs(current: AcademicTab.groups),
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