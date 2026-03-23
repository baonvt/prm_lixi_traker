import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<UserModel?> login(String username, String password) =>
      _db.login(username, password);

  Future<int> register(UserModel user) => _db.register(user);
}
