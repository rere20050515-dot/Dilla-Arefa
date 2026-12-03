import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supplier_model.dart';

class SupplierApiService {
  static const String endpoint = 'https://jsonplaceholder.typicode.com/users';

  // Mengambil daftar suplier dari API secara asynchronous
  Future<List<SupplierModel>> getSuppliers() async {
    final response = await http
        .get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((item) => SupplierModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data pemasok dari server');
    }
  }
}
