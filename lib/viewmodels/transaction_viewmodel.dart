import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

/// ViewModel cho toàn bộ màn hình giao dịch (Dashboard, History, Statistics)
class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repo = TransactionRepository();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _message;
  String? _currentUid; // Theo dõi người dùng hiện tại

  /// Chuyển đổi account -> Đóng DB cũ, trỏ sang DB mới
  Future<void> updateUserId(String? uid) async {
    if (_currentUid == uid) return;
    _currentUid = uid;

    if (uid == null) {
      _transactions.clear();
      notifyListeners();
    } else {
      // Gọi lệnh chuyển DB bên DatabaseHelper
      await _repo.switchUser(uid);
      await loadAll();
    }
  }

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get message => _message;

  // ── Tổng hợp cơ bản ──────────────────────────────

  double get totalIncome =>
      _transactions.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  double get totalExpense =>
      _transactions.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpense;

  /// 4 giao dịch gần nhất cho Dashboard
  List<TransactionModel> get recentTransactions =>
      _transactions.take(4).toList();

  // ── Thống kê theo quan hệ ────────────────────────

  /// Tổng nhận theo từng quan hệ
  Map<String, double> get incomeByRelation {
    final map = <String, double>{};
    for (final t in _transactions.where((t) => t.isIncome)) {
      map[t.relation] = (map[t.relation] ?? 0) + t.amount;
    }
    // Sắp xếp giảm dần
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  /// Tổng cho theo từng quan hệ
  Map<String, double> get expenseByRelation {
    final map = <String, double>{};
    for (final t in _transactions.where((t) => !t.isIncome)) {
      map[t.relation] = (map[t.relation] ?? 0) + t.amount;
    }
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  // ── Thống kê theo ngày ───────────────────────────

  /// Tổng nhận/cho theo từng ngày (key = 'dd/MM')
  List<DailyStat> get dailyStats {
    final map = <String, DailyStat>{};
    for (final t in _transactions) {
      final key = DateFormat('dd/MM').format(t.date);
      final current = map[key] ?? DailyStat(date: t.date, key: key);
      map[key] = t.isIncome
          ? current.copyWith(income: current.income + t.amount)
          : current.copyWith(expense: current.expense + t.amount);
    }
    final list = map.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // ── CRUD ─────────────────────────────────────────

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    _transactions = await _repo.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> add(TransactionModel tx) async {
    await _repo.add(tx);
    await loadAll();
    _message = 'Đã lưu giao dịch!';
    notifyListeners();
  }

  Future<void> update(TransactionModel tx) async {
    await _repo.update(tx);
    await loadAll();
    _message = 'Đã cập nhật!';
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await loadAll();
    _message = 'Đã xóa giao dịch';
    notifyListeners();
  }

  /// ✅ Xóa toàn bộ dữ liệu (reset)
  Future<void> clearAll() async {
    await _repo.clearAll();
    await loadAll();
    _message = 'Đã xóa toàn bộ dữ liệu';
    notifyListeners();
  }

  void clearMessage() => _message = null;
}

// ── Model phụ cho thống kê theo ngày ─────────────

class DailyStat {
  final DateTime date;
  final String key;
  final double income;
  final double expense;

  const DailyStat({
    required this.date,
    required this.key,
    this.income = 0,
    this.expense = 0,
  });

  double get net => income - expense;

  DailyStat copyWith({double? income, double? expense}) {
    return DailyStat(
      date: date,
      key: key,
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }
}
