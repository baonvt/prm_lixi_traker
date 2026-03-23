
class TransactionModel {
  final int? id;
  final String personName;   // Tên người (VD: Cô Ba, Bác Năm)
  final double amount;       // Số tiền
  final bool isIncome;       // true = nhận, false = cho
  final String wallet;       // Ví: Ví chính, Tiền mặt, Thẻ tín dụng
  final String? note;        // Ghi chú
  final DateTime date;       // Ngày giao dịch

  const TransactionModel({
    this.id,
    required this.personName,
    required this.amount,
    required this.isIncome,
    required this.wallet,
    this.note,
    required this.date,
  });

  /// Chuyển từ Map (SQLite) sang TransactionModel
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      personName: map['person_name'] as String,
      amount: (map['amount'] as num).toDouble(),
      isIncome: (map['is_income'] as int) == 1,
      wallet: map['wallet'] as String,
      note: map['note'] as String?,
      date: DateTime.parse(map['date'] as String),
    );
  }

  /// Chuyển từ TransactionModel sang Map để lưu SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'person_name': personName,
      'amount': amount,
      'is_income': isIncome ? 1 : 0,
      'wallet': wallet,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  /// Tạo bản sao có thể thay đổi một số trường
  TransactionModel copyWith({
    int? id,
    String? personName,
    double? amount,
    bool? isIncome,
    String? wallet,
    String? note,
    DateTime? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      wallet: wallet ?? this.wallet,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }
}
