
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';

class StorageService {
  static const _keyTransactions = 'lacakreceh_cached_transactions';
  static const _keyDarkMode = 'lacakreceh_dark_mode';

  Future<void> saveTransactions(List<TransactionModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyTransactions,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<TransactionModel>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyTransactions);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<void> saveDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, enabled);
  }

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }
}
