import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../models/homework/homework_model.dart';
import '../../../services/homework/homework_service.dart';

class HomeworkFormScreen extends StatefulWidget {
  /// Edit mode hole existing homework pass koro, Add mode hole null.
  final HomeworkModel? homework;

  const HomeworkFormScreen({super.key, this.homework});

  @override
  State<HomeworkFormScreen> createState() => _HomeworkFormScreenState();
}

class _HomeworkFormScreenState extends State<HomeworkFormScreen> {
  final HomeworkService _service = HomeworkService();
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool get _isEdit => widget.homework != null;

  // Dropdown data
  HomeworkFormData _formData = HomeworkFormData.empty;
  bool _loadingInitial = true;
  String? _initialLoadError;

  // Selected values
  int? _selectedClassId;
  /// null = kono selection hoyni, 'all' = All Sections, na hole numeric id string.
  String? _selectedSectionValue;
  int? _selectedSubjectId;
  int? _selectedTeacherId;

  DateTime? _homeworkDate;
  DateTime? _submissionDate;
  DateTime? _scheduleDate;

  bool _publishedLater = false;
  bool _sendSms = false;
  String _status = 'published';

  File? _pickedAttachment;
  String? _pickedAttachmentName;
  bool _removeExistingAttachment = false;

  bool _sectionsLoading = false;
  bool _subjectsLoading = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final hw = widget.homework;
    if (hw != null) {
      _titleController.text = hw.title;
      _descriptionController.text = hw.description;
      _selectedClassId = hw.classId;
      _selectedSectionValue = hw.sectionId?.toString() ?? 'all';
      _selectedSubjectId = hw.subjectId;
      _selectedTeacherId = hw.teacherId;
      _homeworkDate = DateTime.tryParse(hw.homeworkDate);
      _submissionDate = DateTime.tryParse(hw.submissionDate);
      _publishedLater = hw.publishedLater;
      _scheduleDate = hw.scheduleDate != null ? DateTime.tryParse(hw.scheduleDate!) : null;
      _sendSms = hw.sendSms;
      _status = hw.status;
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
      final data = await _service.getFormData(
        classId: _selectedClassId,
        sectionId: _selectedSectionValue,
      );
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

  Future<void> _onClassChanged(int? classId) async {
    setState(() {
      _selectedClassId = classId;
      _selectedSectionValue = null;
      _selectedSubjectId = null;
      _sectionsLoading = classId != null;
    });

    if (classId == null) {
      setState(() {
        _formData = HomeworkFormData(
          classes: _formData.classes,
          teachers: _formData.teachers,
          sections: const [],
          subjects: const [],
        );
      });
      return;
    }

    try {
      final data = await _service.getFormData(classId: classId);
      if (!mounted) return;
      setState(() {
        _formData = data;
        _sectionsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _sectionsLoading = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _onSectionChanged(String? sectionValue) async {
    setState(() {
      _selectedSectionValue = sectionValue;
      _selectedSubjectId = null;
      _subjectsLoading = _selectedClassId != null;
    });

    if (_selectedClassId == null) return;

    try {
      final data = await _service.getFormData(
        classId: _selectedClassId,
        sectionId: sectionValue,
      );
      if (!mounted) return;
      setState(() {
        _formData = HomeworkFormData(
          classes: _formData.classes,
          teachers: _formData.teachers,
          sections: _formData.sections,
          subjects: data.subjects,
        );
        _subjectsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _subjectsLoading = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required DateTime firstDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    final sizeInBytes = await file.length();
    if (sizeInBytes > 10 * 1024 * 1024) {
      _showSnack('File size 10MB-er beshi hote parbe na.');
      return;
    }

    setState(() {
      _pickedAttachment = file;
      _pickedAttachmentName = result.files.single.name;
      _removeExistingAttachment = false;
    });
  }

  void _removeAttachment() {
    setState(() {
      _pickedAttachment = null;
      _pickedAttachmentName = null;
      _removeExistingAttachment = true;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedClassId == null) {
      _showSnack('Class select koro.');
      return;
    }
    if (_selectedSubjectId == null) {
      _showSnack('Subject select koro.');
      return;
    }
    if (_homeworkDate == null) {
      _showSnack('Homework date select koro.');
      return;
    }
    if (_submissionDate == null) {
      _showSnack('Submission date select koro.');
      return;
    }
    if (_submissionDate!.isBefore(_homeworkDate!)) {
      _showSnack('Submission date, Homework date-er age hote parbe na.');
      return;
    }
    if (_publishedLater && _scheduleDate == null) {
      _showSnack('Published Later on thakle Schedule date select korte hobe.');
      return;
    }
    if (_publishedLater && _scheduleDate != null && !_scheduleDate!.isAfter(DateTime.now())) {
      _showSnack('Schedule date obosshoi bhoboshshot-er hote hobe.');
      return;
    }

    final sectionId = (_selectedSectionValue == null || _selectedSectionValue == 'all')
        ? null
        : _selectedSectionValue;

    setState(() => _submitting = true);
    try {
      if (_isEdit) {
        await _service.updateHomework(
          id: widget.homework!.id,
          classId: _selectedClassId!,
          sectionId: sectionId,
          subjectId: _selectedSubjectId!,
          teacherId: _selectedTeacherId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          homeworkDate: _formatDate(_homeworkDate!),
          submissionDate: _formatDate(_submissionDate!),
          publishedLater: _publishedLater,
          scheduleDate: _publishedLater && _scheduleDate != null ? _formatDate(_scheduleDate!) : null,
          attachment: _pickedAttachment,
          sendSms: _sendSms,
          status: _status,
        );
      } else {
        await _service.createHomework(
          classId: _selectedClassId!,
          sectionId: sectionId,
          subjectId: _selectedSubjectId!,
          teacherId: _selectedTeacherId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          homeworkDate: _formatDate(_homeworkDate!),
          submissionDate: _formatDate(_submissionDate!),
          publishedLater: _publishedLater,
          scheduleDate: _publishedLater && _scheduleDate != null ? _formatDate(_scheduleDate!) : null,
          attachment: _pickedAttachment,
          sendSms: _sendSms,
          status: _status,
        );
      }

      if (!mounted) return;
      _showSnack(_isEdit ? 'Homework update hoyeche' : 'Homework create hoyeche');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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

    final sectionItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem(value: 'all', child: Text('All Sections')),
      ..._formData.sections.map(
        (s) => DropdownMenuItem(value: s.id.toString(), child: Text(s.name)),
      ),
    ];

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<int>(
            initialValue: _selectedClassId,
            decoration: const InputDecoration(labelText: 'Class *', border: OutlineInputBorder()),
            items: _formData.classes
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: _submitting ? null : _onClassChanged,
            validator: (value) => value == null ? 'Class select koro' : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _selectedSectionValue,
            decoration: InputDecoration(
              labelText: 'Section',
              border: const OutlineInputBorder(),
              suffixIcon: _sectionsLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
            items: sectionItems,
            onChanged: (_selectedClassId == null || _submitting) ? null : _onSectionChanged,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _selectedSubjectId,
            decoration: InputDecoration(
              labelText: 'Subject *',
              border: const OutlineInputBorder(),
              suffixIcon: _subjectsLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
            items: _formData.subjects
                .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                .toList(),
            onChanged: (_selectedClassId == null || _submitting)
                ? null
                : (value) => setState(() => _selectedSubjectId = value),
            validator: (value) => value == null ? 'Subject select koro' : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _selectedTeacherId,
            decoration: const InputDecoration(labelText: 'Teacher', border: OutlineInputBorder()),
            items: _formData.teachers
                .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                .toList(),
            onChanged: _submitting ? null : (value) => setState(() => _selectedTeacherId = value),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder()),
            validator: (value) => (value == null || value.trim().isEmpty) ? 'Title dao' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description *', border: OutlineInputBorder()),
            maxLines: 4,
            validator: (value) => (value == null || value.trim().isEmpty) ? 'Description dao' : null,
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Homework Date *'),
            subtitle: Text(_homeworkDate != null ? _formatDate(_homeworkDate!) : 'Select koro'),
            trailing: const Icon(Icons.calendar_today),
            onTap: _submitting
                ? null
                : () => _pickDate(
                      initial: _homeworkDate,
                      firstDate: DateTime(2020),
                      onPicked: (d) => setState(() => _homeworkDate = d),
                    ),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Submission Date *'),
            subtitle: Text(_submissionDate != null ? _formatDate(_submissionDate!) : 'Select koro'),
            trailing: const Icon(Icons.calendar_today),
            onTap: _submitting
                ? null
                : () => _pickDate(
                      initial: _submissionDate,
                      firstDate: _homeworkDate ?? DateTime(2020),
                      onPicked: (d) => setState(() => _submissionDate = d),
                    ),
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Published Later'),
            subtitle: const Text('Ekta specific date-e automatic publish hobe'),
            value: _publishedLater,
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                      _publishedLater = value;
                      if (!value) _scheduleDate = null;
                    }),
          ),
          if (_publishedLater)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Schedule Date *'),
              subtitle: Text(_scheduleDate != null ? _formatDate(_scheduleDate!) : 'Select koro'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _submitting
                  ? null
                  : () => _pickDate(
                        initial: _scheduleDate,
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        onPicked: (d) => setState(() => _scheduleDate = d),
                      ),
            ),
          const SizedBox(height: 14),
          _buildAttachmentSection(),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Send SMS'),
            subtitle: const Text('Student/Guardian-der SMS notification jabe'),
            value: _sendSms,
            onChanged: _submitting ? null : (value) => setState(() => _sendSms = value),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status *', border: OutlineInputBorder()),
            items: kHomeworkStatuses
                .map((s) => DropdownMenuItem(value: s, child: Text(s[0].toUpperCase() + s.substring(1))))
                .toList(),
            onChanged: _submitting ? null : (value) => setState(() => _status = value ?? _status),
          ),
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
            label: Text(_isEdit ? 'Update Homework' : 'Create Homework'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildAttachmentSection() {
    final hasExisting = _isEdit &&
        widget.homework!.attachment != null &&
        !_removeExistingAttachment &&
        _pickedAttachment == null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Attachment', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_pickedAttachment != null)
            Row(
              children: [
                const Icon(Icons.insert_drive_file, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(_pickedAttachmentName ?? '', overflow: TextOverflow.ellipsis)),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: _submitting ? null : _removeAttachment,
                ),
              ],
            )
          else if (hasExisting)
            Row(
              children: [
                const Icon(Icons.insert_drive_file, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.homework!.attachmentFileName ?? 'Attached file',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: _submitting ? null : _removeAttachment,
                ),
              ],
            )
          else
            Text(
              'Kono file select kora hoyni',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _submitting ? null : _pickAttachment,
            icon: const Icon(Icons.attach_file),
            label: const Text('File Choose Koro (max 10MB)'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Homework' : 'Add Homework')),
      body: _buildBody(),
    );
  }
}