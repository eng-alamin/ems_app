import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/event/event_model.dart';
import '../../../services/event/event_service.dart';

class EventFormScreen extends StatefulWidget {
  /// Edit mode hole existing event pass koro, Add mode hole null.
  final EventModel? event;

  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final EventService _service = EventService();
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool get _isEdit => widget.event != null;

  EventFormData _formData = EventFormData.empty;
  bool _loadingInitial = true;
  String? _initialLoadError;

  int? _selectedEventTypeId;
  String _audience = 'everyone';

  DateTime? _dateFrom;
  DateTime? _dateTo;

  bool _isHoliday = false;
  bool _showWebsite = false;

  final Set<int> _selectedClassIds = {};
  /// Key format: "classId_sectionId"
  final Set<String> _selectedSectionKeys = {};

  File? _pickedImage;
  bool _removeExistingImage = false;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final ev = widget.event;
    if (ev != null) {
      _titleController.text = ev.title;
      _descriptionController.text = ev.description ?? '';
      _selectedEventTypeId = ev.eventTypeId;
      _audience = ev.audience;
      _dateFrom = DateTime.tryParse(ev.dateFrom);
      _dateTo = ev.dateTo != null ? DateTime.tryParse(ev.dateTo!) : null;
      _isHoliday = ev.isHoliday;
      _showWebsite = ev.showWebsite;
      _selectedClassIds.addAll(ev.selectedClasses.map((c) => c.classId));
      _selectedSectionKeys.addAll(
        ev.selectedSections.map((s) => '${s.classId}_${s.sectionId}'),
      );
    } else {
      _dateFrom = DateTime.now();
      _dateTo = DateTime.now().add(const Duration(days: 7));
    }
    _loadInitialData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _loadingInitial = true;
      _initialLoadError = null;
    });
    try {
      final data = await _service.getFormData();
      if (!mounted) return;
      setState(() {
        _formData = data;
        _loadingInitial = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingInitial = false;
        _initialLoadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    final file = File(picked.path);
    final sizeInBytes = await file.length();
    if (sizeInBytes > 2 * 1024 * 1024) {
      _showSnack('Image size 2MB-er beshi hote parbe na.');
      return;
    }

    setState(() {
      _pickedImage = file;
      _removeExistingImage = false;
    });
  }

  void _removeImage() {
    setState(() {
      _pickedImage = null;
      _removeExistingImage = true;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEventTypeId == null) {
      _showSnack('Event Type select koro.');
      return;
    }
    if (_dateFrom == null) {
      _showSnack('Date From select koro.');
      return;
    }
    if (_dateTo != null && _dateTo!.isBefore(_dateFrom!)) {
      _showSnack('Date To, Date From-er age hote parbe na.');
      return;
    }
    if (_audience == 'class' && _selectedClassIds.isEmpty) {
      _showSnack('Kompokkhe ekta Class select koro.');
      return;
    }
    if (_audience == 'section' && _selectedSectionKeys.isEmpty) {
      _showSnack('Kompokkhe ekta Section select koro.');
      return;
    }

    final selectedClasses = <SelectedClassItem>[];
    if (_audience == 'class') {
      for (final classId in _selectedClassIds) {
        final classOption = _formData.classes.firstWhere(
          (c) => c.id == classId,
          orElse: () => ClassOption(id: classId, name: ''),
        );
        selectedClasses.add(SelectedClassItem(classId: classId, className: classOption.name));
      }
    }

    final selectedSections = <SelectedSectionItem>[];
    if (_audience == 'section') {
      for (final key in _selectedSectionKeys) {
        final parts = key.split('_');
        final classId = int.parse(parts[0]);
        final sectionId = int.parse(parts[1]);
        final classGroup = _formData.classesWithSections.firstWhere(
          (c) => c.id == classId,
          orElse: () => ClassWithSections(id: classId, name: '', sections: const []),
        );
        final sectionOption = classGroup.sections.firstWhere(
          (s) => s.id == sectionId,
          orElse: () => SectionOption(id: sectionId, name: ''),
        );
        selectedSections.add(SelectedSectionItem(
          classId: classId,
          className: classGroup.name,
          sectionId: sectionId,
          sectionName: sectionOption.name,
        ));
      }
    }

    setState(() => _submitting = true);
    try {
      if (_isEdit) {
        await _service.updateEvent(
          id: widget.event!.id,
          title: _titleController.text.trim(),
          isHoliday: _isHoliday,
          eventTypeId: _selectedEventTypeId!,
          audience: _audience,
          dateFrom: _formatDate(_dateFrom!),
          dateTo: _dateTo != null ? _formatDate(_dateTo!) : null,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          showWebsite: _showWebsite,
          image: _pickedImage,
          selectedClasses: selectedClasses,
          selectedSections: selectedSections,
        );
      } else {
        await _service.createEvent(
          title: _titleController.text.trim(),
          isHoliday: _isHoliday,
          eventTypeId: _selectedEventTypeId!,
          audience: _audience,
          dateFrom: _formatDate(_dateFrom!),
          dateTo: _dateTo != null ? _formatDate(_dateTo!) : null,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          showWebsite: _showWebsite,
          image: _pickedImage,
          selectedClasses: selectedClasses,
          selectedSections: selectedSections,
        );
      }

      if (!mounted) return;
      _showSnack(_isEdit ? 'Event update hoyeche' : 'Event create hoyeche');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildClassChips() {
    if (_formData.classes.isEmpty) {
      return Text(
        'Kono Class assigned nei.',
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _formData.classes.map((c) {
        final selected = _selectedClassIds.contains(c.id);
        return FilterChip(
          label: Text(c.name),
          selected: selected,
          onSelected: _submitting
              ? null
              : (value) => setState(() {
                    if (value) {
                      _selectedClassIds.add(c.id);
                    } else {
                      _selectedClassIds.remove(c.id);
                    }
                  }),
        );
      }).toList(),
    );
  }

  Widget _buildSectionChips() {
    if (_formData.classesWithSections.isEmpty) {
      return Text(
        'Kono Section assigned nei.',
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _formData.classesWithSections.map((classGroup) {
        if (classGroup.sections.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(classGroup.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: classGroup.sections.map((s) {
                  final key = '${classGroup.id}_${s.id}';
                  final selected = _selectedSectionKeys.contains(key);
                  return FilterChip(
                    label: Text(s.name),
                    selected: selected,
                    onSelected: _submitting
                        ? null
                        : (value) => setState(() {
                              if (value) {
                                _selectedSectionKeys.add(key);
                              } else {
                                _selectedSectionKeys.remove(key);
                              }
                            }),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImageSection() {
    final hasExisting = _isEdit &&
        widget.event!.imageUrl != null &&
        !_removeExistingImage &&
        _pickedImage == null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Event Image', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_pickedImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(_pickedImage!, height: 100, fit: BoxFit.cover),
            )
          else if (hasExisting)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(widget.event!.imageUrl!, height: 100, fit: BoxFit.cover),
            )
          else
            Text(
              'Kono image select kora hoyni',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _submitting ? null : _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Image Choose Koro (max 2MB)'),
              ),
              if (_pickedImage != null || hasExisting) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Remove',
                  onPressed: _submitting ? null : _removeImage,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loadingInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_initialLoadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(_initialLoadError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder()),
            validator: (value) => (value == null || value.trim().isEmpty) ? 'Title dao' : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _selectedEventTypeId,
            decoration: const InputDecoration(labelText: 'Type *', border: OutlineInputBorder()),
            items: _formData.eventTypes
                .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                .toList(),
            onChanged: _submitting ? null : (value) => setState(() => _selectedEventTypeId = value),
            validator: (value) => value == null ? 'Event Type select koro' : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _audience,
            decoration: const InputDecoration(labelText: 'Audience *', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'everyone', child: Text('Everybody')),
              DropdownMenuItem(value: 'class', child: Text('Selected Class')),
              DropdownMenuItem(value: 'section', child: Text('Selected Section')),
            ],
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                      _audience = value ?? 'everyone';
                      _selectedClassIds.clear();
                      _selectedSectionKeys.clear();
                    }),
          ),
          if (_audience == 'class') ...[
            const SizedBox(height: 14),
            const Text('Class *', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildClassChips(),
          ],
          if (_audience == 'section') ...[
            const SizedBox(height: 14),
            const Text('Section *', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildSectionChips(),
          ],
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date From *'),
            subtitle: Text(_dateFrom != null ? _formatDate(_dateFrom!) : 'Select koro'),
            trailing: const Icon(Icons.calendar_today),
            onTap: _submitting
                ? null
                : () => _pickDate(initial: _dateFrom, onPicked: (d) => setState(() => _dateFrom = d)),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date To'),
            subtitle: Text(_dateTo != null ? _formatDate(_dateTo!) : 'Select koro (optional)'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_dateTo != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _submitting ? null : () => setState(() => _dateTo = null),
                  ),
                const Icon(Icons.calendar_today),
              ],
            ),
            onTap: _submitting
                ? null
                : () => _pickDate(initial: _dateTo, onPicked: (d) => setState(() => _dateTo = d)),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            maxLines: 4,
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show on Website'),
            value: _showWebsite,
            onChanged: _submitting ? null : (value) => setState(() => _showWebsite = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Holiday'),
            value: _isHoliday,
            onChanged: _submitting ? null : (value) => setState(() => _isHoliday = value),
          ),
          const SizedBox(height: 14),
          _buildImageSection(),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save),
            label: Text(_isEdit ? 'Update Event' : 'Create Event'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Event' : 'Add Event')),
      body: _buildBody(),
    );
  }
}