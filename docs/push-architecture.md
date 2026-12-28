# OnCue 多平台消息推送与合规后台同步架构（`oncue-client`）

> 适用范围：`oncue-client` `0.4.2+15`（`io.github.u4e0a.oncue`）及后续 `oncue-core` 远程推送扩展。  
> 合规后台同步原则：**不使用 1 像素页面、无声音频、互拉唤醒等违规保活手段**，严格遵守 Android Google Play / 厂商规范与 Apple App Store 审核准则。

---

## 1. 客户端三层触达与同步架构

### 第一层：前台实时事件流 + 生命周期 / 断网重连补拉

- **单一长连接**：`OnCueSseClient`（[lib/core/network/sse_client.dart](../lib/core/network/sse_client.dart)）订阅 `GET /api/v1/me/events`，携带 `Authorization: Bearer`、`Accept-Language`、`Last-Event-ID` 与 `?after_event_id=`，处理 15 秒 `: ping` 心跳与指数退避重连（`800ms -> 12s`）；遇到 `401` 清理会话与当前实例的 Drift 离线缓存并停止重连，遇到 `429` 按 `Retry-After`（`1–60s`）退避并展示 `rateLimited` 状态。
- **完整帧游标持久化**：每个服务器的 `lastEventId` 独立存储在 `InstanceRegistryStore` 中，仅在成功解码完整事件帧后推进，避免半包丢事件；退出登录或移除服务器时立即清理。
- **生命周期与网络恢复补偿**：`RealtimeCoordinator`（[lib/app/realtime_coordinator.dart](../lib/app/realtime_coordinator.dart)）监听 `AppLifecycleState.resumed`、`Connectivity.onConnectivityChanged` 及 SSE `reconnected` 事件：
  1. 调用 `sseClient.reconnectNow()` 按最新 `Last-Event-ID` 立即重连并刷新工作区列表与成员；
  2. 执行 `performUnreadCatchup()` 拉取 `GET /api/v1/me/notifications?unread_only=true`，按 `instanceId` 去重后推送错过的系统通知；
  3. 若存在待支付订单，立即刷新订单状态（`GET /api/v1/billing/orders/{order_id}`）。
- **实时事件与前台免打扰**：
  - 处理 `instance.settings_updated`、`scope.updated`、`member.added`、`member.shadow_promoted`、`scope.member_removed`、`invite.created`、`invite.updated`、`organization.updated`、`organization.member_removed`、`bot.grant_updated`、`run.interrupted`、`run.completed`、`run.cancelled`、`run.failed`、`stream.resync_required`、`billing.updated`、`notification.created` 与 `notification.dispatched`，并通过 `orgSyncTickProvider` / `scopeInvitesSyncTickProvider` 与 `developerTokensProvider` / `scopeBotGrantsProvider` 刷新组织、邀请与 Bot 授权视图。
  - 默认启用前台抑制（`suppressForegroundNotificationsProvider = true`）：主窗口处于前台可见状态时，实时 SSE 与前台未读补拉（`catchUpUnread()`）统一抑制系统弹窗并原子记录已处理去重键（不影响通知中心列表刷新），切到后台、最小化至托盘或由独立后台引擎执行补拉时正常弹窗；点击通知直达 `/tasks/:id`、`/inbox`、`/facts`、`/billing` 或 `/notifications`。

### 第二层：全平台离线准点日程提醒（零服务端依赖）

- 基于 `flutter_local_notifications` + `timezone`，按 `mySchedule` 与用户偏好 `due_soon_minutes`、`quiet_start_min`/`quiet_end_min`、作息档位及账号配置的 **IANA `timezone`**（而非设备本地时区，兼容夏令时与跨日静默）为未来 `EXACT` 且处于 `READY` / `PENDING_CONFIRM` 状态的任务计算本地定时提醒（排除 `WAITING`、`CONFLICT`、`DONE`、`CANCELLED_NOTICE`、`FLEXIBLE` 与 `TBD`，`LocalReminderService`，[lib/core/notifications/local_reminder_service.dart](../lib/core/notifications/local_reminder_service.dart)）。
- **窗口去重与改期/偏好重算**：按 `(taskId, dueAt, fireAt, isImmediate)` 持久化调度记录，区分已触发提醒与尚未触发的预约提醒；进入临期窗口后刷新日程不会反复安排 `now + 5s` 提醒，任务改期或修改免打扰、作息、时区等偏好后会重新调度（顺延至截止时间及之后的提醒自动取消）。
- **Android 精确闹钟降级**：调度前检测 `canScheduleExactNotifications()`，已授权使用 `exactAllowWhileIdle`，未授权自动降级为 `inexactAllowWhileIdle`，并在设置页提供快捷授权入口与 **发送测试通知** 按钮（`sendTestNotification()`）。
- **统一去重 ID、跨引擎并发保护、失败重试与彻底清理**：
  - 实时 SSE（`notification.dispatched` / `notification.created`）与未读补拉（`GET /api/v1/me/notifications?unread_only=true`）共享 `notif_id`（`unot_*`）、`pending_notif_id`（`ntf_*`）、`broadcast_id`（`bcast_*`）去重键集合，并对 `DUE_SOON` 提醒统一叠加 `due_soon:<task_id>:<due_at_utc_sec>` 语义键与本地定时提醒表（`local_due_reminders`）协同去重：本地提醒已到点触发后不再重复弹出服务端 `DUE_SOON` 系统弹窗（仍刷新通知中心列表），服务端 `DUE_SOON` 先送达时取消同截止时间的待触发本地闹钟，发送失败时保留本地闹钟并释放租约供重试，改期至新截止时间后自动生成新键重新提醒；
  - 通过独立 SQLite WAL 状态库（`oncue_notification_sync.sqlite`，`NotificationSyncStore`，`BEGIN IMMEDIATE` 事务 + 租约表）跨前台 UI 引擎与 Android WorkManager / iOS `BGAppRefreshTask` 后台引擎共享 `session_epoch`、活跃实例 ID、认证阻塞表（`blocked_instances`）、在途通知发送租约（`inflight_notifications`）、本地定时提醒记录（`local_due_reminders`）与已处理记录（`seen_notifications`），避免双引擎并发重复弹窗、别名漏去重或 `SharedPreferences` 缓存覆盖丢失；
  - 后台引擎在共享 SQLite 无法打开时安全中止（fail closed），不回退到进程内内存存储，也不提前删除旧版 `SharedPreferences` 已读键，待共享存储恢复后自动迁移并重试；启动时执行 `reconcileActiveInstance()` 对齐 SQLite 与 `SharedPreferences` 活跃实例并递增 `session_epoch`，避免异常中断后合法通知长期被拒；
  - 系统通知仅在发送成功（或主动前台抑制 / 首次静默建基线）且会话代际仍有效后持久化已处理 ID，插件发送失败时释放租约允许后续重试；
  - 本地或 SSE 收到 `task.completed` / `task.cancelled` 时立即调用 `cancelForTask(taskId)` 撤销待触发提醒；
  - 退出登录或 401 会话失效开始时（甚至在服务端注销请求完成与本地 Token 删除之前）立即递增 `session_epoch`、将当前实例写入 `blocked_instances` 并调用 `cancelAll()`，阻止旧请求与新发起的后台补拉发送通知，重新登录或会话校验通过后解除阻塞；切换活跃实例或移除当前活跃实例时递增 `session_epoch` 并清空待触发提醒，而删除非当前活跃实例仅清理该实例自身状态，不影响当前实例的会话与在途通知持久化。

### 第三层：分平台合规后台同步策略

| 平台 | 实现方案 | 合规与权限要点 |
| ---- | -------- | -------------- |
| **Desktop (Windows / macOS)** | `DesktopTrayService`（系统托盘快捷菜单、关闭窗口最小化至托盘、托盘 tooltip 同步状态与随语言更新 `updateLocale`、macOS 菜单栏未读角标、`tray_icon.png`）与 `--minimized` 静默开机自启 | Windows 便携版自动隐藏自启项且不写注册表；macOS 非商店社区版通过 `LaunchAgents` 自启 |
| **Android** | **1. 可选前台同步服务**（`OnCueSyncForegroundService`，`FOREGROUND_SERVICE_DATA_SYNC`，默认文案「正在实时同步日程提醒」/ `Syncing schedule reminders`，运行时随界面语言切换）；<br>**2. WorkManager 周期性未读补拉**（`OnCueCatchupWorker`，每 15 分钟在联网状态下启动短生命周期 Headless FlutterEngine 执行 `onCueBackgroundCatchupMain`）；<br>**3. 系统授权引导**（电池优化、自启动管理、通知设置） | `proguard-rules.pro` 保护 Release R8 混淆下的 WorkManager / Room 构造器；`android:allowBackup="false"` 防止自动备份破坏 Keystore；Bearer Token 仅保存在 `FlutterSecureStorage` |
| **iOS** | **遵守 Apple 后台策略**：不在后台维持 SSE 长连接，使用本地定时通知与 `BGAppRefreshTask`（`io.github.u4e0a.oncue.refresh`）定期唤醒执行未读补拉 | 后台引擎在主线程注册插件（`GeneratedPluginRegistrant`）；Keychain 使用 `first_unlock_this_device` 以支持锁屏后台补拉 |

---

## 2. Deep Link 与商店合规开关

- **Deep Link Schema**：注册 `oncue://` 协议，桌面 Windows 由 Inno Setup 写入用户注册表，macOS / iOS 在 `Info.plist` 注册，Android 在 `AndroidManifest.xml` 注册（支持 `oncue://billing/result?order_id=<id>&result=success|cancel`、`oncue://tasks/<id>`、`oncue://inbox`、`oncue://facts`、`oncue://notifications`、`oncue://reset-password?token=<token>`、`oncue://schedule`、`oncue://settings`）。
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
       "app_version": "0.4.2+15",
       "locale": "en"
     }
     ```
     响应 `200 OK`：`{ "device_id": "...", "registered_at": "ISO-8601" }`。
   - `DELETE /api/v1/me/push-devices/{device_id}`（退出登录、切换服务器或令牌失效时调用）。

3. **领域事件分发插件（`oncue.hooks.domain`）**：
   - 外部推送扩展订阅 `notification.created`、`notification.dispatched` 与 `billing.updated`；
   - 按 `target_user_ids` 查询注册设备并推送 APNs / FCM 消息（携带 `data.action_type`、`data.action_target_id`、`data.notif_id`）；
   - 遇到 `Unregistered` / `BadDeviceToken` 时自动清理失效设备，保持 `oncue-core` 零第三方推送 SDK 依赖。
