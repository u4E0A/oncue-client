# OnCue 多平台消息推送与合法保活架构设计 (`oncue-client`)

> 适用范围：`oncue-client` Phase 2 及后续 `oncue-core` 远程推送扩展。  
> 核心原则：**零黑科技保活（不使用 1 像素保活页面、无声音频、互拉唤醒等违规手段）**，严格遵守 Android Google Play / 厂商规范与 Apple App Store 审核准则。

---

## 1. 客户端三层触达与同步架构

### 第一层：前台实时事件流 + 生命周期/断网重连补拉
- **唯一长连接**：`OnCueSseClient`（[lib/core/network/sse_client.dart](../lib/core/network/sse_client.dart)）订阅 `GET /api/v1/me/events`，携带 `Authorization: Bearer`、`Last-Event-ID` 与 `?after_event_id=`，处理 15s `: ping` 心跳与指数退避（`800ms -> 12s`）。
- **增量游标持久化**：每个服务实例的 `lastEventId` 独立持久化在 `InstanceRegistryStore` 中，切后台重开或切换网络后从断点重放事件，退出登录或注销实例时立即清空。
- **生命周期与网络恢复补偿**：`RealtimeCoordinator`（[lib/core/realtime/realtime_coordinator.dart](../lib/core/realtime/realtime_coordinator.dart)）监听 `AppLifecycleState.resumed` 与 `Connectivity.onConnectivityChanged`：
  1. 立即调用 `sseClient.reconnectNow()` 取消退避等待并按最新 `Last-Event-ID` 续接；
  2. 执行 `performUnreadCatchup()` 拉取 `GET /api/v1/me/notifications?unread_only=true`，按 `instanceId` 维度的去重表过滤后弹出缺失的系统即时通知；
  3. 若存在待支付账单订单，立即触发一次订单查询（`GET /api/v1/billing/orders/{order_id}`）。
- **实时支付与配额事件联动**：收到 `billing.updated` 事件立即刷新 `capabilities`、`/auth/me`、`billing/me`、`billing/plans`、`billing/orders` 并给出到账提醒；收到 `notification.created` / `notification.dispatched` 时在 5 分钟新鲜窗口内去重弹通知，点击可直达 `/tasks/:id`、`/inbox`、`/facts`、`/billing` 或 `/notifications`。

### 第二层：全平台离线准点日程提醒（零服务端依赖）
- 基于 `flutter_local_notifications` + `timezone`，根据 `mySchedule` 与用户偏好 `due_soon_minutes` 为未来 `EXACT` 非已完成/非已取消任务计算本地定时提醒（`LocalReminderService`，[lib/core/notifications/local_reminder_service.dart](../lib/core/notifications/local_reminder_service.dart)）。
- **Android 精确闹钟权限降级**：调度前检测 `canScheduleExactNotifications()`，已授权时使用 `exactAllowWhileIdle`，未授权时优雅降级为 `inexactAllowWhileIdle`，不在系统页卡阻主流程，并在设置页提供精确闹钟授权入口。
- **零幽灵提醒保障**：
  - 任务被执行 `complete`、`cancel`，或通过 SSE 收到 `task.completed` / `task.cancelled` 时，立即调用 `cancelForTask(taskId)` 撤销系统已调度通知；
  - 退出登录或 401 会话失效时调用 `cancelAll()` 清空所有待触发提醒。

### 第三层：分平台合法后台保活策略

| 平台 | 实现方案 | 合规与功耗要点 |
| ---- | -------- | -------------- |
| **Desktop (Windows / macOS)** | `DesktopTrayService`（系统托盘 + `WindowCloseRequestedEvent` 隐藏主窗口至托盘 + 右键未读数菜单）与可选开机自启动 | 最小化到托盘后维持轻量 SSE 长连接并发送桌面原生通知 |
| **Android** | **1. 用户可自主开关的 Foreground Service**（`OnCueSyncForegroundService`，`FOREGROUND_SERVICE_DATA_SYNC`，展示透明常驻状态通知“OnCue 正在实时同步日程提醒”）；<br>**2. WorkManager 周期性未读补拉**（`OnCueCatchupWorker`，每 15 分钟在联网约束下启动短生命周期 Headless FlutterEngine 调用 `onCueBackgroundCatchupMain`）；<br>**3. 系统授权快捷引导**（忽略电池优化 / 厂商自启动管理 / 通知设置） | 绝不隐藏前台服务通知；Bearer Token 仅保存在 `FlutterSecureStorage`（Android Keystore），后台 Isolate 直接读取 Keystore，绝不明文落盘到 `SharedPreferences` |
| **iOS** | **遵守 Apple 后台策略**：不强行保活 SSE，改用本地定时通知 + `BGAppRefreshTask`（`dev.oncue.client.refresh`）定期唤醒执行 `onCueBackgroundCatchupMain` | 若后续需极低延迟离线推送，可接入 APNs（见下节服务端契约） |

---

## 2. 结账 Deep Link 与商店合规开关

- **Deep Link Scheme**：已在 Android `AndroidManifest.xml`、iOS `Info.plist`、macOS `Info.plist` 注册 `oncue://`（核心支付回跳：`oncue://billing/result?order_id=<id>&result=success|cancel`，同时支持 `oncue://tasks/<id>`、`oncue://inbox`、`oncue://facts`、`oncue://notifications`）。
- **兼容网关校验的回调策略**：向 `POST /api/v1/billing/checkout` 下单时不直接写入 `oncue://` 作为 `success_url`（避免 Stripe / 支付宝校验拒绝非 `http(s)://` 地址），而是使用服务端默认 `https://` 落地地址，并结合「Deep Link 监听 + App 切回前台自动查单 + 3 秒二维码短轮询 + SSE `billing.updated`」确保支付完成即时同步。
- **编译期商店合规开关**：
  `ENABLE_IN_APP_EXTERNAL_CHECKOUT`（见 [lib/core/config/app_build_flags.dart](../lib/core/config/app_build_flags.dart)）：
  - Android / Windows / macOS 默认 `true`：开放周期切换、多币种、Stripe 外部收银台跳转及微信/支付宝 SVG 二维码原生渲染；
  - iOS 构建默认 `false`（App Store 审核合规模式）：`BillingScreen` 与配额上限弹窗仅展示当前订阅档位、实时用量及网页端管理说明，不展示站外购买引导按钮；测试/企业签名版本可通过 `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true` 显式开启。

---

## 3. 预留：`PushTransport` 抽象与未来 `oncue-core` 服务端推送接入契约

当前客户端已通过 [lib/core/push/push_transport.dart](../lib/core/push/push_transport.dart) 定义 `PushTransport` 接口，默认使用 `LocalOnlyPushTransport`（零 Mock）。后续在生产发行环境持有 APNs `.p8` / FCM Service Account / UnifiedPush 凭证后，按如下最小侵入契约对接：

1. **服务端能力声明（`GET /api/v1/capabilities`）**：
   ```json
   {
     "features": {
       "push_devices": true
     }
   }
   ```
   客户端仅在 `capabilities.features['push_devices'] == true` 时启用设备令牌上报。

2. **客户端设备注册 / 注销接口（`oncue-core` 薄表 + SPI）**：
   - `POST /api/v1/me/push-devices`（需 `Authorization: Bearer <session_token>`）
     ```json
     {
       "device_id": "uuid-per-install",
       "platform": "ios | android",
       "provider": "apns | fcm | unified_push",
       "push_token": "<vendor-device-token>",
       "app_version": "1.0.0+1",
       "locale": "zh-CN"
     }
     ```
     响应 `200 OK`：`{ "device_id": "...", "registered_at": "ISO-8601" }`。
   - `DELETE /api/v1/me/push-devices/{device_id}`（登出 / 切换实例 / Token 撤销时调用）

3. **领域事件分发插件（挂载于 `oncue.hooks.domain`）**：
   - 外部推送插件包订阅 `notification.created`、`notification.dispatched` 与 `billing.updated`；
   - 按 `target_user_ids` 查询注册设备表并推送 APNs/FCM 消息（携带 `data.action_type`、`data.action_target_id`、`data.notif_id`）；
   - 当网关返回 `Unregistered` / `BadDeviceToken` 时自动清理失效设备记录，核心 `oncue-core` 本身保持零第三方推送 SDK 依赖。
