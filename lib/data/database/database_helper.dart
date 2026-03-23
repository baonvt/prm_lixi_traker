import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/transaction_model.dart';
import '../models/user_model.dart';

/// Quản lý SQLite database
/// Singleton pattern - chỉ một instance duy nhất trong toàn app
class DatabaseHelper {
  String _uid = 'default';
  String get _dbName => 'lixi_tracker_$_uid.db';
  static const int _dbVersion = 2; // ▲ Bump khi thay đổi schema

  // Singleton
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Chuyển đổi account -> Đóng DB cũ, trỏ sang DB mới
  Future<void> switchUser(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  /// Lấy database, tạo mới nếu chưa có
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Hỗ trợ Windows/Linux qua sqflite_common_ffi
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  // ── Schema ──────────────────────────────────────────────────

  /// Tạo bảng khi khởi tạo database lần đầu (v2)
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        username TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        person_name TEXT    NOT NULL,
        relation    TEXT    NOT NULL DEFAULT 'Khác',
        amount      REAL    NOT NULL,
        is_income   INTEGER NOT NULL DEFAULT 1,
        wallet      TEXT    NOT NULL DEFAULT 'Ví chính',
        note        TEXT,
        date        TEXT    NOT NULL
      )
    ''');

    // User mặc định
    await db.insert('users', {
      'name': 'Người dùng Demo',
      'username': 'demo',
      'password': '123456',
    });
  }

  /// Migration khi DB version cũ hơn
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v1 -> v2: thêm cột relation
      await db.execute(
        "ALTER TABLE transactions ADD COLUMN relation TEXT NOT NULL DEFAULT 'Khác'",
      );
    }
  }

  // ══════════════════════════════════
  //  CRUD - Transactions
  // ══════════════════════════════════

  /// Thêm giao dịch mới
  Future<int> insertTransaction(TransactionModel tx) async {
    final db = await database;
    return await db.insert('transactions', tx.toMap());
  }

  /// Lấy tất cả giao dịch, mới nhất trước
  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final rows = await db.query('transactions', orderBy: 'date DESC');
    return rows.map(TransactionModel.fromMap).toList();
  }

  /// Cập nhật giao dịch
  Future<int> updateTransaction(TransactionModel tx) async {
    final db = await database;
    return await db.update(
      'transactions',
      tx.toMap(),
      where: 'id = ?',
      whereArgs: [tx.id],
    );
  }

  /// Xóa giao dịch theo id
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// ✅ Xóa TOÀN BỘ dữ liệu giao dịch (reset)
  Future<void> clearAllTransactions() async {
    final db = await database;
    await db.delete('transactions');
  }

  // ══════════════════════════════════
  //  CRUD - Users
  // ══════════════════════════════════

  /// Đăng nhập - kiểm tra username và password
  Future<UserModel?> login(String username, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  /// Đăng ký tài khoản mới
  Future<int> register(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }
}
