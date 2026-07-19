import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../widgets/academic/academic_nav_tabs.dart';
import '../../../models/academic/class_model.dart';
import '../../../models/academic/section_model.dart';
import '../../../services/academic/class_service.dart';
import '../../../services/academic/section_service.dart';

class ClassScreen extends StatefulWidget {
  const ClassScreen({super.key});

  @override
  State<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<ClassScreen> {
  final ClassService _service = ClassService();
  final SectionService _sectionService = SectionService();
  final TextEditingController _searchController = TextEditingController();

  List<ClassModel> _classes = [];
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
      final classes = await _service.getClasses(search: search);
      if (!mounted) return;
      setState(() {
        _classes = classes;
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

  Future<void> _openForm({ClassModel? classModel}) async {
    final nameCtrl = TextEditingController(text: classModel?.name ?? '');
    final numericCtrl =
        TextEditingController(text: classModel?.numeric?.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    bool saving = false;
    bool loadingSections = true;
    String? sectionsError;
    List<SectionModel> allSections = [];
    Set<int> selectedSectionIds = classModel?.sectionIds.toSet() ?? {};

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> loadSections() async {
              setDialogState(() {
                loadingSections = true;
                sectionsError = null;
              });
              try {
                final sections = await _sectionService.getSections();
                setDialogState(() {
                  allSections = sections;
                  loadingSections = false;
                });
              } catch (e) {
                setDialogState(() {
                  loadingSections = false;
                  sectionsError = e.toString().replaceFirst('Exception: ', '');
                });
              }
            }

            if (loadingSections && allSections.isEmpty && sectionsError == null) {
              // Fire once per dialog open.
              loadSections();
            }

            Future<void> submit() async {
              if (!formKey.currentState!.validate()) return;

              setDialogState(() => saving = true);

              final numericText = numericCtrl.text.trim();
              final numeric = numericText.isEmpty ? null : int.tryParse(numericText);

              try {
                if (classModel == null) {
                  await _service.createClass(
                    name: nameCtrl.text.trim(),
                    numeric: numeric,
                    sectionIds: selectedSectionIds.toList(),
                  );
                } else {
                  await _service.updateClass(
                    classModel.id,
                    name: nameCtrl.text.trim(),
                    numeric: numeric,
                    sectionIds: selectedSectionIds.toList(),
                  );
                }
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack(
                    classModel == null ? 'Class create hoyeche' : 'Class update hoyeche');
                _loadAll(search: _searchController.text);
              } catch (e) {
                setDialogState(() => saving = false);
                if (!dialogContext.mounted) return;
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            }

            Widget buildSectionPicker() {
              if (loadingSections) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (sectionsError != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sectionsError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12)),
                      TextButton(
                        onPressed: loadSections,
                        child: const Text('Abar try koro'),
                      ),
                    ],
                  ),
                );
              }
              if (allSections.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Kono Section nei. Age Section add koro.'),
                );
              }
              return Wrap(
                spacing: 4,
                runSpacing: 0,
                children: allSections.map((s) {
                  final selected = selectedSectionIds.contains(s.id);
                  return FilterChip(
                    label: Text(s.name),
                    selected: selected,
                    onSelected: saving
                        ? null
                        : (value) {
                            setDialogState(() {
                              if (value) {
                                selectedSectionIds.add(s.id);
                              } else {
                                selectedSectionIds.remove(s.id);
                              }
                            });
                          },
                  );
                }).toList(),
              );
            }

            return AlertDialog(
              title: Text(classModel == null ? 'Add Class' : 'Edit Class'),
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
                          labelText: 'Name *',
                          hintText: 'e.g. Class One',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Class name lagbe';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: numericCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Numeric',
                          hintText: 'e.g. 1',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return null;
                          if (int.tryParse(value.trim()) == null) {
                            return 'Shudhu number dao';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('Section', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      buildSectionPicker(),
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
                      : Text(classModel == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(ClassModel classModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${classModel.name}" delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteClass(classModel.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _showSnack('Class delete hoyeche');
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
          hintText: 'Name, numeric ba section diye search koro...',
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

    if (_classes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.class_outlined,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Class nei. Notun Class add koro.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAll(search: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _classes.length,
        itemBuilder: (context, index) {
          final c = _classes[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.class_)),
                    title: Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: c.numeric != null ? Text('Numeric: ${c.numeric}') : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _openForm(classModel: c),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _confirmDelete(c),
                        ),
                      ],
                    ),
                  ),
                  if (c.sections.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: c.sections
                            .map((s) => Chip(
                                  label: Text(s.name, style: const TextStyle(fontSize: 11)),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),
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
      appBar: AppBar(title: const Text('Classes')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/classes'),
      body: Column(
        children: [
          const AcademicNavTabs(current: AcademicTab.classes),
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