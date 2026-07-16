class SupplierModel {
  final int id;
  final String name;
  final String mobile;
  final String email;
  final String address;

  SupplierModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    required this.address,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }
}