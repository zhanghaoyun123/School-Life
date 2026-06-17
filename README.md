# 趣生活 · 校园生活服务 APP

一款使用 Flutter + Riverpod + Hive 开发的校园生活一体化服务应用，面向大学生提供报修、失物招领、校园公告、活动报名、扫条码/OCR、天气查询等一站式服务。

## ✨ 功能模块

| 模块 | 功能说明 |
|------|---------|
| 🏠 首页 | 快速入口、校园公告列表、天气卡片（和风天气 JWT 认证） |
| 📋 校园公告 | 公告列表 + 详情，支持从学校后勤网站同步最新公告 |
| 🔧 后勤报修 | 报修表单（图片上传、分类、位置、描述），支持本地存储 |
| 🔍 失物招领 | 发布与查询丢失/拾获物品信息 |
| 🎯 活动报名 | 浏览与报名校园活动 |
| 📷 扫码/OCR | 调用原生相机进行条码扫描和 OCR 识别 |
| 👤 个人中心 | 登录、注册、修改资料、修改密码 |
| ⭐ 关于 | 应用信息 + 资料下载 + 一站式服务链接 |

## 🔧 技术栈

- **Flutter 3.24** + **Dart 3.x** (健全空安全)
- **Riverpod 2.5+** — 状态管理
- **Go Router 14.x** — 应用路由
- **Hive 2.2** — 本地 NoSQL 数据库
- **dio 5.x** — 网络请求
- **dart_jsonwebtoken** — Ed25519 JWT 签名（和风天气认证）
- **image_picker** — 相机/相册
- **permission_handler** — 权限管理

## 🚀 快速开始

### 环境要求

- Flutter SDK >= 3.24.0
- Android Studio / VS Code
- Android 模拟器或真机（API 21+）

### 安装与运行

```bash
# 1. 安装依赖
flutter pub get

# 2. 运行到 Android 设备
flutter run

# 3. 打包 APK
flutter build apk --debug   # 调试版
flutter build apk --release # 发布版
```

### 🌤️ 和风天气配置

天气功能采用和风天气 API + Ed25519 JWT 认证。如需启用：

1. 访问 <https://console.qweather.com> 注册并创建项目
2. 生成 Ed25519 密钥对并上传公钥
3. 在 [lib/config/qweather_config.dart](lib/config/qweather_config.dart) 填入：
   - `keyId`：凭据 ID
   - `projectId`：项目 ID
   - `privateKeyPem`：Ed25519 私钥

```bash
# 一键生成 Ed25519 密钥对（需安装 OpenSSL）
openssl genpkey -algorithm ED25519 -out ed25519-private.pem
openssl pkey -pubout -in ed25519-private.pem -out ed25519-public.pem
```

## 📁 项目结构

```
lib/
├── components/          # UI 组件库
├── config/              # 配置（和风天气等）
├── constants/           # 常量
├── data/                # 数据初始化与缓存
├── models/              # 数据模型（Hive 适配）
├── pages/               # 页面
├── providers/           # Riverpod 状态提供者
├── repositories/        # 数据仓库层（本地/网络）
│   └── impl/            # 实现（HiveLocal / QWeather / HTTP）
├── router/              # 路由配置
├── services/            # 业务服务（JWT/OCR/同步等）
├── theme/               # 设计系统（颜色/间距/字体/阴影）
└── utils/               # 工具函数
```

## 🔐 安全说明

⚠️ **请勿将 Ed25519 私钥提交到公开仓库！** 本仓库 `qweather_config.dart` 中的私钥内容已替换为占位符，本地开发时请替换为你自己的真实凭据。

- `.pem`、`.key` 文件已加入 `.gitignore`
- `qweather_config.dart` 中的私钥字段需自行替换

## 📱 打包

本项目已配置 `abiFilters` 支持三种架构：
- `arm64-v8a` — 现代 Android 手机
- `armeabi-v7a` — 旧款 Android 手机
- `x86_64` — Android 模拟器

```bash
flutter build apk --debug
# 输出：build/app/outputs/flutter-apk/app-debug.apk
```

## 📄 License

MIT
