/// Model người dùng
class UserModel {
  final int? id;
  final String name;       // Họ tên
  final String username;   // Email hoặc SĐT
  final String password;   // Mật khẩu (plain text cho môn học)

  const UserModel({
    this.id,
    required this.name,
    required this.username,
    required this.password,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      username: map['username'] as String,
      password: map['password'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'username': username,
      'password': password,
    };
  }
}
