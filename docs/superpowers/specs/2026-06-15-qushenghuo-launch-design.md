# 趣生活 (SchoolLife) — Flutter 课程作业版设计文档

> 版本：v1.0 | 日期：2026-06-15 | 状态：设计已确认
> 项目类型：Android 校园生活服务 App（课程作业版）
> 交付物：源代码 + 可安装 APK

---

## 1. 项目背景与目标

### 1.1 项目背景

`趣生活`（英文名 `SchoolLife`）是面向大学生的校园生活服务 App，本设计文档针对**课程作业版**制定。当前 Flutter 项目 `E:\Android xiangmu\school life` 已具备基础的目录结构和 18 个空壳页面，但缺少数据层、OCR 集成、真实业务逻辑和可发布的构建配置。

### 1.2 目标

完成一款**可打包为 APK 提交课程作业**的 Flutter 校园生活 App，包含：

- **22 个页面**（严格按 `UI设计文档.md`）
- **资产保修核心流程**（含扫码 + OCR 文字识别）
- **失物招领**（含二手物品）
- **活动报名**
- **校园公告**
- **个人中心**

### 1.3 非目标（明确不做）

- ❌ 应用市场上架（小米/华为/OPPO/vivo/Google Play 等）
- ❌ 软件著作权登记
- ❌ 隐私政策 URL / 个保法合规
- ❌ Release 签名证书 / ProGuard 混淆
- ❌ 多 ABI 拆分 APK
- ❌ 上架审核材料（截图、免责函、营业执照等）

### 1.4 适用平台

- **Android**（minSdk 21 = Android 5.0；targetSdk 34 = Android 14）
- **iOS**：第一版不做

---

## 2. 核心决策

| 维度 | 决策 | 备注 |
|------|------|------|
| 应用名（中文） | 趣生活 | AndroidManifest label |
| 应用名（英文） | SchoolLife | 包名、目录名 |
| **包名** | `com.schoollife.app` | **锁定**（一旦写定不可改） |
| 最低支持 | Android 5.0 (API 21) | 覆盖 99% 设备 |
| iOS | 不做 | |
| 设计规范 | 严格按 `UI设计文档.md` | 已有完整 Token + 16 页设计 |
| 后端 | **纯本地 Hive** | 不接 EMAS、不接云 |
| 登录方式 | 学号 + 身份证后 6 位（首次强制改密） | 本地校验 |
| 种子数据 | 写死 JSON 首次启动导入 Hive | 5~10 条/类型 |
| 条形码识别 | Google ML Kit Barcode Scanning | QR Code 优先 |
| 文字描述识别 | 本地 Paddle-Lite（PP-OCRv3） | 17MB 打包进 APK |
| 天气 | 和风天气 API | 需 API Key |
| 状态管理 | Riverpod 2.x | |
| 路由 | go_router | |
| 调试签名 | **debug 签名** | 课程作业不需 release 签名 |

---

## 3. 整体架构

```
┌─────────────────────────────────────────────────────────────┐
│  Flutter App (趣生活)                                        │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────┐     │
│  │ UI 层        │  │ 状态管理     │  │ 业务服务层        │     │
│  │ 22 个页面    │  │ Riverpod    │  │ services/        │     │
│  │ 16 个组件    │←→│ AsyncNotif. │←→│ (鉴权/OCR/数据)  │     │
│  └─────────────┘  └─────────────┘  └──────────────────┘     │
│                              ↓                ↓              │
│                  ┌──────────────┐    ┌──────────────┐       │
│                  │ Hive 本地存储 │    │ MethodChannel │       │
│                  │ (替代后端)   │    │              │       │
│                  └──────────────┘    └──────┬───────┘       │
│                                              ↓               │
│                              ┌──────────────┴────────────┐  │
│                              ↓                            ↓  │
│                  ┌────────────────────┐  ┌────────────────┐ │
│                  │ BarcodePlugin      │  │ PaddleOcrPlugin│ │
│                  │ (ML Kit)           │  │ (Paddle-Lite)  │ │
│                  └────────────────────┘  └────────────────┘ │
│                              ↓                            ↓  │
│                       本地条形码推理                本地 OCR 推理│
└─────────────────────────────────────────────────────────────┘
```

**核心设计原则**：
- **离线优先**：扫码 + OCR 全部本地推理
- **本地数据**：Hive 替代所有后端
- **单一职责**：UI 不直接调 SDK，经 services 层
- **可降级**：OCR 失败 → 手动输入；Hive 损坏 → 重新种子

---

## 4. 技术栈

### 4.1 Flutter 依赖（pubspec.yaml）

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # 状态管理
  flutter_riverpod: ^2.5.0

  # 本地存储
  shared_preferences: ^2.2.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.0

  # 路由
  go_router: ^14.0.0

  # 相机/图片
  camera: ^0.10.5
  image_picker: ^1.0.0
  image: ^4.1.0

  # 工具
  intl: ^0.19.0
  permission_handler: ^11.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.0
  hive_generator: ^2.0.1
```

**❌ 砍掉的依赖**（对比"上架版"）：
- `dio`（无远程 API）
- `connectivity_plus`（无网络场景）
- `cached_network_image`（无网络图片）
- 任何 EMAS Flutter 包

### 4.2 Android 依赖

```kotlin
// android/app/build.gradle.kts
dependencies {
    // Google ML Kit Barcode
    implementation 'com.google.mlkit:barcode-scanning:17.2.0'
    // CameraX
    implementation 'androidx.camera:camera-core:1.3.0'
    implementation 'androidx.camera:camera-camera2:1.3.0'
    implementation 'androidx.camera:camera-lifecycle:1.3.0'
    implementation 'androidx.camera:camera-view:1.3.0'
    // Paddle-Lite 通过 .so 引入
}
```

---

## 5. 工程改造

### 5.1 包名规范化

**目标**：`com.example.school_life` → `com.schoollife.app`

**改动文件**：
1. `android/app/build.gradle.kts`：`applicationId`、`namespace`
2. `android/app/src/main/AndroidManifest.xml`：`package`（如还在用）
3. `android/app/src/main/kotlin/.../MainActivity.java`：包名
4. `android/app/src/main/res/`：目录路径
5. 根目录 `MainActivity.java` 旧路径删除

### 5.2 AndroidManifest 权限

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- 联网（和风天气 API） -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <!-- 相机（扫码 + OCR） -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />

    <!-- 存储（图片选择） -->
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />

    <application
        android:label="趣生活"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        ...>
    </application>
</manifest>
```

### 5.3 应用图标

按 `UI设计文档.md` 第 2.5 节"Claymorphism 风格"生成 Adaptive Icon：
- `mipmap-anydpi-v26/ic_launcher.xml`（Adaptive）
- `drawable/ic_launcher_foreground.png`（432×432）
- 6 个 mipmap 目录的 PNG

### 5.4 SDK 版本

| 项 | 值 |
|---|---|
| minSdk | 21 |
| targetSdk | 34 |
| compileSdk | 34 |
| abiFilters | `["armeabi-v7a", "arm64-v8a"]` |
| multiDexEnabled | true（Paddle-Lite 引入后方法数超 64K） |

### 5.5 签名（debug 即可）

课程作业用 **debug 签名**。最终构建命令：
```bash
flutter build apk --release  # 用 debug key 签名（课程作业可接受）
# 或
flutter build apk --debug    # 直接 debug APK
```

---

## 6. 数据层设计（本地 Hive）

### 6.1 Hive 表设计

```dart
// 用户
@HiveType(typeId: 1)
class User {
  @HiveField(0) String studentId;       // 主键
  @HiveField(1) String name;
  @HiveField(2) String idCardHash;     // SHA-256
  @HiveField(3) String? passwordHash;  // null = 初始密码
  @HiveField(4) String? phone;
  @HiveField(5) String? avatarPath;    // 本地图片路径
  @HiveField(6) String? school;
  @HiveField(7) String? major;
  @HiveField(8) int? grade;
}

// 报修
@HiveType(typeId: 2)
class Warranty {
  @HiveField(0) String id;              // UUID
  @HiveField(1) String assetCode;       // 扫码得到的编号
  @HiveField(2) String? assetName;      // 关联查询/手动
  @HiveField(3) String type;            // water/door/network/ac/other
  @HiveField(4) String location;
  @HiveField(5) String description;
  @HiveField(6) List<String> imagePaths;
  @HiveField(7) String status;          // pending/processing/done/cancelled
  @HiveField(8) String reporterId;
  @HiveField(9) String reporterName;
  @HiveField(10) String? reporterPhone;
  @HiveField(11) DateTime createdAt;
  @HiveField(12) DateTime updatedAt;
  @HiveField(13) String? handlerNotes;
}

// 失物招领（二手兼容）
@HiveType(typeId: 3)
class LostFound {
  @HiveField(0) String id;
  @HiveField(1) String type;            // lost/found/secondhand
  @HiveField(2) String title;
  @HiveField(3) double? price;          // 仅 secondhand 用
  @HiveField(4) String description;
  @HiveField(5) String location;
  @HiveField(6) String contact;
  @HiveField(7) List<String> imagePaths;
  @HiveField(8) String publisherId;
  @HiveField(9) String publisherName;
  @HiveField(10) String status;         // open/closed
  @HiveField(11) DateTime createdAt;
}

// 活动
@HiveType(typeId: 4)
class Activity {
  @HiveField(0) String id;
  @HiveField(1) String title;
  @HiveField(2) String? coverEmoji;     // 用 emoji 代替封面图（作业版）
  @HiveField(3) String? coverPath;      // 可选图片路径
  @HiveField(4) DateTime startTime;
  @HiveField(5) DateTime endTime;
  @HiveField(6) String location;
  @HiveField(7) String category;
  @HiveField(8) int capacity;
  @HiveField(9) int registered;
  @HiveField(10) String description;
  @HiveField(11) String status;         // active/full/ended
}

// 公告
@HiveType(typeId: 5)
class Notice {
  @HiveField(0) String id;
  @HiveField(1) String title;
  @HiveField(2) String summary;
  @HiveField(3) String content;
  @HiveField(4) String publisher;
  @HiveField(5) DateTime publishedAt;
  @HiveField(6) String category;
}

// 活动报名
@HiveType(typeId: 6)
class ActivityRegistration {
  @HiveField(0) String activityId;
  @HiveField(1) String userId;
  @HiveField(2) DateTime registeredAt;
}

// 失物招领发布缓存
@HiveType(typeId: 7)
class AppMeta {
  @HiveField(0) String key;
  @HiveField(1) String? value;
}
```

### 6.2 种子数据

**`assets/seed/users.json`**（首次启动导入）：
```json
[
  {"studentId": "2021001001", "name": "张三", "idCard": "110101200001011234", "phone": "13812345678", "school": "XX大学", "major": "计算机科学", "grade": 2021},
  {"studentId": "2021001002", "name": "李四", "idCard": "110101200001011235", "phone": "13812345679", "school": "XX大学", "major": "软件工程", "grade": 2021},
  {"studentId": "2021001003", "name": "王五", "idCard": "110101200001011236", "phone": "13812345680", "school": "XX大学", "major": "人工智能", "grade": 2022}
]
```

**`assets/seed/notices.json`**、`activities.json`、`lostfound.json`：每份 5~10 条示例数据。

### 6.3 首次启动逻辑

```dart
Future<void> seedDataIfNeeded() async {
  final meta = await Hive.openBox<AppMeta>('meta');
  if (meta.get('seeded') == 'true') return;
  
  // 导入 users
  final usersJson = await rootBundle.loadString('assets/seed/users.json');
  final users = (json.decode(usersJson) as List)
      .map((j) => User.fromJson(j)).toList();
  final userBox = await Hive.openBox<User>('users');
  await userBox.putAll({for (final u in users) u.studentId: u});
  
  // 导入 notices / activities / lostfound
  // ... 类似
  
  await meta.put('seeded', 'true');
}
```

### 6.4 登录流程

```
┌──────────┐  ①学号+身份证     ┌────────────┐
│ Flutter  │ ─────────────────→ │ LocalAuth  │ 查询 Hive.users
│ 登录页    │                    │ Service    │ 校验 idCardHash
└──────────┘ ←──────────────────┘            │ 校验通过返回 User
      ↓                                     └────────────┘
   ②首次登录？
   passwordHash == null
      ↓ 是
   强制跳 /change-password
      ↓
   ③新密码写回 Hive
   passwordHash = bcrypt(...)
   status = 'active'
```

**首登强制改密**：
- 登录成功后 `LocalAuthService` 检查 `user.passwordHash == null`
- 返回 `LoginResult.requiresPasswordChange`
- 路由拦截器强制跳 `/change-password`

---

## 7. OCR 集成方案

### 7.1 双引擎架构

| 引擎 | 用途 | 准确度 | 离线 |
|---|---|---|---|
| **Google ML Kit Barcode** | 设备条形码/二维码 | 99%+ | ✅ |
| **Paddle-Lite (PP-OCRv3)** | 手写/印刷故障描述 | 85%+ | ✅ |

### 7.2 整体流程

```
┌──────────────────────────────────────────┐
│ Flutter App                              │
│                                          │
│  lib/pages/warranty/                     │
│   ├── warranty_form_page.dart            │ ← 报修表单
│   ├── barcode_scan_page.dart             │ ← 扫码入口
│   └── ocr_text_page.dart                 │ ← OCR 文字入口
│           ↓                              │
│  lib/services/ocr/                       │
│   ├── barcode_service.dart               │ ← MethodChannel
│   ├── paddle_ocr_service.dart            │ ← MethodChannel
│   └── asset_parser.dart                  │ ← 编号解析
│           ↓ MethodChannel                │
│  android/app/src/main/java/              │
│   com/schoollife/app/plugins/            │
│   ├── BarcodePlugin.java                 │
│   ├── BarcodeScanActivity.java           │ ← ML Kit
│   └── PaddleOcrPlugin.java               │ ← Paddle-Lite
└──────────────────────────────────────────┘
```

### 7.3 Flutter 端接口

**BarcodeService**：
```dart
class BarcodeService {
  static const _channel = MethodChannel('com.schoollife.app/barcode');
  
  /// 启动扫码，识别后返回条形码内容
  static Future<String?> scanOnce() async {
    return await _channel.invokeMethod<String>('scanOnce');
  }
}
```

**PaddleOcrService**：
```dart
class PaddleOcrService {
  static const _channel = MethodChannel('com.schoollife.app/paddle_ocr');

  Future<void> init() async {
    await _channel.invokeMethod('init', {
      'modelDir': 'paddle_ocr/',
      'cpuThreads': 4,
    });
  }

  /// 识别图片中的所有文字块
  Future<List<OcrBlock>> recognize(String imagePath) async {
    final result = await _channel.invokeMethod('recognize', {'imagePath': imagePath});
    return (result as List).map((e) => OcrBlock.fromJson(e)).toList();
  }

  Future<void> dispose() async {
    await _channel.invokeMethod('dispose');
  }
}

class OcrBlock {
  final String text;
  final double confidence;
  final Rect boundingBox;
}
```

**AssetParser**（解析资产编号）：
```dart
class AssetParser {
  /// 校园固定资产条形码格式：a1 + 7位数字（如 a10900008）
  /// 或纯数字 6-8 位
  static String? parse(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s'), '');
    
    final m1 = RegExp(r'^[a-z]\d{7,8}$', caseSensitive: false).firstMatch(cleaned);
    if (m1 != null) return m1.group(0);
    
    final m2 = RegExp(r'^\d{6,8}$').firstMatch(cleaned);
    if (m2 != null) return m2.group(0);
    
    return null;
  }
}
```

### 7.4 Android 原生 Plugin（Java）

**`BarcodePlugin.java`**：
```java
public class BarcodePlugin implements MethodChannel.MethodCallHandler {
    private final Activity activity;
    private final MethodChannel channel;
    private MethodChannel.Result pendingResult;
    private static final int REQ_BARCODE = 9001;

    public BarcodePlugin(Activity activity, MethodChannel channel) {
        this.activity = activity;
        this.channel = channel;
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        if ("scanOnce".equals(call.method)) {
            pendingResult = result;
            Intent intent = new Intent(activity, BarcodeScanActivity.class);
            activity.startActivityForResult(intent, REQ_BARCODE);
        } else {
            result.notImplemented();
        }
    }

    public boolean onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == REQ_BARCODE && pendingResult != null) {
            String value = (resultCode == Activity.RESULT_OK) ? data.getStringExtra("value") : null;
            pendingResult.success(value);
            pendingResult = null;
            return true;
        }
        return false;
    }
}
```

**`BarcodeScanActivity.java`**（CameraX + ML Kit 实时识别）：
```java
public class BarcodeScanActivity extends AppCompatActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_barcode_scan);
        PreviewView previewView = findViewById(R.id.preview);
        
        BarcodeScanner scanner = BarcodeScanning.getClient();
        ListenableFuture<ProcessCameraProvider> providerFuture = 
            ProcessCameraProvider.getInstance(this);
        
        providerFuture.addListener(() -> {
            ProcessCameraProvider provider = providerFuture.get();
            Preview preview = new Preview.Builder().build();
            preview.setSurfaceProvider(previewView.getSurfaceProvider());
            
            ImageAnalysis analysis = new ImageAnalysis.Builder()
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .build();
            analysis.setAnalyzer(executor, imageProxy -> {
                InputImage input = InputImage.fromMediaImage(
                    imageProxy.getImage(), imageProxy.getImageInfo().getRotationDegrees());
                scanner.process(input)
                    .addOnSuccessListener(barcodes -> {
                        if (!barcodes.isEmpty()) {
                            String raw = barcodes.get(0).getRawValue();
                            Intent data = new Intent();
                            data.putExtra("value", raw);
                            setResult(Activity.RESULT_OK, data);
                            finish();
                        }
                    })
                    .addOnCompleteListener(t -> imageProxy.close());
            });
            
            provider.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA, preview, analysis);
        }, ContextCompat.getMainExecutor(this));
    }
}
```

**`PaddleOcrPlugin.java`**（参考 PaddlePaddle/Paddle-Lite-Demo 的 `ppocr_demo`）：
```java
public class PaddleOcrPlugin implements MethodChannel.MethodCallHandler {
    private OcrPredictor predictor;
    private final MethodChannel channel;
    private final Context context;

    public PaddleOcrPlugin(Context context, MethodChannel channel) {
        this.context = context;
        this.channel = channel;
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        switch (call.method) {
            case "init":
                String modelDir = call.argument("modelDir");
                int threads = call.argument("cpuThreads");
                try {
                    predictor = new OcrPredictor(context.getAssets(), modelDir, threads);
                    result.success(null);
                } catch (Exception e) {
                    result.error("INIT_ERROR", e.getMessage(), null);
                }
                break;
            case "recognize":
                String imagePath = call.argument("imagePath");
                try {
                    List<Map<String, Object>> blocks = predictor.run(imagePath);
                    result.success(blocks);
                } catch (Exception e) {
                    result.error("OCR_ERROR", e.getMessage(), null);
                }
                break;
            case "dispose":
                if (predictor != null) predictor.release();
                result.success(null);
                break;
            default:
                result.notImplemented();
        }
    }
}
```

### 7.5 资源打包

**`android/app/src/main/assets/paddle_ocr/`**：
- `ch_PP-OCRv3_det_infer.nb`（~3MB）
- `ch_PP-OCRv3_rec_infer.nb`（~12MB）
- `ch_PP-OCRv3_cls_infer.nb`（~1MB）
- `ppocr_keys_v1.txt`（~1MB）

总计约 17MB，**直接打包进 APK**。

**体积增量**：
- ML Kit barcode SDK：~3MB
- Paddle-Lite .so（arm64-v8a）：~5MB
- Paddle-Lite .so（armeabi-v7a）：~4MB
- PP-OCRv3 模型：~17MB
- **总计**：~29MB

---

## 8. 业务流程

### 8.1 资产保修完整流程

```
首页 → 报修申请
   ↓
报修表单页（默认空表单）
   ├─ 顶部"扫码"按钮 → BarcodeScanActivity（ML Kit）
   │     ↓ 识别 QR Code
   │     ↓ AssetParser.parse() 解析
   │     ↓ 成功 → 回填 assetCode
   │     ↓ 失败 → 提示"识别失败，请手动输入"
   ├─ 描述框右侧"📷 拍照"按钮 → OcrTextPage
   │     ↓ Paddle-Lite 识别
   │     ↓ 返回文字块列表
   │     ↓ 用户确认/编辑
   │     ↓ 回填 description
   ├─ 报修类型：下拉选择（水电/门窗/网络/空调/其他）
   ├─ 报修地点：手动输入
   └─ 联系人：自动填充当前用户姓名+手机
   ↓
[提交] → 写入 Hive.warranties → status='pending'
   ↓
跳报修详情页
```

### 8.2 报修状态流转

```
[pending] 待处理
   ├─ 用户主动取消 → [cancelled]
   ├─ 用户模拟"接单" → [processing]
   └─ 用户模拟"完成" → [done]
   
[processing] 处理中
   └─ 用户模拟"完成" → [done]
   
[done/cancelled] 终态
```

> 课程作业中"接单/完成"操作通过"我的报修"列表页的菜单模拟。

### 8.3 失物招领流程

```
失物招领列表
   ├─ TabBar：全部 / 失物 / 招领 / 二手
   ├─ 列表项：物品名 + 描述 + 地点 + 时间 + 类型标签
   └─ FAB"发布信息" → LostFoundFormPage
        ├─ 类型选择：失物 / 招领 / 二手
        ├─ 物品名 + 描述 + 地点 + 联系方式
        ├─ 二手额外字段：价格
        └─ 提交 → 写入 Hive
   ↓
点击列表项 → LostFoundDetailPage
```

### 8.4 活动报名流程

```
活动列表 → 活动详情 → "立即报名"
   ↓
报名确认 Dialog
   ↓ 确认
写入 Hive.activityRegistrations
   ↓
更新 Activity.registered += 1
   ↓
弹窗"报名成功" → 按钮变"已报名"
```

---

## 9. 状态管理

### 9.1 Riverpod Provider 结构

```dart
// 全局
final hiveInitProvider = FutureProvider<void>((ref) async {
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(WarrantyAdapter());
  Hive.registerAdapter(LostFoundAdapter());
  Hive.registerAdapter(ActivityAdapter());
  Hive.registerAdapter(NoticeAdapter());
  Hive.registerAdapter(ActivityRegistrationAdapter());
  await Hive.openBox<User>('users');
  await Hive.openBox<Warranty>('warranties');
  await Hive.openBox<LostFound>('lostfound');
  await Hive.openBox<Activity>('activities');
  await Hive.openBox<Notice>('notices');
  await Hive.openBox<ActivityRegistration>('registrations');
  await Hive.openBox<AppMeta>('meta');
  await seedDataIfNeeded();
});

final currentUserProvider = StateProvider<User?>((ref) => null);

// 业务
final authStateProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

final warrantyListProvider = AsyncNotifierProvider.family<WarrantyListNotifier, 
  List<Warranty>, String>(WarrantyListNotifier.new);

final noticeListProvider = AsyncNotifierProvider<NoticeListNotifier, List<Notice>>(
  NoticeListNotifier.new);

final lostFoundListProvider = AsyncNotifierProvider.family<LostFoundListNotifier, 
  List<LostFound>, LostFoundFilter>(LostFoundListNotifier.new);

final activityListProvider = AsyncNotifierProvider<ActivityListNotifier, List<Activity>>(
  ActivityListNotifier.new);

// OCR
final barcodeServiceProvider = Provider<BarcodeService>((ref) => BarcodeService());
final paddleOcrServiceProvider = Provider<PaddleOcrService>((ref) => PaddleOcrService());
```

### 9.2 路由（go_router）

```dart
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      // 鉴权守卫
      final user = ref.read(currentUserProvider);
      final loggedIn = user != null;
      final passwordChanged = user?.passwordHash != null;
      
      if (!loggedIn && state.matchedLocation != '/login') return '/login';
      if (loggedIn && !passwordChanged && state.matchedLocation != '/change-password') {
        return '/change-password?initial=true';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => LoginPage()),
      GoRoute(path: '/change-password', builder: (_, s) => 
        ChangePasswordPage(initial: s.uri.queryParameters['initial'] == 'true')),
      GoRoute(path: '/home', builder: (_, __) => HomePage()),
      GoRoute(path: '/scan', builder: (_, __) => BarcodeScanPage()),
      GoRoute(path: '/warranty/new', builder: (_, __) => WarrantyFormPage()),
      GoRoute(path: '/warranty/list', builder: (_, __) => WarrantyListPage()),
      GoRoute(path: '/warranty/:id', builder: (_, s) => 
        WarrantyDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/ocr', builder: (_, s) => 
        OcrTextPage(initialImage: s.extra as String?)),
      GoRoute(path: '/notices', builder: (_, __) => NoticeListPage()),
      GoRoute(path: '/notices/:id', builder: (_, s) => 
        NoticeDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/lostfound', builder: (_, __) => LostFoundListPage()),
      GoRoute(path: '/lostfound/new', builder: (_, __) => LostFoundFormPage()),
      GoRoute(path: '/lostfound/:id', builder: (_, s) => 
        LostFoundDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/activities', builder: (_, __) => ActivityListPage()),
      GoRoute(path: '/activities/:id', builder: (_, s) => 
        ActivityDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/feedback', builder: (_, __) => FeedbackPage()),
      GoRoute(path: '/profile', builder: (_, __) => ProfilePage()),
      GoRoute(path: '/profile/edit', builder: (_, __) => EditProfilePage()),
      GoRoute(path: '/about', builder: (_, __) => AboutPage()),
    ],
  );
});
```

---

## 10. 页面与组件

### 10.1 22 个页面（按 UI 文档）

| 业务组 | 页面 |
|---|---|
| **A. 鉴权** | 启动页、登录页、首次/主动改密页 |
| **B. 资产保修** | 扫码页、报修表单页（含扫码/OCR 入口）、OCR 文字页、报修列表、报修详情 |
| **C. 信息浏览** | 公告列表、公告详情、活动列表、活动详情 |
| **D. 互动** | 失物招领列表（含二手）、失物招领发布、失物招领详情、意见反馈 |
| **E. 个人中心** | 我的、编辑资料、关于我们、退出登录 |

### 10.2 16 个组件（严格按 UI 文档第 4 章）

`lib/components/`：
- `app_scaffold.dart` — 页面容器
- `service_card.dart` — 功能入口卡片
- `notice_card.dart` — 公告横幅
- `weather_card.dart` — 天气卡片
- `list_item.dart` — 通用列表项
- `empty_state.dart` — 空状态
- `error_state.dart` — 错误重试
- `loading_state.dart` — 加载骨架
- `primary_button.dart` — 主按钮
- `outline_button.dart` — 次按钮
- `form_field.dart` — 表单输入框
- `status_chip.dart` — 状态标签
- `image_picker_widget.dart` — 图片选择
- `confirm_dialog.dart` — 确认弹窗
- `bottom_tab_bar.dart` — 底部导航
- `section_header.dart` — 区块标题

### 10.3 设计 Token

**`lib/theme/`**：
- `app_colors.dart` — 色彩系统（`#0EA5E9` 等）
- `app_typography.dart` — 排版
- `app_spacing.dart` — 间距
- `app_radius.dart` — 圆角
- `app_shadows.dart` — 阴影

> 所有 Token 严格按 `UI设计文档.md` 第 2 章。

---

## 11. 演示数据

### 11.1 测试账号

```
学号：2021001001
初始密码：身份证后 6 位 = 011234
```

启动页或登录页下方显示，方便老师测试。

### 11.2 种子数据规模

| 类型 | 条数 | 内容 |
|---|---|---|
| 用户 | 3 | 张三、李四、王五 |
| 公告 | 5 | 放假/考试/网络/讲座/招聘 |
| 活动 | 5 | 歌手大赛/篮球赛/讲座/志愿/招聘 |
| 失物招领 | 6 | 校园卡/钥匙/手机/二手书/二手单车 |
| 报修（可选） | 0~3 | 演示用，不导入 |

### 11.3 天气 Mock

和风天气 API Key 在代码中常量（**作业版不做加密**）：
```dart
class WeatherConfig {
  static const apiKey = 'YOUR_QWEATHER_API_KEY';
  static const defaultCity = '101010100';  // 北京 city id
}
```

如果 API Key 失效或网络失败，UI 显示"加载失败，点击重试"。

---

## 12. 测试策略

| 层级 | 工具 | 范围 | 工作量 |
|---|---|---|---|
| 单元测试 | flutter_test | services/ 业务逻辑、AssetParser | 0.5d |
| Widget 测试 | flutter_test | 关键页面（登录/报修表单/OCR 回调） | 0.5d |
| 真机测试 | 手动 | 至少 2 台真机：低端 + 中端 | 0.5d |
| OCR 准确率 | 手动 | 收集 10 张真实条形码 + 5 张文字描述 | 0.5d |

**关键 P0 场景**：
- ✅ 登录：学号+身份证 → 首次改密 → 重新登录
- ✅ 报修：扫码（QR Code）→ OCR 描述 → 提交 → 列表显示
- ✅ 报修：OCR 失败 → 手动输入兜底
- ✅ 失物招领：发布 → 列表显示 → 详情查看
- ✅ 活动：报名 → 详情页显示"已报名"
- ✅ 真机：启动时间 < 3s，扫码 < 1s，OCR < 2s

---

## 13. 构建与交付

### 13.1 构建命令

```bash
# 1. 拉依赖
flutter pub get

# 2. 生成 Hive Adapter
flutter pub run build_runner build

# 3. 构建 APK（debug 签名）
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk

# 4. （可选）debug APK 给老师演示
flutter build apk --debug
```

### 13.2 交付物清单

```
e:\Android xiangmu\school life\
├── lib/                # 完整源码
├── android/            # Android 工程（含 java plugins）
├── assets/seed/        # 种子数据 JSON
├── pubspec.yaml
├── README.md           # 项目说明（如何运行）
├── UI设计文档.md        # 已有
├── PRD.md               # 已有
├── docs/                # 本设计文档
│   └── superpowers/specs/2026-06-15-qushenghuo-launch-design.md
├── 演示视频.mp4         # 5 分钟演示（可选）
└── 趣生活-release.apk   # 最终交付
```

### 13.3 README 内容

```markdown
# 趣生活 (SchoolLife) - 校园生活服务 App

## 简介
Flutter 校园生活服务 App 课程作业。

## 功能
- 资产保修（扫码 + OCR 文字识别）
- 失物招领（含二手物品交易）
- 活动报名
- 校园公告
- 个人中心

## 技术栈
- Flutter 3.44.2 + Dart 3.12.2
- Riverpod 状态管理
- Hive 本地数据库
- Google ML Kit 条形码识别
- Paddle-Lite 本地 OCR

## 测试账号
学号：2021001001
初始密码：011234（身份证后 6 位）

## 构建
\`\`\`bash
flutter pub get
flutter pub run build_runner build
flutter build apk --release
\`\`\`

## 目录
- \`lib/pages/\` - 22 个页面
- \`lib/components/\` - 16 个组件
- \`lib/services/\` - 业务服务
- \`lib/theme/\` - 设计 Token
- \`android/app/src/main/java/com/schoollife/app/\` - Android 原生 Plugin
```

---

## 14. 实施路线（17d ≈ 3~4 周）

### Phase 1（Week 1）：基础 + 鉴权
| Day | 任务 |
|---|---|
| 1 | 工程改造（包名/图标/权限/AndroidManifest） |
| 2-3 | 设计 Token + 16 个基础组件 |
| 4 | Hive 数据层 + Hive Adapter 生成 + 种子数据 |
| 5-6 | 路由 + 启动页 + 登录页 + 改密页 |
| 7 | 底部导航 + 首页 6 入口 |

### Phase 2（Week 2）：报修核心
| Day | 任务 |
|---|---|
| 8 | BarcodePlugin + BarcodeScanActivity（ML Kit 集成） |
| 9 | PaddleOcrPlugin + Paddle-Lite 接入（.so + 模型） |
| 10 | 报修表单页（扩展扫码/OCR 字段） |
| 11 | 报修列表 + 报修详情 + 状态模拟 |
| 12 | 集成联调（扫码 → 表单 → OCR → 提交 → 列表） |

### Phase 3（Week 3）：互动 + 信息浏览
| Day | 任务 |
|---|---|
| 13 | 失物招领列表（含二手 Tab） + 发布 + 详情 |
| 14 | 活动列表 + 详情 + 报名 |
| 15 | 公告列表 + 详情 + 天气卡片（和风 API） |
| 16 | 个人中心 + 编辑资料 + 反馈 + 关于 |

### Phase 4（Week 4）：测试 + 收尾
| Day | 任务 |
|---|---|
| 17 | 真机测试 + 修复 + APK 打包 + 演示视频 |

---

## 15. 风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| Paddle-Lite 集成卡住 | 2~3d 延期 | 优先做 ML Kit 条形码，OCR 后做 |
| Paddle-Lite 模型加载失败 | OCR 不可用 | 提示"自动识别失败，请手动输入" |
| Hive Adapter 编译问题 | 数据层延期 | 用 Hive 原始 API（无注解） |
| 真机包体太大 | 演示时下载慢 | 砍 x86 ABI |
| OCR 识别准确率低 | 体验差 | 提示"可手动编辑" |
| 老师测试时没网 | 天气加载失败 | 友好错误提示 |
| 相机权限被拒 | 扫码/OCR 不可用 | 引导到系统设置 |

---

## 16. 关键决策点（已确认）

- ✅ 目标：可打包 APK 课程作业（非上架）
- ✅ 包名：`com.schoollife.app`（锁定）
- ✅ iOS：第一版不做
- ✅ 后端：纯本地 Hive（不接 EMAS）
- ✅ 天气：和风 API（不 Mock）
- ✅ 失物招领：必须做
- ✅ 活动报名：必须做
- ✅ 二手市场：在失物招领发布页增加"二手"选项
- ✅ 数据模型：失物招领用 `type: lost/found/secondhand`
- ✅ OCR：ML Kit 条形码 + Paddle-Lite 文字
- ✅ 签名：debug 签名（不上架）
- ✅ Plugin 语言：Java
- ✅ 设计：严格按 `UI设计文档.md`

---

*本设计文档作为"趣生活"课程作业版实施的设计基础。任何范围变更需要重新评审。*
