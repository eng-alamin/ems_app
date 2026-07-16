import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/employee/employee_model.dart';
import '../../../services/employee/employee_service.dart';

/// Add + Edit dutai ei ekta screen handle kore.
/// employeeId null hole "Add" mode, na hole "Edit" mode.
class EmployeeFormScreen extends StatefulWidget {
  final int? employeeId;

  const EmployeeFormScreen({super.key, this.employeeId});

  bool get isEdit => employeeId != null;

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final EmployeeService _service = EmployeeService();
  final _formKey = GlobalKey<FormState>();

  bool _loadingInitial = true;
  bool _saving = false;
  String? _loadError;

  EmployeeFormDataModel? _formData;
  EmployeeModel? _existingEmployee;

  // Job Details
  String? _role;
  final _joiningDateCtrl = TextEditingController();
  int? _designationId;
  int? _departmentId;
  final _qualificationCtrl = TextEditingController();
  final _experienceDetailCtrl = TextEditingController();
  final _totalExperienceCtrl = TextEditingController();

  // Employee Details
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  String? _religion;
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _presentAddressCtrl = TextEditingController();
  final _permanentAddressCtrl = TextEditingController();
  File? _photoFile;
  String? _existingPhotoUrl;

  // Login Details
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  // Bank Info
  final _bankNameCtrl = TextEditingController();
  final _holderNameCtrl = TextEditingController();
  final _bankBranchCtrl = TextEditingController();
  final _bankAddressCtrl = TextEditingController();
  final _ifscCodeCtrl = TextEditingController();
  final _accountNoCtrl = TextEditingController();

  static const _roleOptions = ['admin', 'teacher', 'accountant', 'staff'];
  static const _religionOptions = ['muslim', 'hindu', 'christian', 'buddhist'];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _joiningDateCtrl.dispose();
    _qualificationCtrl.dispose();
    _experienceDetailCtrl.dispose();
    _totalExperienceCtrl.dispose();
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _presentAddressCtrl.dispose();
    _permanentAddressCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _bankNameCtrl.dispose();
    _holderNameCtrl.dispose();
    _bankBranchCtrl.dispose();
    _bankAddressCtrl.dispose();
    _ifscCodeCtrl.dispose();
    _accountNoCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _loadingInitial = true;
      _loadError = null;
    });

    try {
      final formData = await _service.getFormData();
      EmployeeModel? employee;

      if (widget.isEdit) {
        employee = await _service.getEmployee(widget.employeeId!);
      }

      if (!mounted) return;

      setState(() {
        _formData = formData;
        _existingEmployee = employee;
        _loadingInitial = false;
      });

      if (employee != null) {
        _fillFormFromEmployee(employee);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingInitial = false;
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _fillFormFromEmployee(EmployeeModel e) {
    _role = e.role;
    _joiningDateCtrl.text = e.joiningDate;
    _designationId = e.designationId;
    _departmentId = e.departmentId;
    _qualificationCtrl.text = e.qualification ?? '';
    _experienceDetailCtrl.text = e.experienceDetail ?? '';
    _totalExperienceCtrl.text = e.totalExperience ?? '';

    _nameCtrl.text = e.name;
    _dobCtrl.text = e.dob ?? '';
    _religion = e.religion;
    _mobileCtrl.text = e.mobile ?? '';
    _emailCtrl.text = e.email ?? '';
    _presentAddressCtrl.text = e.presentAddress ?? '';
    _permanentAddressCtrl.text = e.permanentAddress ?? '';
    _existingPhotoUrl = e.photo;

    _usernameCtrl.text = e.username;

    _bankNameCtrl.text = e.bankName ?? '';
    _holderNameCtrl.text = e.holderName ?? '';
    _bankBranchCtrl.text = e.bankBranch ?? '';
    _bankAddressCtrl.text = e.bankAddress ?? '';
    _ifscCodeCtrl.text = e.ifscCode ?? '';
    _accountNoCtrl.text = e.accountNo ?? '';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = picked.toIso8601String().split('T').first;
      setState(() {});
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _photoFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      _showSnack('Form-e kichu field thik nei, check koro');
      return;
    }
    if (_designationId == null) {
      _showSnack('Designation select koro');
      return;
    }
    if (_departmentId == null) {
      _showSnack('Department select koro');
      return;
    }
    if (_role == null) {
      _showSnack('Role select koro');
      return;
    }

    setState(() => _saving = true);

    final employee = EmployeeModel(
      id: _existingEmployee?.id ?? 0,
      userId: _existingEmployee?.userId ?? 0,
      employeeId: _existingEmployee?.employeeId ?? '',
      role: _role!,
      joiningDate: _joiningDateCtrl.text.trim(),
      designationId: _designationId!,
      departmentId: _departmentId!,
      qualification: _qualificationCtrl.text.trim(),
      experienceDetail: _experienceDetailCtrl.text.trim(),
      totalExperience: _totalExperienceCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      religion: _religion,
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      presentAddress: _presentAddressCtrl.text.trim(),
      permanentAddress: _permanentAddressCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      bankName: _bankNameCtrl.text.trim(),
      holderName: _holderNameCtrl.text.trim(),
      bankBranch: _bankBranchCtrl.text.trim(),
      bankAddress: _bankAddressCtrl.text.trim(),
      ifscCode: _ifscCodeCtrl.text.trim(),
      accountNo: _accountNoCtrl.text.trim(),
    );

    try {
      if (widget.isEdit) {
        await _service.updateEmployee(
          widget.employeeId!,
          employee,
          password: _passwordCtrl.text.trim().isEmpty ? null : _passwordCtrl.text.trim(),
          photoFile: _photoFile,
        );
        if (!mounted) return;
        _showSnack('Employee update hoyeche');
      } else {
        await _service.createEmployee(
          employee,
          password: _passwordCtrl.text.trim().isEmpty ? null : _passwordCtrl.text.trim(),
          photoFile: _photoFile,
        );
        if (!mounted) return;
        _showSnack('Employee create hoyeche');
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  InputDecoration _decoration(String label, {bool required = false}) {
    return InputDecoration(
      labelText: required ? '$label *' : label,
      border: const OutlineInputBorder(),
    );
  }

  Widget _sectionHeading(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? 'Edit Employee' : 'Add Employee')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loadingInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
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

    final departments = _formData?.departments ?? [];
    final designations = _formData?.designations ?? [];

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeading(Icons.work, 'Job Details'),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: _decoration('Role', required: true),
            items: _roleOptions
                .map((r) => DropdownMenuItem(value: r, child: Text(r[0].toUpperCase() + r.substring(1))))
                .toList(),
            onChanged: (v) => setState(() => _role = v),
            validator: (v) => v == null || v.isEmpty ? 'Role select koro' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _joiningDateCtrl,
            readOnly: true,
            decoration: _decoration('Joining Date', required: true).copyWith(
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            onTap: () => _pickDate(_joiningDateCtrl),
            validator: (v) => v == null || v.trim().isEmpty ? 'Joining date lagbe' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _designationId,
            decoration: _decoration('Designation', required: true),
            items: designations
                .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                .toList(),
            onChanged: (v) => setState(() => _designationId = v),
            validator: (v) => v == null ? 'Designation select koro' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _departmentId,
            decoration: _decoration('Department', required: true),
            items: departments
                .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                .toList(),
            onChanged: (v) => setState(() => _departmentId = v),
            validator: (v) => v == null ? 'Department select koro' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _qualificationCtrl, decoration: _decoration('Qualification')),
          const SizedBox(height: 12),
          TextFormField(controller: _totalExperienceCtrl, decoration: _decoration('Total Experience')),
          const SizedBox(height: 12),
          TextFormField(
            controller: _experienceDetailCtrl,
            decoration: _decoration('Experience Details'),
            maxLines: 3,
          ),

          _sectionHeading(Icons.person, 'Employee Details'),
          TextFormField(
            controller: _nameCtrl,
            decoration: _decoration('Name', required: true),
            validator: (v) => v == null || v.trim().isEmpty ? 'Name lagbe' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _dobCtrl,
            readOnly: true,
            decoration: _decoration('Date Of Birth').copyWith(
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            onTap: () => _pickDate(_dobCtrl),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _religion,
            decoration: _decoration('Religion'),
            items: _religionOptions
                .map((r) => DropdownMenuItem(value: r, child: Text(r[0].toUpperCase() + r.substring(1))))
                .toList(),
            onChanged: (v) => setState(() => _religion = v),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _mobileCtrl,
            decoration: _decoration('Mobile'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            decoration: _decoration('Email'),
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
              return emailRegex.hasMatch(v.trim()) ? null : 'Valid email dao';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _presentAddressCtrl,
            decoration: _decoration('Present Address'),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _permanentAddressCtrl,
            decoration: _decoration('Permanent Address'),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          _buildPhotoPicker(),

          _sectionHeading(Icons.lock, 'Login Details'),
          TextFormField(
            controller: _usernameCtrl,
            decoration: _decoration('Username', required: true),
            validator: (v) => v == null || v.trim().isEmpty ? 'Username lagbe' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordCtrl,
            decoration: _decoration(widget.isEdit ? 'New Password (optional)' : 'Password (optional, default: 12345678)'),
            obscureText: true,
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              return v.length < 8 ? 'Kompokkhe 8 character lagbe' : null;
            },
          ),

          _sectionHeading(Icons.account_balance, 'Bank Details'),
          TextFormField(controller: _bankNameCtrl, decoration: _decoration('Bank Name')),
          const SizedBox(height: 12),
          TextFormField(controller: _holderNameCtrl, decoration: _decoration('Holder Name')),
          const SizedBox(height: 12),
          TextFormField(controller: _bankBranchCtrl, decoration: _decoration('Bank Branch')),
          const SizedBox(height: 12),
          TextFormField(controller: _ifscCodeCtrl, decoration: _decoration('IFSC Code')),
          const SizedBox(height: 12),
          TextFormField(controller: _accountNoCtrl, decoration: _decoration('Account No')),
          const SizedBox(height: 12),
          TextFormField(
            controller: _bankAddressCtrl,
            decoration: _decoration('Bank Address'),
            maxLines: 2,
          ),

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Saving...' : (widget.isEdit ? 'Update' : 'Save')),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return InkWell(
      onTap: _pickPhoto,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            if (_photoFile != null)
              Image.file(_photoFile!, height: 80, fit: BoxFit.contain)
            else if (_existingPhotoUrl != null)
              Image.network(_existingPhotoUrl!, height: 80, fit: BoxFit.contain)
            else ...[
              const Icon(Icons.image, size: 32, color: Colors.grey),
              const SizedBox(height: 4),
              const Text('Click to upload photo'),
            ],
            const SizedBox(height: 4),
            const Text('PNG, JPG up to 2MB', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}