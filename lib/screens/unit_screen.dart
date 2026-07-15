import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';
import '../models/unit_model.dart';
import '../services/unit_service.dart';

class UnitScreen extends StatefulWidget {
  const UnitScreen({super.key});

  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  final UnitService _service = UnitService();
  List<UnitModel> _units = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    setState(() => _loading = true);
    try {
      final units = await _service.getUnits();
      setState(() {
        _units = units;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showError('Data load korte parlam na');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openForm({UnitModel? unit}) {
    final controller = TextEditingController(text: unit?.name ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(unit == null ? 'Nuton Unit' : 'Unit Edit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Unit Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              try {
                if (unit == null) {
                  await _service.createUnit(name);
                } else {
                  await _service.updateUnit(unit.id, name);
                }
                Navigator.pop(context);
                _loadUnits();
              } catch (e) {
                _showError('Save korte parlam na');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(UnitModel unit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${unit.name}" delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteUnit(unit.id);
                Navigator.pop(context);
                _loadUnits();
              } catch (e) {
                Navigator.pop(context);
                _showError('Delete korte parlam na');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Units')),
      drawer: const AppDrawer(currentRoute: 'units'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUnits,
              child: ListView.builder(
                itemCount: _units.length,
                itemBuilder: (context, index) {
                  final unit = _units[index];
                  return ListTile(
                    title: Text(unit.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _openForm(unit: unit),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _confirmDelete(unit),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}