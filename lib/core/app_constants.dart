/// Hằng số toàn app
class AppConstants {
  AppConstants._();

  /// Danh sách quan hệ gia đình / người thân
  static const List<String> relations = [
    'Ông',
    'Bà',
    'Bố',
    'Mẹ',
    'Chú',
    'Bác',
    'Cô',
    'Dì',
    'Anh',
    'Chị',
    'Em',
    'Con',
    'Cháu',
    'Bạn bè',
    'Đồng nghiệp',
    'Khác',
  ];

  /// Nhóm quan hệ cho thống kê
  static const Map<String, List<String>> relationGroups = {
    'Ông bà': ['Ông', 'Bà'],
    'Bố mẹ': ['Bố', 'Mẹ'],
    'Họ hàng': ['Chú', 'Bác', 'Cô', 'Dì', 'Anh', 'Chị', 'Em', 'Con', 'Cháu'],
    'Bạn bè & Khác': ['Bạn bè', 'Đồng nghiệp', 'Khác'],
  };
}
