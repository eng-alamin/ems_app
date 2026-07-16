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

/// Sale form-e ekta line item (category + product + price + qty + discount)
class SaleItemModel {
  final int? id;
  int? categoryId;
  String categoryName;
  int? productId;
  String productName;
  double unitPrice;
  int quantity;
  double discount;

  SaleItemModel({
    this.id,
    this.categoryId,
    this.categoryName = '',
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

  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      id: json['id'] == null ? null : _toInt(json['id']),
      categoryId: json['category_id'] == null ? null : _toInt(json['category_id']),
      categoryName: _toStr(json['category']?['name']),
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
      'category_id': categoryId,
      'product_id': productId,
      'unit_price': unitPrice,
      'quantity': quantity,
      'discount': discount,
    };
  }
}

class SaleModel {
  final int id;
  final String role;
  final int saleableId;
  final String saleableName;
  final int? classId;
  final String billNo;
  final String date;
  final double subTotal;
  final double discount;
  final double netPayable;
  final double receivedAmount;
  final double dueAmount;
  final String payVia;
  final String paymentStatus;
  final String remarks;
  final List<SaleItemModel> items;

  SaleModel({
    required this.id,
    required this.role,
    required this.saleableId,
    required this.saleableName,
    this.classId,
    required this.billNo,
    required this.date,
    required this.subTotal,
    required this.discount,
    required this.netPayable,
    required this.receivedAmount,
    required this.dueAmount,
    required this.payVia,
    required this.paymentStatus,
    required this.remarks,
    required this.items,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: _toInt(json['id']),
      role: _toStr(json['role']),
      saleableId: _toInt(json['saleable_id']),
      saleableName: _toStr(json['saleable']?['name']),
      classId: json['class_id'] == null ? null : _toInt(json['class_id']),
      billNo: _toStr(json['bill_no']),
      date: _toStr(json['date']),
      subTotal: _toDouble(json['sub_total']),
      discount: _toDouble(json['discount']),
      netPayable: _toDouble(json['net_payable']),
      receivedAmount: _toDouble(json['received_amount']),
      dueAmount: _toDouble(json['due_amount']),
      payVia: _toStr(json['pay_via']),
      paymentStatus: _toStr(json['payment_status']).isEmpty ? 'due' : _toStr(json['payment_status']),
      remarks: _toStr(json['remarks']),
      items: (json['items'] as List? ?? [])
          .map((e) => SaleItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Dropdown-er jonno chhoto model (id + name), Product-er khetre
/// price o thake jate item add korar shomoy auto-fill kora jay
class ProductDropdownItem {
  final int id;
  final String name;
  final double price;

  ProductDropdownItem({
    required this.id,
    required this.name,
    this.price = 0,
  });

  factory ProductDropdownItem.fromJson(Map<String, dynamic> json) {
    return ProductDropdownItem(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      price: _toDouble(json['price']),
    );
  }
}

/// Category dropdown, protyekta category-r nijer product list shoho
/// (Sale form-e Category select korle shei category-r product-i dekhano hoy)
class CategoryDropdownItem {
  final int id;
  final String name;
  final List<ProductDropdownItem> products;

  CategoryDropdownItem({
    required this.id,
    required this.name,
    this.products = const [],
  });

  factory CategoryDropdownItem.fromJson(Map<String, dynamic> json) {
    return CategoryDropdownItem(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      products: (json['products'] as List? ?? [])
          .map((e) => ProductDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SimpleDropdownItem {
  final int id;
  final String name;

  SimpleDropdownItem({required this.id, required this.name});

  factory SimpleDropdownItem.fromJson(Map<String, dynamic> json) {
    return SimpleDropdownItem(id: _toInt(json['id']), name: _toStr(json['name']));
  }
}

class SaleFormData {
  final List<CategoryDropdownItem> categories;
  final List<SimpleDropdownItem> classes;
  final List<SimpleDropdownItem> saleables;
  final String nextBillNo;

  SaleFormData({
    required this.categories,
    required this.classes,
    required this.saleables,
    required this.nextBillNo,
  });

  factory SaleFormData.fromJson(Map<String, dynamic> json) {
    return SaleFormData(
      categories: (json['categories'] as List? ?? [])
          .map((e) => CategoryDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      classes: (json['classes'] as List? ?? [])
          .map((e) => SimpleDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      saleables: (json['saleables'] as List? ?? [])
          .map((e) => SimpleDropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextBillNo: _toStr(json['next_bill_no']),
    );
  }
}

const List<String> kSaleRoles = ['student', 'teacher', 'staff', 'other'];

const List<String> kPayViaOptions = ['cash', 'bank', 'card', 'mobile_banking', 'cheque'];