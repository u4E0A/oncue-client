<div align="center">

# OnCue 客户端（`oncue-client`）

**基于 Flutter 的跨平台原生客户端，适配 [OnCue](https://github.com/u4E0A/oncue-core)（`0.1.0+1` · `io.github.u4e0a.oncue`）。**

[![Flutter](https://img.shields.io/badge/Flutter-Android%20%C2%B7%20iOS%20%C2%B7%20Windows%20%C2%B7%20macOS-02569B?logo=flutter&logoColor=white)](pubspec.yaml)
[![Dart SDK](https://img.shields.io/badge/Dart-%5E3.14.0-0175C2?logo=dart&logoColor=white)](pubspec.yaml)
[![Protocol](https://img.shields.io/badge/oncue--core-%3E%3D%200.1.0%20(%2Fapi%2Fv1)-0E7490)](https://github.com/u4E0A/oncue-core)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

[English](README.md) · **简体中文**

</div>

---

## 项目定位

`oncue-client` 是 OnCue 生态的桌面与移动端原生客户端，可连接任意自部署或托管的 [`oncue-core`](https://github.com/u4E0A/oncue-core)（`>= 0.1.0`）服务器。

- **支持平台**：Android（`compileSdk 37`、JDK 17）、iOS（`>= 15.0`）、Windows（Desktop C++）、macOS。*（暂不支持 Linux 桌面端。）*
- **应用标识**：`io.github.u4e0a.oncue`（Deep Link Schema：`oncue://`）

---

## 核心特性

- **多服务器连接**：支持添加与切换多个 OnCue 服务器，接入前自动探测 `GET /api/v1/capabilities`。
- **认证与邀请**：登录、注册、邀请码预览（`GET /api/v1/invites/{code}`）、邮箱验证、多设备会话管理，按服务器维度使用系统安全存储（`FlutterSecureStorage`）隔离凭据。
- **排期视图与快速创建**：
  - **时间轴**：顶部`本周弹性任务`区、按天分组排期列表、`此刻 HH:mm` 实时指示线、锁定状态切换及 5 秒撤销完成提示。
  - **7 日周视图**：支持周切换与 `08:00–22:00` 多列重叠泳道展示。
  - **状态看板**：按任务状态分栏浏览（待确认 / 等待前置 / 可执行 / 可选已完成）。
  - **快速创建**：不依赖 AI 即可直建任务，内建 30 视觉单位标题长度校验。
- **待处理队列**：集中处理任务确认、时间冲突、直接拒绝与协商回复、缺失时间补充、任务取消通知及跨团队排期协商。
- **任务详情抽屉/页面**：支持行内编辑与 `ripple-preview` 冲突检查、`If-Match` 乐观并发锁、按权限门控的 12 项任务流转动作、关联项目资料变更确认、附件上传/图片预览/下载/删除以及变更记录。
- **项目资料**：检索、新建及更新共享资料（区分`仅更新内容`与`修改说明（通知核对）`）。
- **SSE 实时同步与通知中心**：连接 `/api/v1/me/events`，持久化游标 `Last-Event-ID`，自动重连与未读补拉；支持通知分类筛选、一键全部已读及点击直达详情。
- **离线只读缓存与本地提醒**：按服务器隔离的 Drift SQLite 离线只读缓存（断网时显示离线提示并禁用写操作），以及基于 `flutter_local_notifications` 的开始前提醒（任务完成或取消时自动撤销已调度提醒）。
- **合规后台同步与桌面托盘**：前后台切换与网络恢复自动补拉；Windows / macOS 系统托盘常驻与开机自启可选；Android 可选开启前台同步通知与 WorkManager 定期补拉；iOS 支持 `BGAppRefreshTask`（`io.github.u4e0a.oncue.refresh`）。
- **能力探测驱动的套餐配额视图**：连接开源核心实例（`billing_enabled != true`）时完全隐藏；连接启用了计费能力的实例时展示套餐额度、历史订单、原生二维码/跳转结账与 `oncue://billing/result` 回跳刷新，并支持 `ENABLE_IN_APP_EXTERNAL_CHECKOUT` 商店合规开关。

---

## 应用截图

发布版本截图存放于 [`docs/screenshots/`](docs/screenshots/.gitkeep)（建议按 `android/`、`ios/`、`desktop/` 子目录归档）。

---

## 与 `oncue-core` 的协议兼容要求

`oncue-client`（`0.1.0+1`）对接 [`oncue-core`](https://github.com/u4E0A/oncue-core) `>= 0.1.0` 的 `/api/v1/*` 契约：

| 协议能力 | 要求说明 |
| -------- | -------- |
| 实例能力探测 | `GET /api/v1/capabilities`（读取站点信息、注册模式、邮箱验证、附件后端及商业能力标记） |
| 认证与会话 | Bearer Token 鉴权（`/api/v1/auth/*`、`/api/v1/invites/{code}`） |
| 路径风格工作区 ID | 支持保留 `personal/{user_id}` 中斜杠的路径编码（`encodeScopeIdPath`） |
| 乐观锁与幂等性 | `ETag` / `If-Match`、`Idempotency-Key`（UUID v4）与 RFC 7807 `application/problem+json` 错误体 |
| 实时事件流 | `/api/v1/me/events` SSE，支持 `Last-Event-ID`、`?after_event_id=` 与 15 秒 `: ping` 心跳 |
| 附件安全下载 | `/api/v1/attachments/{id}/download`；遵循 `302` 预签名跳转时不附带 `Authorization` 头 |
| 可选计费接口 | 当 `commercial.billing_enabled == true` 时启用 `/api/v1/billing/*` |

架构设计与多平台推送细节见 [docs/architecture.md](docs/architecture.md) 与 [docs/push-architecture.md](docs/push-architecture.md)。

---

## 构建与运行指南

### 环境要求

- **Flutter** 与 **Dart SDK** `^3.14.0`
- **Android**：Android SDK（包含与 `compileSdk = 37` 匹配的平台 SDK）与 **JDK 17**
- **iOS / macOS**：macOS + **Xcode** 与 CocoaPods（iOS 最低部署目标 `15.0`）
- **Windows**：Visual Studio（勾选「使用 C++ 的桌面开发」）并开启 Windows 开发者模式

推荐将 `PUB_CACHE` 与 `GRADLE_USER_HOME` 保持在项目目录内部（`.pub-cache/`、`.gradle-home/`），避免污染全局环境。

### 1. 拉取代码、生成代码与运行测试

```bash
git clone https://github.com/u4E0A/oncue-client.git
cd oncue-client
```

<details open>
<summary><b>Windows（PowerShell）</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 静态分析与单元测试 / 组件测试
flutter analyze
flutter test --reporter expanded
```

</details>

<details>
<summary><b>macOS（bash / zsh）</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 静态分析与单元测试 / 组件测试
flutter analyze
flutter test --reporter expanded
```

</details>

### 2. 各平台构建

<details open>
<summary><b>Android</b></summary>

确保 `android/local.properties` 配置了 `sdk.dir` 与 `flutter.sdk`。正式分发前请在 `android/key.properties` 中配置签名（`android/app/build.gradle.kts` 默认在未配置正式签名时回退为 debug 密钥）。

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
$env:GRADLE_USER_HOME = "$PWD\.gradle-home"
flutter build apk --debug
# 正式发布包（需先配置 key.properties）：
flutter build appbundle --release
```

</details>

<details>
<summary><b>iOS 与 macOS（需在 macOS 上使用 Xcode）</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"

# iOS（默认 ENABLE_IN_APP_EXTERNAL_CHECKOUT=false，符合 App Store 审核规范）
flutter build ios --release

# macOS
flutter build macos --release
```

如需在企业分发/测试版本开启外部结账入口：

```bash
flutter build ios --release --dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true
```

</details>

<details>
<summary><b>Windows 桌面端</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter build windows --release
```

</details>

### 3. 连接本地 `oncue-core` 实例

在本地启动 `oncue-core` 后：

- **Android 模拟器**：填写 `http://10.0.2.2:8000`
- **桌面端 / iOS 模拟器**：填写 `http://127.0.0.1:8000`
- **真机调试**：启动服务端时监听 `0.0.0.0:8000` 并填写局域网 IP（或生产 HTTPS 域名）。

---

## 商店合规编译开关

可通过 `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true|false` 覆盖各平台默认值：

- **iOS**：默认 `false`（仅展示当前套餐与配额用量，隐藏站外购买链接）。
- **Android / Windows / macOS**：默认 `true`。

---

## 参与贡献与安全

- 贡献指引见 [CONTRIBUTING.md](CONTRIBUTING.md)，版本记录见 [CHANGELOG.md](CHANGELOG.md)。
- 安全漏洞请按 [SECURITY.md](SECURITY.md) 通过 GitHub Private Vulnerability Reporting 私密上报。

## 许可证

基于 [Apache License 2.0](LICENSE) 开源发布。
