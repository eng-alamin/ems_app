import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/sale_model.dart';
import '../../../services/inventory/sale_service.dart';
import 'sale_form_screen.dart';

class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key});

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> {
  final SaleService _service = SaleService();
  final TextEditingController _searchController = TextEditingController();

  List<SaleModel> _sales = [];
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
      final sales = await _service.getSales(search: search);
      if (!mounted) return;
      setState(() {
        _sales = sales;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        // BUG FIX: previously this always showed the hardcoded
        // 'Data load korte parlam na' string, which hid the real cause
        // (network / server / parsing error) from the user and from
        // debugging. Now the actual message from SaleService is shown.
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Color _paymentColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'partial':
        return Colors.orange;
      case 'due':
      default:
        return Colors.red;
    }
  }

  void _confirmDelete(SaleModel sale) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text(
          '"${sale.billNo}" delete hoye jabe, shathe shob item o mushe jabe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteSale(sale.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadAll(search: _searchController.text);
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                _showError(e.toString().replaceFirst('Exception: ', ''));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const SaleFormScreen()),
    );
    if (result == true) _loadAll(search: _searchController.text);
  }

  Future<void> _openEditForm(SaleModel sale) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => SaleFormScreen(saleId: sale.id)),
    );
    if (result == true) _loadAll(search: _searchController.text);
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Bill no, role diye search koro...',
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

    if (_sales.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.point_of_sale_outlined,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              const Text('Kono Sale nei. Notun Sale add koro.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAll(search: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _sales.length,
        itemBuilder: (context, index) {
          final s = _sales[index];
          return _SaleCard(
            sale: s,
            paymentColor: _paymentColor(s.paymentStatus),
            onEdit: () => _openEditForm(s),
            onDelete: () => _confirmDelete(s),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      drawer: const AdminDrawer(currentRoute: 'admin/sale_list'),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Custom card layout (not ListTile) — every section gets its natural
/// height so it can never produce a "BOTTOM OVERFLOWED" error, same fix
/// applied to _PurchaseCard in purchase_list_screen.dart.
class _SaleCard extends StatelessWidget {
  const _SaleCard({
    required this.sale,
    required this.paymentColor,
    required this.onEdit,
    required this.onDelete,
  });

  final SaleModel sale;
  final Color paymentColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _roleLabel(String role) {
    if (role.isEmpty) return '—';
    return role[0].toUpperCase() + role.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sale.billNo,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_roleLabel(sale.role)} • ${sale.saleableName}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(sale.date, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  sale.netPayable.toStringAsFixed(2),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    sale.paymentStatus,
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                  backgroundColor: paymentColor,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                      onPressed: onEdit,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}