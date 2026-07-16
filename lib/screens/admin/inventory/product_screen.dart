import 'package:flutter/material.dart';
import '../../../widgets/drawers/admin_drawer.dart';
import '../../../models/product_model.dart';
import '../../../services/inventory/product_service.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductService _service = ProductService();
  List<ProductModel> _products = [];
  List<DropdownItem> _categories = [];
  List<DropdownItem> _units = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final products = await _service.getProducts();
      final formData = await _service.getFormData();
      setState(() {
        _products = products;
        _categories = formData['categories']!;
        _units = formData['units']!;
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

  void _openForm({ProductModel? product}) {
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final codeCtrl = TextEditingController(text: product?.code ?? '');
    final ratioCtrl = TextEditingController(text: product?.unitRatio ?? '1');
    final purchasePriceCtrl = TextEditingController(text: product?.purchasePrice ?? '0');
    final salesPriceCtrl = TextEditingController(text: product?.salesPrice ?? '0');
    final remarksCtrl = TextEditingController(text: product?.remarks ?? '');

    int? categoryId = product?.categoryId;
    int? purchaseUnitId = product?.purchaseUnitId;
    int? salesUnitId = product?.salesUnitId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Nuton Product' : 'Product Edit'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Code (khali rakhle auto hobe)'),
                ),
                DropdownButtonFormField<int>(
                  initialValue: categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => categoryId = val),
                ),
                DropdownButtonFormField<int>(
                  initialValue: purchaseUnitId,
                  decoration: const InputDecoration(labelText: 'Purchase Unit'),
                  items: _units
                      .map((u) => DropdownMenuItem(value: u.id, child: Text(u.name)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => purchaseUnitId = val),
                ),
                DropdownButtonFormField<int>(
                  initialValue: salesUnitId,
                  decoration: const InputDecoration(labelText: 'Sales Unit'),
                  items: _units
                      .map((u) => DropdownMenuItem(value: u.id, child: Text(u.name)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => salesUnitId = val),
                ),
                TextField(
                  controller: ratioCtrl,
                  decoration: const InputDecoration(labelText: 'Unit Ratio'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: purchasePriceCtrl,
                  decoration: const InputDecoration(labelText: 'Purchase Price'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: salesPriceCtrl,
                  decoration: const InputDecoration(labelText: 'Sales Price'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: remarksCtrl,
                  decoration: const InputDecoration(labelText: 'Remarks'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    categoryId == null ||
                    purchaseUnitId == null ||
                    salesUnitId == null) {
                  _showError('Shob field thik moto purbon koro');
                  return;
                }

                final payload = {
                  'name': nameCtrl.text.trim(),
                  'code': codeCtrl.text.trim(),
                  'category_id': categoryId,
                  'purchase_unit_id': purchaseUnitId,
                  'sales_unit_id': salesUnitId,
                  'unit_ratio': ratioCtrl.text.trim(),
                  'purchase_price': purchasePriceCtrl.text.trim(),
                  'sales_price': salesPriceCtrl.text.trim(),
                  'remarks': remarksCtrl.text.trim(),
                };

                try {
                  if (product == null) {
                    await _service.createProduct(payload);
                  } else {
                    await _service.updateProduct(product.id, payload);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadAll();
                } catch (e) {
                  _showError('Save korte parlam na');
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete korte chao?'),
        content: Text('"${product.name}" delete hoye jabe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _service.deleteProduct(product.id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadAll();
              } catch (e) {
                if (!context.mounted) return;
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
      appBar: AppBar(title: const Text('Inventory Products')),
      drawer: const AdminDrawer(currentRoute: 'admin/products'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAll,
              child: ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      '${product.code} | ${product.categoryName} | Sale: ${product.salesPrice}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _openForm(product: product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _confirmDelete(product),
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
