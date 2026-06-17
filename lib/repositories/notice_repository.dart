// 公告仓库抽象接口
import '../models/notice.dart';

abstract class NoticeRepository {
  /// 取所有公告（按置顶 + 时间倒序）
  Future<List<Notice>> getAll();

  /// 取单条
  Future<Notice?> getById(String id);

  /// 保存 / 更新
  Future<void> save(Notice notice);

  /// 删除
  Future<void> delete(String id);
}
