class AppOptions {
  AppOptions._();

  // ─── 报修 ───

  static const List<String> deviceTypes = ['电脑', '手机', '平板', '其他'];

  static const List<String> warrantyLocations = [
    '教室',
    '宿舍',
    '图书馆',
    '实验室',
    '办公室',
    '其他',
  ];

  static const List<String> campuses = ['郑州校区', '兰考校区'];

  static const List<String> assetCategories = ['固定资产', '非固定资产'];

  static const List<String> repairCategories = ['水', '电', '木泥', '智能门锁'];

  // ─── 公告 ───

  static const List<String> noticeTabs = ['全部', '紧急', '普通', '活动'];

  static const List<String?> noticeCategories = [null, '紧急', '普通', '活动'];

  // ─── 活动 ───

  static const Map<String?, String> activityTabs = {
    null: '全部',
    'upcoming': '报名中',
    'ongoing': '进行中',
    'finished': '已结束',
  };

  // ─── 失物招领 ───

  static const List<MapEntry<String, String>> lostFoundTabs = [
    MapEntry('lost', '寻物'),
    MapEntry('found', '招领'),
    MapEntry('secondhand', '二手'),
  ];

  // ─── 反馈 ───

  static const Map<String, String> feedbackTypes = {
    'bug': 'Bug 反馈',
    'suggestion': '功能建议',
    'other': '其他',
  };
}