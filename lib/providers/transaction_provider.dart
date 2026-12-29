import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'Pemasukan')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'Pengeluaran')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get balance => totalIncome - totalExpense;

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions =
          await DatabaseService.instance.getTransactions();
    } catch (e) {
      _error = 'Gagal memuat transaksi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(
    TransactionModel transaction,
  ) async {
    await DatabaseService.instance
        .insertTransaction(transaction);

    await loadTransactions();
  }

  Future<void> updateTransaction(
    TransactionModel transaction,
  ) async {
    await DatabaseService.instance
        .updateTransaction(transaction);

    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseService.instance.deleteTransaction(id);

    await loadTransactions();
  }
}