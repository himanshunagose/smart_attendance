import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String password;

  @HiveField(3)
  final String role; // 'admin' or 'employee'

  UserModel({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
  });
}
