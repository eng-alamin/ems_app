import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/parent/parent_model.dart';
import '../../../services/parent/parent_service.dart';

class ParentFormScreen extends StatefulWidget {
  final ParentModel? parent;

  const ParentFormScreen({super.key, this.parent});

  bool get isEdit => parent != null;

  @override
  State<ParentFormScreen> createState() => _ParentFormScreenState();
}

class _ParentFormScreenState extends State<ParentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ParentService _service = ParentService();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _relationController;
  late final TextEditingController _fatherNameController;
  late final TextEditingController _motherNameController;
  late final TextEditingController _occupationController;
  late final TextEditingController _incomeController;
  late final TextEditingController _educationController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  File? _pickedPhoto;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.parent;
    _nameController = TextEditingController(text: p?.name ?? '');
    _relationController = TextEditingController(text: p?.relation ?? '');
    _fatherNameController = TextEditingController(text: p?.fatherName ?? '');
    _motherNameController = TextEditingController(text: p?.motherName ?? '');
    _occupationController = TextEditingController(text: p?.occupation ?? '');
    _incomeController = TextEditingController(text: p?.income ?? '');
    _educationController = TextEditingController(text: p?.education ?? '');
    _mobileController = TextEditingController(text: p?.mobile ?? '');
    _emailController = TextEditingController(text: p?.email ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
    _usernameController = TextEditingController(text: p?.username ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _occupationController.dispose();
    _incomeController.dispose();
    _educationController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
      );
      if (picked == null) return;
      setState(() => _pickedPhoto = File(picked.path));
    } catch (e) {
      _showSnack('Photo select korte problem hoyeche.');
    }
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label required';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Sothik email dao';
    }
    return null;
  }

  String? _incomeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (double.tryParse(value.trim()) == null) {
      return 'Sothik number dao';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      if (widget.isEdit) {
        await _service.updateParent(
          id: widget.parent!.id,
          name: _nameController.text.trim(),
          relation: _relationController.text.trim(),
          fatherName: _fatherNameController.text.trim(),
          motherName: _motherNameController.text.trim(),
          occupation: _occupationController.text.trim(),
          income: _incomeController.text.trim(),
          education: _educationController.text.trim(),
          mobile: _mobileController.text.trim(),
          email: _emailController.text.trim(),
          address: _addressController.text.trim(),
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim().isEmpty
              ? null
              : _passwordController.text.trim(),
          photoFile: _pickedPhoto,
        );
      } else {
        await _service.createParent(
          name: _nameController.text.trim(),
          relation: _relationController.text.trim(),
          fatherName: _fatherNameController.text.trim(),
          motherName: _motherNameController.text.trim(),
          occupation: _occupationController.text.trim(),
          income: _incomeController.text.trim(),
          education: _educationController.text.trim(),
          mobile: _mobileController.text.trim(),
          email: _emailController.text.trim(),
          address: _addressController.text.trim(),
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim().isEmpty
              ? null
              : _passwordController.text.trim(),
          photoFile: _pickedPhoto,
        );
      }

      if (!mounted) return;
      _showSnack(widget.isEdit ? 'Parent update hoyeche' : 'Parent create hoyeche');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _photoPicker() {
    ImageProvider? preview;
    if (_pickedPhoto != null) {
      preview = FileImage(_pickedPhoto!);
    } else if (widget.parent?.photo != null) {
      preview = NetworkImage(widget.parent!.photo!);
    }

    return Center(
      child: GestureDetector(
        onTap: _saving ? null : _pickPhoto,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: preview,
              child: preview == null
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Parent' : 'Add Parent'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _photoPicker(),
                const SizedBox(height: 20),
                Text('Guardian Details',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredValidator(v, 'Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _relationController,
                  decoration: const InputDecoration(
                    labelText: 'Relation',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fatherNameController,
                  decoration: const InputDecoration(
                    labelText: 'Father Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _motherNameController,
                  decoration: const InputDecoration(
                    labelText: 'Mother Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _occupationController,
                  decoration: const InputDecoration(
                    labelText: 'Occupation',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _incomeController,
                  decoration: const InputDecoration(
                    labelText: 'Income',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _incomeValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _educationController,
                  decoration: const InputDecoration(
                    labelText: 'Education',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobileController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile No *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => _requiredValidator(v, 'Mobile'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                Text('Login Details', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredValidator(v, 'Username'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: widget.isEdit ? 'Password (blank rakhle change hobe na)' : 'Password (blank rakhle default 1234 hobe)',
                    border: const OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save),
                    label: Text(_saving
                        ? 'Saving...'
                        : (widget.isEdit ? 'Update' : 'Save')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}