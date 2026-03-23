import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<TransactionModel>> getAll() => _db.getAllTransactions();

  Future<int> add(TransactionModel tx) => _db.insertTransaction(tx);

  Future<int> update(TransactionModel tx) => _db.updateTransaction(tx);

  Future<int> delete(int id) => _db.deleteTransaction(id);

  Future<void> clearAll() => _db.clearAllTransactions();

  Future<void> switchUser(String uid) => _db.switchUser(uid);
}
