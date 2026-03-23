import 'package:flutter/material.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

/// ViewModel cho toàn bộ màn hình giao dịch (Dashboard, History, Statistics)
/// Là nguồn dữ liệu duy nhất cho tất cả màn hình liên quan đến giao dịch
class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repo = TransactionRepository();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _message;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get message => _message;

  // ── Tính toán tổng hợp ───────────────────────────

  /// Tổng tiền nhận
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  /// Tổng tiền cho
  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  /// Số dư = nhận - cho
  double get balance => totalIncome - totalExpense;

  /// 5 giao dịch gần nhất cho Dashboard
  List<TransactionModel> get recentTransactions =>
      _transactions.take(5).toList();

  // ── CRUD ─────────────────────────────────────────

  /// Tải tất cả giao dịch từ DB
  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await _repo.getAll();

    _isLoading = false;
    notifyListeners();
  }

  /// Thêm giao dịch mới
  Future<void> add(TransactionModel tx) async {
    await _repo.add(tx);
    await loadAll();
    _message = 'Đã lưu giao dịch!';
    notifyListeners();
  }

  /// Cập nhật giao dịch
  Future<void> update(TransactionModel tx) async {
    await _repo.update(tx);
    await loadAll();
    _message = 'Đã cập nhật!';
    notifyListeners();
  }

  /// Xóa giao dịch
  Future<void> delete(int id) async {
    await _repo.delete(id);
    await loadAll();
    _message = 'Đã xóa giao dịch';
    notifyListeners();
  }

  void clearMessage() {
    _message = null;
  }
}
