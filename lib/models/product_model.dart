class ProductModel {
  final int id;
  final String name;
  final String code;
  final int categoryId;
  final String categoryName;
  final int purchaseUnitId;
  final String purchaseUnitName;
  final int salesUnitId;
  final String salesUnitName;
  final String unitRatio;
  final String purchasePrice;
  final String salesPrice;
  final String remarks;

  ProductModel({
    required this.id,
    required this.name,
    required this.code,
    required this.categoryId,
    required this.categoryName,
    required this.purchaseUnitId,
    required this.purchaseUnitName,
    required this.salesUnitId,
    required this.salesUnitName,
    required this.unitRatio,
    required this.purchasePrice,
    required this.salesPrice,
    required this.remarks,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      code: json['code'] ?? '',
      categoryId: json['category_id'],
      categoryName: json['category']?['name'] ?? '',
      purchaseUnitId: json['purchase_unit_id'],
      purchaseUnitName: json['purchase_unit']?['name'] ?? '',
      salesUnitId: json['sales_unit_id'],
      salesUnitName: json['sales_unit']?['name'] ?? '',
      unitRatio: json['unit_ratio'].toString(),
      purchasePrice: json['purchase_price'].toString(),
      salesPrice: json['sales_price'].toString(),
      remarks: json['remarks'] ?? '',
    );
  }
}

// Dropdown-এর জন্য ছোট model (id + name)
class DropdownItem {
  final int id;
  final String name;

  DropdownItem({required this.id, required this.name});

  factory DropdownItem.fromJson(Map<String, dynamic> json) {
    return DropdownItem(id: json['id'], name: json['name']);
  }
}