class StoreModel {
  final int id;
  final String name;
  final String code;
  final String mobile;
  final String address;
  final String description;

  StoreModel({
    required this.id,
    required this.name,
    required this.code,
    required this.mobile,
    required this.address,
    required this.description,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}