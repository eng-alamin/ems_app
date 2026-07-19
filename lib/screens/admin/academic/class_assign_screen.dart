import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/academic/class_assign_model.dart';
import '../../../services/academic/class_assign_service.dart';

class ClassAssignScreen extends StatefulWidget {
  const ClassAssignScreen({super.key});

  @override
  State<ClassAssignScreen> createState() => _ClassAssignScreenState();
}

class _ClassAssignScreenState extends State<ClassAssignScreen> {
  final ClassAssignService _service = ClassAssignService();
  final TextEditingController _searchController = TextEditingController();

  List<ClassAssignModel> _assigns = [];
  List<ClassAssignModel> _filteredAssigns = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _searchController.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchController.removeListener(_applyFilter);
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredAssigns = List.of(_assigns);
      } else {
        _filteredAssigns = _assigns.where((a) {
          final className = a.className.toLowerCase();
          final sectionName = (a.sectionName ?? '').toLowerCase();
          return className.contains(query) || sectionName.contains(query);
        }).toList();
      }
    });
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final assigns = await _service.getClassAssigns();
      if (!mounted) return;
      setState(() {
        _assigns = assigns;
        _filteredAssigns = List.of(assigns);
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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openForm({ClassAssignModel? assign}) async {
    ClassAssignFormData? formData;
    String? loadError;

    try {
      formData = await _service.getFormData();
    } catch (e) {
      loadError = e.toString().replaceFirst('Exception: ', '');
    }

    if (!mounted) return;

    if (loadError != null) {
      _showSnack(loadError);
      return;
    }

    if (formData == null || formData.classes.isEmpty) {
      _showSnack('Age Class add koro.');
      return;
    }

    final resolvedFormData = formData;

    int? selectedClassId = assign?.classId;
    int? selectedSectionId = assign?.sectionId;
    List<ClassSectionOption> availableSections = selectedClassId == null
        ? []
        : (resolvedFormData.classes
                .where((c) => c.id == selectedClassId)
                .isEmpty
            ? []
            : resolvedFormData.classes
                .firstWhere((c) => c.id == selectedClassId)
                .sections);

    final Map<int, bool> selectedSubjects = {
      for (final s in resolvedFormData.subjects) s.id: false,
    };
    final Map<int, int?> subjectTeacher = {
      for (final s in resolvedFormData.subjects) s.id: null,
    };

    if (assign != null) {
      for (final detail in assign.details) {
        if (detail.subjectId != null) {
          selectedSubjects[detail.subjectId!] = true;
          subjectTeacher[detail.subjectId!] = detail.teacherId;
        }
      }
    }

    bool saving = false;
    String? formError;

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Fixed: dialog content used to be a hard-coded 480px wide SizedBox.
        // On phones narrower than 480px (almost all phones) the inner Row
        // (Checkbox + Teacher dropdown) still measured itself against that
        // 480px box, causing a 57px RenderFlex overflow. We now cap the
        // width to the smaller of 480 and 92% of the actual screen width.
        final screenWidth = MediaQuery.of(dialogContext).size.width;
        final dialogWidth = screenWidth < 520 ? screenWidth * 0.92 : 480.0;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            void onClassChanged(int? classId) {
              setDialogState(() {
                selectedClassId = classId;
                selectedSectionId = null;
                if (classId == null) {
                  availableSections = [];
                } else {
                  final match = resolvedFormData.classes
                      .where((c) => c.id == classId);
                  availableSections = match.isEmpty ? [] : match.first.sections;
                }
              });
            }

            Future<void> submit() async {
              if (selectedClassId == null) {
                setDialogState(() => formError = 'Class select koro');
                return;
              }

              setDialogState(() {
                saving = true;
                formError = null;
              });

              final subjectTeacherMap = <int, int?>{};
              selectedSubjects.forEach((subjectId, isSelected) {
                if (isSelected) {
                  subjectTeacherMap[subjectId] = subjectTeacher[subjectId];
                }
              });

              try {
                if (assign == null) {
                  await _service.createClassAssign(
                    classId: selectedClassId!,
                    sectionId: selectedSectionId,
                    subjectTeacherMap: subjectTeacherMap,
                  );
                } else {
                  await _service.updateClassAssign(
                    id: assign.id,
                    classId: selectedClassId!,
                    sectionId: selectedSectionId,
                    subjectTeacherMap: subjectTeacherMap,
                  );
                }
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _showSnack(assign == null
                    ? 'Assignment create hoyeche'
                    : 'Assignment update hoyeche');
                _loadAll();
              } catch (e) {
                setDialogState(() => saving = false);
                if (!dialogContext.mounted) return;
                _showSnack(e.toString().replaceFirst('Exception: ', ''));
              }
            }

            return AlertDialog(
              title: Text(assign == null ? 'Add Assignment' : 'Edit Assignment'),
              // Reduced default horizontal insetPadding so the dialog can
              // actually use the width we're granting it on narrow phones.
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              content: SizedBox(
                width: dialogWidth,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (formError != null) ...[
                        Text(formError!, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 8),
                      ],
                      DropdownButtonFormField<int>(
                        value: selectedClassId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Class *',
                          border: OutlineInputBorder(),
                        ),
                        items: resolvedFormData.classes
                            .map((c) => DropdownMenuItem(
                                value: c.id, child: Text(c.name)))
                            .toList(),
                        onChanged: saving ? null : onClassChanged,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: selectedSectionId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: availableSections.isEmpty
                              ? 'Age Class select koro'
                              : 'Section',
                          border: const OutlineInputBorder(),
                        ),
                        items: availableSections
                            .map((s) => DropdownMenuItem(
                                value: s.id, child: Text(s.name)))
                            .toList(),
                        onChanged: saving || availableSections.isEmpty
                            ? null
                            : (value) =>
                                setDialogState(() => selectedSectionId = value),
                      ),
                      const SizedBox(height: 16),
                      const Text('Subject o Teacher select koro',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      if (resolvedFormData.subjects.isEmpty)
                        const Text(
                          'Kono Subject nei. Age Subject add koro.',
                          style: TextStyle(color: Colors.grey),
                        )
                      else
                        Container(
                          constraints: const BoxConstraints(maxHeight: 320),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: resolvedFormData.subjects.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final subject = resolvedFormData.subjects[index];
                              final isSelected =
                                  selectedSubjects[subject.id] ?? false;

                              // Fixed: Row + fixed flex (3/2) used to overflow
                              // on narrow dialogs. Switched to a Column layout
                              // on the subject row so nothing is horizontally
                              // squeezed, and both children get full width.
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      dense: true,
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      title: Text(
                                        subject.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      value: isSelected,
                                      onChanged: saving
                                          ? null
                                          : (checked) {
                                              setDialogState(() {
                                                selectedSubjects[subject.id] =
                                                    checked ?? false;
                                                if (checked != true) {
                                                  subjectTeacher[subject.id] =
                                                      null;
                                                }
                                              });
                                            },
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 40, right: 4, bottom: 4),
                                      child: DropdownButtonFormField<int>(
                                        value: subjectTeacher[subject.id],
                                        isDense: true,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Teacher',
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 8),
                                        ),
                                        items: resolvedFormData.teachers
                                            .map((t) => DropdownMenuItem(
                                                  value: t.id,
                                                  child: Text(
                                                    t.name,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ))
                                            .toList(),
                                        onChanged: saving || !isSelected
                                            ? null
                                            : (value) => setDialogState(() =>
                                                subjectTeacher[subject.id] =
                                                    value),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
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
                      : Text(assign == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(ClassAssignModel assign) {
    final label = assign.sectionName != null
        ? '${assign.className} - ${assign.sectionName}'
        : assign.className;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"$label" assignment delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteClassAssign(assign.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _showSnack('Assignment delete hoyeche');
                _loadAll();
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
          hintText: 'Class ba Section diye search koro...',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                ),
        ),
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
                onPressed: _loadAll,
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredAssigns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.assignment_outlined,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Assignment nei. Notun Assignment add koro.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _filteredAssigns.length,
        itemBuilder: (context, index) {
          final assign = _filteredAssigns[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.assignment)),
                    title: Text(
                      assign.sectionName != null
                          ? '${assign.className} - ${assign.sectionName}'
                          : assign.className,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _openForm(assign: assign),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _confirmDelete(assign),
                        ),
                      ],
                    ),
                  ),
                  if (assign.details.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 8),
                      child: Text('All subjects', style: TextStyle(color: Colors.grey)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: assign.details.map((detail) {
                          final label = detail.teacherName != null
                              ? '${detail.subjectName} \u2014 ${detail.teacherName}'
                              : '${detail.subjectName} \u2014 no teacher';
                          return Chip(
                            label: Text(label, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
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
      appBar: AppBar(title: const Text('Class Assign')),
      drawer: const AdminDrawer(currentRoute: 'admin/academic/class-assigns'),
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