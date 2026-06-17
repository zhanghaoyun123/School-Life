// TODO: 阿里云 EMAS 接入时启用
// 阿里云 EMAS 鉴权实现：登录走 EMAS SDK
// 接入步骤：
//   1) pubspec.yaml 加入 aliyun_emas / emas_auth 等 SDK
//   2) 在 main.dart 注入 EmasService 单例
//   3) 取消下面注释，repository_providers.dart 中切换为 EmasAuthRepository
//   4) Hive box 数据可作为离线缓存保留

// import '../../models/user.dart';
// import '../auth_repository.dart';
//
// class EmasAuthRepository implements AuthRepository {
//   final Object _emas; // 实际类型：AliyunEmasService
//   EmasAuthRepository(this._emas);
//
//   @override
//   Future<AuthResult> login({required String studentId, required String password}) async {
//     // final token = await _emas.signIn(studentId, password);
//     // final user = await _emas.fetchUserInfo(token);
//     // return AuthResult(success: true, user: user);
//     throw UnimplementedError('EMAS 鉴权未启用');
//   }
//
//   @override
//   Future<AuthResult> changePassword({
//     required String studentId,
//     required String oldPassword,
//     required String newPassword,
//   }) async {
//     throw UnimplementedError();
//   }
//
//   @override
//   Future<void> logout() async {
//     // await _emas.signOut();
//   }
//
//   @override
//   Future<User?> currentUser() async => null;
//
//   @override
//   Future<bool> mustChangePassword() async => false;
// }
