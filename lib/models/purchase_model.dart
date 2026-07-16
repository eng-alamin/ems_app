double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) => value?.toString() ?? '';

/// Purchase form-e ekta line item (product + price + qty + discount)
class PurchaseItemModel {
  final int? id;
  int? productId;
  String productName;
  double unitPrice;
  int quantity;
  double discount;

  PurchaseItemModel({
    this.id,
    this.productId,
    this.productName = '',
    this.unitPrice = 0,
    this.quantity = 1,
    this.discount = 0,
  });

  double get totalPrice {
    final total = (unitPrice * quantity) - discount;
    return total < 0 ? 0 : total;
  }

  factory PurchaseItemModel.fromJson(Map<String, dynamic> json) {
    return PurchaseItemModel(
      id: json['id'] == null ? null : _toInt(json['id']),
      productId: json['product_id'] == null ? null : _toInt(json['product_id']),
      productName: _toStr(json['product']?['name']),
      unitPrice: _toDouble(json['unit_price']),
      quantity: _toInt(json['quantity']) == 0 ? 1 : _toInt(json['quantity']),
      discount: _toDouble(json['discount']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'unit_price': unitPrice,
      'quantity': quantity,
      'discount': discount,
    };
  }
}

class PurchaseModel {
  final int id;
  final int supplierId;
  final String supplierName;
  final int storeId;
  final String storeName;
  final String billNo;
  final String purchaseStatus;
  final String date;
  final double netTotal;
  final String remarks;
  final List<PurchaseItemModel> items;

  PurchaseModel({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.storeId,
    required this.storeName,
    required this.billNo,
    required this.purchaseStatus,
    required this.date,
    required this.netTotal,
    required this.remarks,
    required this.items,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: _toInt(json['id']),
      supplierId: _toInt(json['supplier_id']),
      supplierName: _toStr(json['supplier']?['name']),
      storeId: _toInt(json['store_id']),
      storeName: _toStr(json['store']?['name']),
      billNo: _toStr(json['bill_no']),
      purchaseStatus: _toStr(json['purchase_status']).isEmpty
          ? 'pending'
          : _toStr(json['purchase_status']),
      date: _toStr(json['date']),
      netTotal: _toDouble(json['net_total']),
      remarks: _toStr(json['remarks']),
      items: (json['items'] as List? ?? [])
          .map((e) => PurchaseItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Dropdown-er jonno chhoto model (id + name), Product-er khetre
/// purchase_price o thake jate item add korar shomoy auto-fill kora jay
class PurchaseDropdownItem {
  final int id;
  final String name;
  final double purchasePrice;

  PurchaseDropdownItem({
    required this.id,
    required this.name,
    this.purchasePrice = 0,
  });

  factory PurchaseDropdownItem.fromJson(Map<String, dynamic> json) {
    return PurchaseDropdownItem(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      purchasePrice: _toDouble(json['purchase_price']),
    );
  }
}

class PurchaseFormData {
  final List<PurchaseDropdownItem> suppliers;
  final List<PurchaseDropdownItem> stores;
  final List<PurchaseDropdownItem> products;
  final String nextBillNo;

  PurchaseFormData({
    required this.suppliers,
    required this.stores,
    required this.products,
    required this.nextBillNo,
  });

  factory PurchaseFormData.fromJson(Map<String, dynamic> json) {
    return PurchaseFormData(
      suppliers: (json['suppliers'] as List? ?? [])
          .map((e) => PurchaseDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stores: (json['stores'] as List? ?? [])
          .map((e) => PurchaseDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      products: (json['products'] as List? ?? [])
          .map((e) => PurchaseDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextBillNo: _toStr(json['next_bill_no']),
    );
  }
}

const List<String> kPurchaseStatuses = [
  'pending',
  'ordered',
  'completed',
  'received',
  'cancelled',
];