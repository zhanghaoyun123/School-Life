import 'models.dart';

class NoticeService {
  static final List<Notice> _data = [
    const Notice(
      id: '1',
      title: '关于2026年暑假放假安排的通知',
      summary: '各学院、各部门：根据学校工作安排，现将2026年暑假放假安排通知如下...',
      content: '各学院、各部门：\n\n'
          '根据学校工作安排，现将2026年暑假放假安排通知如下：\n\n'
          '一、学生放假时间\n'
          '2026年7月10日（星期五）至2026年8月28日（星期五），共计50天。'
          '8月29日、30日报到注册，8月31日正式上课。\n\n'
          '二、教职工放假时间\n'
          '2026年7月13日（星期一）至2026年8月26日（星期三），共计45天。'
          '8月27日正式上班。\n\n'
          '三、工作要求\n'
          '1. 放假前各学院、各部门要认真做好安全检查和隐患排查工作。\n'
          '2. 假期期间要安排值班人员，确保信息畅通。\n'
          '3. 学生离校前请关好门窗、断水断电，注意交通安全。\n'
          '4. 假期留校学生需提前向所在学院报备。\n\n'
          '特此通知。',
      author: '教务处',
      date: '2026-06-10',
    ),
    const Notice(
      id: '2',
      title: '关于期末考试安排的通知',
      summary: '本学期期末考试将于2026年6月25日至7月5日进行，请各位同学做好复习准备...',
      content: '各学院、各位同学：\n\n'
          '本学期期末考试安排如下：\n\n'
          '一、考试时间：2026年6月25日至7月5日\n'
          '二、考试地点：详见各学院通知\n'
          '三、注意事项：\n'
          '1. 请携带学生证和身份证参加考试\n'
          '2. 提前15分钟到达考场\n'
          '3. 严格遵守考试纪律\n\n'
          '请各位同学认真复习，预祝取得好成绩！',
      author: '教务处',
      date: '2026-06-08',
    ),
    const Notice(
      id: '3',
      title: '关于校园网络维护的公告',
      summary: '定于6月15日晚22:00至次日6:00进行校园网络升级维护，届时网络将暂停服务...',
      content: '全校师生：\n\n'
          '为提升校园网络服务质量，信息中心将于2026年6月15日（周一）晚22:00至次日6:00'
          '进行校园网络核心设备升级维护。\n\n'
          '维护期间，校园网（含WiFi）将暂停提供服务，请各位师生提前做好安排。\n\n'
          '如有疑问请联系信息中心：87654321\n\n'
          '给您带来不便，敬请谅解。',
      author: '信息中心',
      date: '2026-06-05',
    ),
  ];

  static Future<List<Notice>> getList() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data;
  }

  static Future<Notice?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _data.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<Notice?> getLatest() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _data.isNotEmpty ? _data.first : null;
  }
}

class RepairService {
  static final List<RepairOrder> _data = [
    const RepairOrder(
      id: '1',
      type: '水电故障',
      location: '3号宿舍楼502室',
      description: '水龙头漏水，无法关闭，需要尽快维修...',
      status: '处理中',
      date: '2026-06-12',
    ),
    const RepairOrder(
      id: '2',
      type: '门窗家具',
      location: '图书馆3楼自习室',
      description: '窗户关不上，冷风直灌影响自习...',
      status: '已完成',
      date: '2026-06-01',
    ),
    const RepairOrder(
      id: '3',
      type: '网络故障',
      location: '教学楼A栋205',
      description: '教室WiFi信号差，无法连接校园网...',
      status: '待处理',
      date: '2026-06-05',
    ),
  ];

  static Future<List<RepairOrder>> getList() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data;
  }

  static Future<RepairOrder?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _data.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}

class ActivityService {
  static final List<Activity> _data = [
    const Activity(
      id: '1',
      title: '校园歌手大赛',
      time: '2026-06-20 19:00 - 21:30',
      location: '大学生活动中心大礼堂',
      currentCount: 126,
      maxCount: 200,
      status: '热招中',
      category: '文艺活动',
      description: '为丰富校园文化生活，展现当代大学生青春风采，校团委决定举办2026年校园歌手大赛。'
          '本次大赛面向全校学生开放报名，分为初赛、复赛和决赛三个阶段。'
          '奖项设置：冠军奖金2000元+奖杯，亚军奖金1000元+证书，季军奖金500元+证书，最佳人气奖奖金300元+证书。',
    ),
    const Activity(
      id: '2',
      title: '春季篮球联赛',
      time: '2026-06-15 14:00 - 18:00',
      location: '体育馆',
      currentCount: 48,
      maxCount: 64,
      status: '即将开始',
      category: '体育活动',
      description: '为促进校园体育文化，增强学生体质，体育部将举办春季篮球联赛。'
          '各学院可组队报名参赛，每队5-8人。比赛采用淘汰制，最终决出冠亚季军。'
          '欢迎各位篮球爱好者踊跃报名！',
    ),
    const Activity(
      id: '3',
      title: '编程马拉松',
      time: '2026-06-25 08:00 - 20:00',
      location: '创新实验室',
      currentCount: 30,
      maxCount: 50,
      status: '报名中',
      category: '科技创新',
      description: '计算机协会将举办24小时编程马拉松活动。'
          '参赛者需在24小时内完成指定的编程挑战项目。'
          '不限编程语言和技术栈，鼓励创新思维的发挥。'
          '优秀作品将获得丰厚奖品和证书。',
    ),
  ];

  static Future<List<Activity>> getList() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data;
  }

  static Future<Activity?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _data.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}

class LostFoundService {
  static final List<LostFoundItem> _data = [
    const LostFoundItem(
      id: '1',
      title: '校园卡',
      description: '在图书馆二楼自习区第三排座位捡到一张校园卡，卡面有轻微磨损，背面贴有蓝色卡通贴纸。请失主看到后尽快联系我。',
      location: '图书馆',
      date: '2026-06-12 15:30',
      type: '失物',
      contact: '138****5678',
      status: '尚未认领',
    ),
    const LostFoundItem(
      id: '2',
      title: '钥匙串',
      description: '在教学楼A栋一楼大厅捡到一串钥匙，上面有蓝色小挂饰和一枚优盘。请失主联系我认领。',
      location: '教学楼A',
      date: '2026-06-11 10:00',
      type: '招领',
      contact: '139****1234',
      status: '尚未认领',
    ),
    const LostFoundItem(
      id: '3',
      title: '笔记本',
      description: '在3号教学楼自习室遗失了一本黑色硬壳笔记本，封面有姓名缩写。内含复习笔记，非常重要，如有拾到请务必联系！',
      location: '3号教学楼',
      date: '2026-06-10 08:30',
      type: '失物',
      contact: '137****9012',
      status: '尚未找到',
    ),
  ];

  static Future<List<LostFoundItem>> getList() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data;
  }

  static Future<LostFoundItem?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _data.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }
}

class UserService {
  static const UserProfile _profile = UserProfile(
    nickname: '张三',
    studentId: '20240001',
    phone: '138****5678',
  );

  static Future<UserProfile> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _profile;
  }
}

class WeatherService {
  static const WeatherInfo _weather = WeatherInfo(
    condition: '晴天',
    temperature: 26,
    city: '上海',
    weekday: '星期一',
  );

  static Future<WeatherInfo> getCurrent() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _weather;
  }
}

class ServiceEntryService {
  static final List<ServiceEntry> _entries = const [
    ServiceEntry(label: '校园公告', route: '/notices'),
    ServiceEntry(label: '报修申请', route: '/repair-form'),
    ServiceEntry(label: '失物招领', route: '/lost-found'),
    ServiceEntry(label: '活动报名', route: '/activities'),
    ServiceEntry(label: '意见反馈', route: '/feedback'),
    ServiceEntry(label: '个人中心', route: '/profile'),
  ];

  static List<ServiceEntry> getEntries() => _entries;
}