<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/logo-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/logo-light.svg" />
  <img alt="OnCue" src="docs/assets/logo-light.svg" width="210" />
</picture>

<h3>跨平台桌面与移动客户端</h3>

**OnCue 的跨平台桌面与移动客户端——随时随地协调团队排期、处理待办协商，并支持离线查看日程。**

[![CI](https://github.com/u4E0A/oncue-client/actions/workflows/ci.yml/badge.svg)](https://github.com/u4E0A/oncue-client/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/u4E0A/oncue-client?include_prereleases&label=Release)](https://github.com/u4E0A/oncue-client/releases)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%C2%B7%20iOS%20%C2%B7%20Windows%20%C2%B7%20macOS-02569B?logo=flutter&logoColor=white)](pubspec.yaml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

[下载安装](#下载安装) · [核心亮点](#核心亮点) · [源码构建](#源码构建) · [English](README.md)

<br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/desktop/timeline-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/desktop/timeline-light.png" />
  <img alt="OnCue 桌面端时间轴" src="docs/screenshots/desktop/timeline-light.png" width="880" />
</picture>
<br />
<table>
  <tr>
    <td align="center" width="46%">
      <img alt="桌面端 7 日周视图" src="docs/screenshots/desktop/week-light.png" width="390" /><br />
      <sub><b>桌面端 7 日周视图</b></sub>
    </td>
    <td align="center" width="27%">
      <img alt="移动端（浅色）" src="docs/screenshots/android/mobile-timeline-light.png" width="160" /><br />
      <sub><b>移动端（浅色）</b></sub>
    </td>
    <td align="center" width="27%">
      <img alt="移动端（深色）" src="docs/screenshots/android/mobile-timeline-dark.png" width="160" /><br />
      <sub><b>移动端（深色）</b></sub>
    </td>
  </tr>
</table>

</div>

---

## 下载安装

需配合自部署或托管的 [`oncue-core`](https://github.com/u4E0A/oncue-core)（`>= 0.1.0`）服务端使用。预编译安装包发布在 [GitHub Releases](https://github.com/u4E0A/oncue-client/releases)：

| 平台 | 安装包 | 说明 |
| ---- | ------ | ---- |
| **Windows（安装版）** | `OnCue-*-windows-x64-setup.exe` | 默认当前用户安装（无需管理员权限），创建快捷方式并注册 `oncue://` 链接 *（未做商业签名，SmartScreen 弹窗点击「更多信息 -> 仍要运行」即可）* |
| **Windows（便携版）** | `OnCue-*-windows-x64-portable.zip` | 解压即用（直接运行 `OnCue.exe`，运行数据全量保存在同级 `portable_data/` 中） |
| **Android** | `OnCue-*-android-arm64-v8a.apk` / `universal.apk` | 使用官方发布密钥签名，附带 `SHA256SUMS.txt` 可供校验 |
| **macOS（通用版）** | `OnCue-*-macos-universal.dmg` | Apple Silicon 与 Intel 社区通用包：拖拽 `OnCue.app` 至 `Applications` *（未做商业签名，首次打开请在「系统设置 -> 隐私与安全性」点击「仍要打开」，或执行 `xattr -cr /Applications/OnCue.app`）* |
| **iOS** | 源码编译（`Xcode`） | 暂缓预编译分发，支持在 macOS 上源码构建；暂不支持 Linux 桌面端 |

---

## 核心亮点

- **多服务器隔离切换**：支持添加多个 OnCue 服务器、入驻前预览邀请码，并按服务器实例严格隔离登录凭据与本地缓存。
- **时间轴、7 日周视图与状态看板**：多端对齐的三套视图与快速创建，断网或未配置 AI 也能顺畅查看与录入任务。
- **待处理队列与冲突预览**：一站完成任务确认、改期协商、转派与直接拒绝；编辑排期前实时预览关联任务影响，并随时确认共享项目资料变更。
- **任务附件支持**：在任务详情内直接上传文件、预览图片或安全下载资料。
- **离线只读缓存与本地提醒**：无网环境下可浏览已同步的近期日程（写操作自动灰显保护），并在任务完成或取消时自动撤销临期系统提醒。
- **桌面托盘与合规后台同步**：Windows / macOS 支持系统托盘常驻与开机自启（便携版自动隐藏自启项）；移动端前后台切换自动补拉未读通知，并遵循各平台省电与后台规范。

---

## 源码构建

### 环境要求

- **Flutter** 与 **Dart SDK** `^3.14.0`
- **Android**：Android SDK（包含平台 SDK `37`）与 **JDK 17**
- **iOS / macOS**：macOS + **Xcode** 与 CocoaPods（iOS `15.0+`）
- **Windows**：Visual Studio（「使用 C++ 的桌面开发」）并开启 Windows 开发者模式

推荐将 `PUB_CACHE` 与 `GRADLE_USER_HOME` 保留在项目目录内（`.pub-cache/`、`.gradle-home/`）。

### 准备依赖与运行测试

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

flutter analyze
flutter test --reporter expanded
```

</details>

### 各平台构建

<details>
<summary><b>Android</b></summary>

在 `android/local.properties` 配置 `sdk.dir` 与 `flutter.sdk`。未配置 `android/key.properties` 时仅用于本地 debug 调试，正式分发请务必配置正式签名。

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
$env:GRADLE_USER_HOME = "$PWD\.gradle-home"
flutter build apk --debug
# 配置 key.properties 后打正式包：
flutter build appbundle --release
```

</details>

<details>
<summary><b>iOS 与 macOS（macOS + Xcode）</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter build ios --release
flutter build macos --release
```

</details>

<details>
<summary><b>Windows 桌面端</b></summary>

```powershell
$env:PUB_CACHE = "$PWD/.pub-cache"
flutter build windows --release
```

</details>

连接本地 `oncue-core` 调试时：Android 模拟器使用 `http://10.0.2.2:8000`，桌面端 / iOS 模拟器使用 `http://127.0.0.1:8000`，真机局域网调试请让服务端监听 `0.0.0.0:8000`。

---

## 技术细节与相关文档

- **应用标识与链接协议**：`io.github.u4e0a.oncue`（`oncue://`）
- **协议与架构文档**：对接 `oncue-core >= 0.1.0`（`/api/v1/*`）；客户端架构与推送机制见 [docs/architecture.md](docs/architecture.md) 与 [docs/push-architecture.md](docs/push-architecture.md)。
- **多语言与翻译适配**：新增或校对客户端语言请见 [docs/localization.md](docs/localization.md)。
- **默认服务编译注入**：支持在构建时通过 `--dart-define=DEFAULT_SERVER_URL=<url>` 与 `--dart-define=DEFAULT_SERVER_NAME=<名称>` 注入默认入口地址，同时保留自部署服务器切换入口（源码默认留空；发布流水线优先读取 GitHub Actions 仓库变量，未配置时使用 `.example` 占位示例）。
- **商店合规开关**：支持通过 `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true|false` 覆盖平台默认值（iOS 默认 `false`，Android/Windows/macOS 默认 `true`；连接开源服务器时计费界面会自动完全隐藏）。
- **截图目录**：[`docs/screenshots/`](docs/screenshots/)
- **治理与发版文档**：[CHANGELOG.md](CHANGELOG.md) · [CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md)

## 许可证

基于 [Apache License 2.0](LICENSE) 开源发布。
