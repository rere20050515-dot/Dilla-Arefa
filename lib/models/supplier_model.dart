class SupplierModel {
  final int id;
  final String supplierName;
  final String contactPerson;
  final String phone;
  final String city;
  final String lat;
  final String lng;

  SupplierModel({
    required this.id,
    required this.supplierName,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.lat,
    required this.lng,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'],
      supplierName: json['company']['name'] ?? 'Pemasok Umum',
      contactPerson: json['name'],
      phone: json['phone'],
      city: json['address']['city'],
      lat: json['address']['geo']['lat'],
      lng: json['address']['geo']['lng'],
    );
  }
}
