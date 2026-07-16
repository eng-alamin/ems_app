import 'package:flutter/material.dart';
import '../../../models/sale_model.dart';
import '../../../services/inventory/sale_service.dart';

/// Ekই screen Add o Edit dujonor jonno use hoy.
/// saleId null hole "Add", noile "Edit" mode.
class SaleFormScreen extends StatefulWidget {
  final int? saleId;

  const SaleFormScreen({super.key, this.saleId});

  bool get isEdit => saleId != null;

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  final SaleService _service = SaleService();

  bool _loading = true;
  bool _saving = false;
  String? _errorMessage;

  SaleFormData? _formData;

  String? _role;
  int? _classId;
  int? _saleableId;
  final _billNoCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  double _receivedAmount = 0;
  String? _payVia;
  final _remarksCtrl = TextEditingController();

  final List<SaleItemModel> _items = [];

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

  double get _subTotal =>
      _items.fold(0.0, (sum, item) => sum + (item.unitPrice * item.quantity));

  double get _totalDiscount =>
      _items.fold(0.0, (sum, item) => sum + item.discount);

  double get _netPayable {
    final net = _subTotal - _totalDiscount;
    return net < 0 ? 0 : net;
  }

  double get _dueAmount {
    final due = _netPayable - _receivedAmount;
    return due < 0 ? 0 : due;
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      if (widget.isEdit) {
        final sale = await _service.getSale(widget.saleId!);
        final formData = await _service.getFormData(
          role: sale.role,
          classId: sale.classId,
        );

        _role = sale.role;
        _classId = sale.classId;
        _saleableId = sale.saleableId;
        _billNoCtrl.text = sale.billNo;
        _date = DateTime.tryParse(sale.date) ?? DateTime.now();
        _receivedAmount = sale.receivedAmount;
        _payVia = sale.payVia.isEmpty ? null : sale.payVia;
        _remarksCtrl.text = sale.remarks;
        _items
          ..clear()
          ..addAll(sale.items);
        if (_items.isEmpty) _items.add(SaleItemModel());

        if (!mounted) return;
        setState(() {
          _formData = formData;
          _loading = false;
        });
      } else {
        final formData = await _service.getFormData();
        _billNoCtrl.text = formData.nextBillNo;
        _items.add(SaleItemModel());

        if (!mounted) return;
        setState(() {
          _formData = formData;
          _loading = false;
        });
      }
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

  /// Role ba Class change hole "Sale To" dropdown-er jonno notun list
  /// backend theke ana hoy (Livewire-er updatedRole()/updatedClassId()-er
  /// moto reactive behavior).
  Future<void> _reloadSaleables() async {
    try {
      final formData = await _service.getFormData(
        role: _role ?? '',
        classId: _classId,
      );
      if (!mounted) return;
      setState(() => _formData = formData);
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _onRoleChanged(String? value) {
    setState(() {
      _role = value;
      _classId = null;
      _saleableId = null;
    });
    _reloadSaleables();
  }

  void _onClassChanged(int? value) {
    setState(() {
      _classId = value;
      _saleableId = null;
    });
    _reloadSaleables();
  }

  List<ProductDropdownItem> _productsFor(int? categoryId) {
    if (categoryId == null || _formData == null) return [];
    final matches = _formData!.categories.where((c) => c.id == categoryId);
    if (matches.isEmpty) return [];
    return matches.first.products;
  }

  void _onCategorySelected(int index, int? categoryId) {
    setState(() {
      _items[index].categoryId = categoryId;
      _items[index].productId = null;
      _items[index].productName = '';
      _items[index].unitPrice = 0;
    });
  }

  void _onProductSelected(int index, int? productId) {
    setState(() {
      _items[index].productId = productId;
      final products = _productsFor(_items[index].categoryId);
      final matches = products.where((p) => p.id == productId);
      if (matches.isNotEmpty) {
        _items[index].productName = matches.first.name;
        _items[index].unitPrice = matches.first.price;
      }
    });
  }

  void _addItemRow() {
    setState(() => _items.add(SaleItemModel()));
  }

  void _removeItemRow(int index) {
    if (_items.length <= 1) {
      _showError('Kompokkhe ekta item thakte hobe');
      return;
    }
    setState(() => _items.removeAt(index));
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
    if (_role == null || _role!.isEmpty) {
      _showError('Role select koro');
      return false;
    }
    if (_role == 'student' && _classId == null) {
      _showError('Class select koro');
      return false;
    }
    if (_saleableId == null) {
      _showError('Sale To select koro');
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
      'role': _role,
      if (_classId != null) 'class_id': _classId,
      'saleable_id': _saleableId,
      'bill_no': _billNoCtrl.text.trim(),
      'date': '${_date.year.toString().padLeft(4, '0')}-'
          '${_date.month.toString().padLeft(2, '0')}-'
          '${_date.day.toString().padLeft(2, '0')}',
      'received_amount': _receivedAmount,
      'pay_via': _payVia,
      'remarks': _remarksCtrl.text.trim(),
      'items': _items.map((e) => e.toPayload()).toList(),
    };

    try {
      if (widget.isEdit) {
        await _service.updateSale(widget.saleId!, payload);
      } else {
        await _service.createSale(payload);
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
        DropdownButtonFormField<String>(
          initialValue: _role,
          decoration: const InputDecoration(
            labelText: 'Role *',
            border: OutlineInputBorder(),
          ),
          items: kSaleRoles
              .map((r) => DropdownMenuItem(
                    value: r,
                    child: Text(r[0].toUpperCase() + r.substring(1)),
                  ))
              .toList(),
          onChanged: _onRoleChanged,
        ),
        if (_role == 'student') ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _classId,
            decoration: const InputDecoration(
              labelText: 'Class *',
              border: OutlineInputBorder(),
            ),
            items: formData.classes
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: _onClassChanged,
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _saleableId,
          decoration: const InputDecoration(
            labelText: 'Sale To *',
            border: OutlineInputBorder(),
          ),
          items: formData.saleables
              .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
              .toList(),
          onChanged: (val) => setState(() => _saleableId = val),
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
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Sale Items',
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
          final products = _productsFor(item.categoryId);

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
                          initialValue: item.categoryId,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            isDense: true,
                          ),
                          items: formData.categories
                              .map((c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name, overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (val) => _onCategorySelected(index, val),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeItemRow(index),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: item.productId,
                    decoration: InputDecoration(
                      labelText: item.categoryId == null
                          ? 'Age Category select koro'
                          : 'Product *',
                      isDense: true,
                    ),
                    items: products
                        .map((p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: item.categoryId == null
                        ? null
                        : (val) => _onProductSelected(index, val),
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
        const SizedBox(height: 12),

        // ── Bill Summary ──
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bill Summary',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                _summaryRow('Sub Total', _subTotal),
                _summaryRow('Discount ( - )', _totalDiscount),
                const Divider(),
                _summaryRow('Net Payable', _netPayable, bold: true),
                const SizedBox(height: 12),
                TextFormField(
                  key: ValueKey('received_$_receivedAmount'),
                  initialValue: _receivedAmount.toString(),
                  decoration: const InputDecoration(
                    labelText: 'Received Amount',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (val) {
                    setState(() {
                      _receivedAmount = double.tryParse(val) ?? 0;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _summaryRow('Due Amount', _dueAmount),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _payVia,
                  decoration: const InputDecoration(
                    labelText: 'Pay Via',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: kPayViaOptions
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.replaceAll('_', ' ')),
                          ))
                      .toList(),
                  onChanged: (val) => setState(() => _payVia = val),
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _summaryRow(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Sale' : 'Add Sale'),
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