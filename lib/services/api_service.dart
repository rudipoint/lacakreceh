
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transaction_model.dart';

class ApiService {
  static const String _endpoint =
      'https://6b2e1a5fe8db50601fe1e920.mockapi.io/api/v1/transactions';

  Future<List<TransactionModel>> fetchAll() async {
    final res = await http.get(Uri.parse(_endpoint));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<void> create(TransactionModel item) async {
    final res = await http.post(
      Uri.parse(_endpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 201) throw Exception('Gagal simpan transaksi');
  }

  Future<void> update(TransactionModel item) async {
    final res = await http.put(
      Uri.parse('$_endpoint/${item.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 200) throw Exception('Gagal update transaksi');
  }

  Future<void> delete(String id) async {
    final res = await http.delete(Uri.parse('$_endpoint/$id'));
    if (res.statusCode != 200) throw Exception('Gagal hapus transaksi');
  }
}
