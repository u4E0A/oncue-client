# OnCue 多平台消息推送与合规后台同步架构（`oncue-client`）

> 适用范围：`oncue-client` `0.1.0+1`（`io.github.u4e0a.oncue`）及后续 `oncue-core` 远程推送扩展。  
> 合规后台同步原则：**不使用 1 像素页面、无声音频、互拉唤醒等违规保活手段**，严格遵守 Android Google Play / 厂商规范与 Apple App Store 审核准则。

---

## 1. 客户端三层触达与同步架构

### 第一层：前台实时事件流 + 生命周期 / 断网重连补拉

- **单一长连接**：`OnCueSseClient`（[lib/core/network/sse_client.dart](../lib/core/network/sse_client.dart)）订阅 `GET /api/v1/me/events`，携带 `Authorization: Bearer`、`Last-Event-ID` 与 `?after_event_id=`，处理 15 秒 `: ping` 心跳与指数退避重连（`800ms -> 12s`）。
- **增量游标持久化**：每个服务器的 `lastEventId` 独立存储在 `InstanceRegistryStore` 中，切回前台或恢复网络后从断点续接；退出登录或移除服务器时立即清理。
- **生命周期与网络恢复补偿**：`RealtimeCoordinator`（[lib/core/realtime/realtime_coordinator.dart](../lib/core/realtime/realtime_coordinator.dart)）监听 `AppLifecycleState.resumed` 与 `Connectivity.onConnectivityChanged`：
  1. 调用 `sseClient.reconnectNow()` 按最新 `Last-Event-ID` 立即重连；
  2. 执行 `performUnreadCatchup()` 拉取 `GET /api/v1/me/notifications?unread_only=true`，按 `instanceId` 去重后推送错过的系统通知；
  3. 若存在待支付订单，立即刷新订单状态（`GET /api/v1/billing/orders/{order_id}`）。
- **实时支付与通知联动**：收到 `billing.updated` 时刷新 `capabilities`、`/auth/me` 及账单摘要并弹出通知；收到 `notification.created` / `notification.dispatched` 时在 5 分钟新鲜窗口内去重弹通知，点击直达 `/tasks/:id`、`/inbox`、`/facts`、`/billing` 或 `/notifications`。

### 第二层：全平台离线准点日程提醒（零服务端依赖）

- 基于 `flutter_local_notifications` + `timezone`，按 `mySchedule` 与用户偏好 `due_soon_minutes` 为未来 `EXACT` 未完成任务计算本地定时提醒（`LocalReminderService`，[lib/core/notifications/local_reminder_service.dart](../lib/core/notifications/local_reminder_service.dart)）。
- **Android 精确闹钟降级**：调度前检测 `canScheduleExactNotifications()`，已授权使用 `exactAllowWhileIdle`，未授权自动降级为 `inexactAllowWhileIdle`，并在设置页提供快捷授权入口。
- **已完成 / 已取消立即撤销**：
  - 本地或 SSE 收到 `task.completed` / `task.cancelled` 时，立即调用 `cancelForTask(taskId)` 撤销已调度通知；
  - 退出登录或 401 会话失效时调用 `cancelAll()` 清空所有待触发提醒。

### 第三层：分平台合规后台同步策略

| 平台 | 实现方案 | 合规与权限要点 |
| ---- | -------- | -------------- |
| **Desktop (Windows / macOS)** | `DesktopTrayService`（系统托盘、关闭窗口最小化至托盘、托盘未读数菜单）与可选开机自启 | 最小化到托盘后维持轻量 SSE 长连接并发送系统原生通知 |
| **Android** | **1. 可选前台同步服务**（`OnCueSyncForegroundService`，`FOREGROUND_SERVICE_DATA_SYNC`，展示常驻通知“正在同步日程提醒”）；<br>**2. WorkManager 周期性未读补拉**（`OnCueCatchupWorker`，每 15 分钟在联网状态下启动短生命周期 Headless FlutterEngine 执行 `onCueBackgroundCatchupMain`）；<br>**3. 系统授权引导**（电池优化、自启动管理、通知设置） | 透明展示前台通知；Bearer Token 仅保存在 `FlutterSecureStorage`（Android Keystore），后台 Isolate 直接读取 Keystore，不向 `SharedPreferences` 明文落盘 |
| **iOS** | **遵守 Apple 后台策略**：不在后台维持 SSE 长连接，使用本地定时通知与 `BGAppRefreshTask`（`io.github.u4e0a.oncue.refresh`）定期唤醒执行未读补拉 | 后续如需低延迟离线推送，可按第 3 节服务端契约接入 APNs |

---

## 2. Deep Link 与商店合规开关

- **Deep Link Schema**：Android `AndroidManifest.xml`、iOS `Info.plist` 与 macOS `Info.plist` 均注册 `oncue://`（`oncue://billing/result?order_id=<id>&result=success|cancel`、`oncue://tasks/<id>`、`oncue://inbox`、`oncue://facts`、`oncue://notifications`）。
- **网关回调兼容策略**：向 `POST /api/v1/billing/checkout` 下单时使用服务端默认 `https://` 回调页以兼容支付网关对 `http(s)://` 的校验要求，并配合 Deep Link 监听、返回前台查单、3 秒轮询与 SSE `billing.updated` 完成即时同步。
- **编译期商店合规开关**：
  `ENABLE_IN_APP_EXTERNAL_CHECKOUT`（见 [lib/core/config/app_build_flags.dart](../lib/core/config/app_build_flags.dart)）：
  - Android / Windows / macOS 默认 `true`：完整展示周期切换、币种选择与支付结账入口；
  - iOS 构建默认 `false`（App Store 合规模式）：仅展示当前套餐与配额用量，隐藏站外购买引导；企业/内测版本可通过 `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true` 开启。

---

## 3. 预留：`PushTransport` 抽象与未来 `oncue-core` 远程推送契约

客户端已通过 [lib/core/push/push_transport.dart](../lib/core/push/push_transport.dart) 定义 `PushTransport` 接口，默认使用 `LocalOnlyPushTransport`（零 Mock）。后续在生产发行环境持有 APNs `.p8` / FCM Service Account / UnifiedPush 凭证后，按如下契约对接：

1. **服务端能力声明（`GET /api/v1/capabilities`）**：
   ```json
   {
     "features": {
       "push_devices": true
     }
   }
   ```
   客户端仅在 `capabilities.features['push_devices'] == true` 时上报设备令牌。

2. **设备注册与注销接口**：
   - `POST /api/v1/me/push-devices`（需 `Authorization: Bearer <session_token>`）：
     ```json
     {
       "device_id": "uuid-per-install",
       "platform": "ios | android",
       "provider": "apns | fcm | unified_push",
       "push_token": "<vendor-device-token>",
       "app_version": "0.1.0+1",
       "locale": "zh-CN"
     }
     ```
     响应 `200 OK`：`{ "device_id": "...", "registered_at": "ISO-8601" }`。
   - `DELETE /api/v1/me/push-devices/{device_id}`（退出登录、切换服务器或令牌失效时调用）。

3. **领域事件分发插件（`oncue.hooks.domain`）**：
   - 外部推送扩展订阅 `notification.created`、`notification.dispatched` 与 `billing.updated`；
   - 按 `target_user_ids` 查询注册设备并推送 APNs / FCM 消息（携带 `data.action_type`、`data.action_target_id`、`data.notif_id`）；
   - 遇到 `Unregistered` / `BadDeviceToken` 时自动清理失效设备，保持 `oncue-core` 零第三方推送 SDK 依赖。
