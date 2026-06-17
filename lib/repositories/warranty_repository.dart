// 资产保修仓库抽象接口
import '../models/warranty.dart';

abstract class WarrantyRepository {
  /// 列出某用户的所有报修
  Future<List<Warranty>> getByStudent(String studentId);

  /// 列出全部（管理员视角）
  Future<List<Warranty>> getAll();

  Future<Warranty?> getById(String id);

  Future<void> save(Warranty item);

  Future<void> delete(String id);
}
