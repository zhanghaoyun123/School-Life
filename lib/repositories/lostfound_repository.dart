// 失物招领/二手仓库抽象接口
import '../models/lostfound.dart';

abstract class LostFoundRepository {
  Future<List<LostFound>> getAll();

  /// 按 type 过滤：lost / found / secondhand
  Future<List<LostFound>> getByType(String type);

  Future<LostFound?> getById(String id);

  Future<void> save(LostFound item);

  Future<void> delete(String id);
}
