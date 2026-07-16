import 'package:flutter/material.dart';
import '../../../models/purchase_model.dart';
import '../../../services/inventory/purchase_service.dart';

/// Ekই screen Add o Edit dujonor jonno use hoy.
/// purchaseId null hole "Add", noile "Edit" mode.
class PurchaseFormScreen extends StatefulWidget {
  final int? purchaseId;

  const PurchaseFormScreen({super.key, this.purchaseId});

  bool get isEdit => purchaseId != null;

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final PurchaseService _service = PurchaseService();

  bool _loading = true;
  bool _saving = false;
  String? _errorMessage;

  PurchaseFormData? _formData;

  int? _supplierId;
  int? _storeId;
  final _billNoCtrl = TextEditingController();
  String _status = 'pending';
  DateTime _date = DateTime.now();
  final _remarksCtrl = TextEditingController();

  final List<PurchaseItemModel> _items = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _billNoCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  double get _netTotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  Future<void> _loadInitialData() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final formData = await _service.getFormData();

      if (widget.isEdit) {
        final purchase = await _service.getPurchase(widget.purchaseId!);
        _supplierId = purchase.supplierId;
        _storeId = purchase.storeId;
        _billNoCtrl.text = purchase.billNo;
        _status = purchase.purchaseStatus;
        _date = DateTime.tryParse(purchase.date) ?? DateTime.now();
        _remarksCtrl.text = purchase.remarks;
        _items
          ..clear()
          ..addAll(purchase.items);
      } else {
        _billNoCtrl.text = formData.nextBillNo;
        _items.add(PurchaseItemModel());
      }

      if (!mounted) return;
      setState(() {
        _formData = formData;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Data load korte parlam na';
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _addItemRow() {
    setState(() => _items.add(PurchaseItemModel()));
  }

  void _removeItemRow(int index) {
    if (_items.length <= 1) {
      _showError('Kompokkhe ekta item thakte hobe');
      return;
    }
    setState(() => _items.removeAt(index));
  }

  void _onProductSelected(int index, int? productId) {
    setState(() {
      _items[index].productId = productId;
      final product = _formData?.products.firstWhere(
        (p) => p.id == productId,
        orElse: () => PurchaseDropdownItem(id: 0, name: ''),
      );
      if (product != null && product.id != 0) {
        _items[index].productName = product.name;
        _items[index].unitPrice = product.purchasePrice;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  bool _validateForm() {
    if (_supplierId == null) {
      _showError('Supplier select koro');
      return false;
    }
    if (_storeId == null) {
      _showError('Store select koro');
      return false;
    }
    if (_billNoCtrl.text.trim().isEmpty) {
      _showError('Bill No lagbe');
      return false;
    }
    if (_items.isEmpty) {
      _showError('Kompokkhe ekta item add koro');
      return false;
    }
    for (final item in _items) {
      if (item.productId == null) {
        _showError('Shob row-e Product select koro');
        return false;
      }
      if (item.quantity < 1) {
        _showError('Quantity kompokkhe 1 hote hobe');
        return false;
      }
      if (item.unitPrice < 0) {
        _showError('Unit Price shothik dao');
        return false;
      }
    }
    return true;
  }

  Future<void> _save() async {
    if (!_validateForm()) return;

    setState(() => _saving = true);

    final payload = {
      'supplier_id': _supplierId,
      'store_id': _storeId,
      'bill_no': _billNoCtrl.text.trim(),
      'purchase_status': _status,
      'date': '${_date.year.toString().padLeft(4, '0')}-'
          '${_date.month.toString().padLeft(2, '0')}-'
          '${_date.day.toString().padLeft(2, '0')}',
      'remarks': _remarksCtrl.text.trim(),
      'items': _items.map((e) => e.toPayload()).toList(),
    };

    try {
      if (widget.isEdit) {
        await _service.updatePurchase(widget.purchaseId!, payload);
      } else {
        await _service.createPurchase(payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError(e.toString().replaceFirst('Exception: ', ''));
    }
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
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }

    final formData = _formData!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          initialValue: _supplierId,
          decoration: const InputDecoration(
            labelText: 'Supplier *',
            border: OutlineInputBorder(),
          ),
          items: formData.suppliers
              .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
              .toList(),
          onChanged: (val) => setState(() => _supplierId = val),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _storeId,
          decoration: const InputDecoration(
            labelText: 'Store *',
            border: OutlineInputBorder(),
          ),
          items: formData.stores
              .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
              .toList(),
          onChanged: (val) => setState(() => _storeId = val),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _billNoCtrl,
          decoration: const InputDecoration(
            labelText: 'Bill No *',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Date *',
              border: OutlineInputBorder(),
            ),
            child: Text(
              '${_date.year.toString().padLeft(4, '0')}-'
              '${_date.month.toString().padLeft(2, '0')}-'
              '${_date.day.toString().padLeft(2, '0')}',
            ),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _status,
          decoration: const InputDecoration(
            labelText: 'Purchase Status *',
            border: OutlineInputBorder(),
          ),
          items: kPurchaseStatuses
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s[0].toUpperCase() + s.substring(1)),
                  ))
              .toList(),
          onChanged: (val) => setState(() => _status = val ?? 'pending'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _remarksCtrl,
          decoration: const InputDecoration(
            labelText: 'Remarks',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Purchase Items',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            TextButton.icon(
              onPressed: _addItemRow,
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: item.productId,
                          decoration: const InputDecoration(
                            labelText: 'Product *',
                            isDense: true,
                          ),
                          items: formData.products
                              .map((p) => DropdownMenuItem(
                                    value: p.id,
                                    child: Text(
                                      p.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) => _onProductSelected(index, val),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeItemRow(index),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('price_$index${item.unitPrice}'),
                          initialValue: item.unitPrice.toString(),
                          decoration: const InputDecoration(
                            labelText: 'Unit Price *',
                            isDense: true,
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (val) {
                            setState(() {
                              item.unitPrice = double.tryParse(val) ?? 0;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('qty_$index${item.quantity}'),
                          initialValue: item.quantity.toString(),
                          decoration: const InputDecoration(
                            labelText: 'Qty *',
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            setState(() {
                              item.quantity = int.tryParse(val) ?? 1;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('discount_$index${item.discount}'),
                          initialValue: item.discount.toString(),
                          decoration: const InputDecoration(
                            labelText: 'Discount',
                            isDense: true,
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (val) {
                            setState(() {
                              item.discount = double.tryParse(val) ?? 0;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Total: ${item.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Net Total: ${_netTotal.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Purchase' : 'Add Purchase'),
      ),
      body: _buildBody(),
      bottomNavigationBar: (_loading || _errorMessage != null)
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.isEdit ? 'Update' : 'Save'),
                ),
              ),
            ),
    );
  }
}