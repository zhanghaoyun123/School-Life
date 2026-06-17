// TODO: 阿里云 EMAS 接入时启用
// 当前类文件整体被注释掉，避免编译错误。
// 启用方法：取消下面所有 // 注释 + pubspec.yaml 加入 EMAS SDK + repository_providers.dart 切换实现

// import '../../models/user.dart';
// import '../user_repository.dart';
//
// class EmasUserRepository implements UserRepository {
//   final Object _emas; // AliyunEmasService
//   EmasUserRepository(this._emas);
//
//   @override
//   Future<User?> getById(String studentId) async {
//     // return await _emas.fetchUser(studentId);
//     throw UnimplementedError();
//   }
//
//   @override
//   Future<List<User>> getAll() async => [];
//
//   @override
//   Future<void> save(User user) async {
//     // await _emas.updateUser(user);
//   }
//
//   @override
//   Future<void> delete(String studentId) async {
//     // await _emas.deleteUser(studentId);
//   }
// }
