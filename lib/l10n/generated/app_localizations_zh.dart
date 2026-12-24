// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'OnCue';

  @override
  String get languageLabel => '界面语言';

  @override
  String get languageFollowSystem => '跟随系统';

  @override
  String get languageSystemShort => '系统';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChineseSimplified => '简体中文';

  @override
  String get commonOk => '确定';

  @override
  String get commonGotIt => '知道了';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonSave => '保存';

  @override
  String get commonSaving => '保存中…';

  @override
  String get commonSubmitting => '提交中…';

  @override
  String get commonLoading => '加载中…';

  @override
  String get commonRetry => '重试';

  @override
  String get commonReload => '重新加载';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonSearching => '搜索中…';

  @override
  String get commonCreate => '创建';

  @override
  String get commonCreating => '创建中…';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonDelete => '删除';

  @override
  String get commonRemove => '移除';

  @override
  String get commonDownload => '下载';

  @override
  String get commonCopy => '复制';

  @override
  String get commonBack => '返回';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonAdd => '添加';

  @override
  String get commonNone => '无';

  @override
  String get commonEmpty => '空';

  @override
  String get commonMe => '我';

  @override
  String get commonMeSuffix => '（我）';

  @override
  String get commonCollaborator => '协作者';

  @override
  String get commonAdminBadge => '管理员';

  @override
  String get commonUnassigned => '待指派';

  @override
  String get commonPersonalSpace => '个人空间';

  @override
  String get commonPersonalSpaceSelf => '个人空间（仅自己）';

  @override
  String get commonAllWorkspaces => '全部工作区';

  @override
  String get commonWorkspace => '工作区';

  @override
  String commonMinutesShort(int count) {
    return '$count 分钟';
  }

  @override
  String commonDurationMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String commonCountItems(int count) {
    return '$count 项';
  }

  @override
  String commonVersionTag(int version) {
    return 'v$version';
  }

  @override
  String get commonLocalSnapshot => '本地快照';

  @override
  String commonOfflineCacheBanner(String stamp) {
    return '离线只读缓存（快照：$stamp）· 写操作暂不可用';
  }

  @override
  String get commonOfflineReadOnlyBadge => '离线模式只读';

  @override
  String get commonOperationFailed => '操作失败，请稍后重试';

  @override
  String get commonUnlimited => '不限';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonListSeparator => '、';

  @override
  String get authDefaultSubtitle => '团队协作与日程协调系统';

  @override
  String get authCheckingSession => '正在检查登录状态…';

  @override
  String get authSessionExpired => '登录会话已失效，请重新登录';

  @override
  String get authNoServer => '请先选择或连接 OnCue 服务器';

  @override
  String get authSwitchServer => '切换服务器';

  @override
  String get authFirstRunBanner => '首次使用：请注册首个系统管理员账号';

  @override
  String get authTabSignIn => '登录';

  @override
  String get authTabRegister => '注册';

  @override
  String get authSignInBtn => '立即登录';

  @override
  String get authCreateAccountBtn => '创建账号';

  @override
  String get authUsernameOrEmailLabel => '账号 ID 或绑定邮箱';

  @override
  String get authUsernameHandleLabel => '账号 ID（@handle，选填）';

  @override
  String get authDisplayNameLabel => '显示昵称';

  @override
  String get authEmailLabel => '绑定邮箱';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authConfirmPasswordLabel => '确认密码';

  @override
  String get authForgotPassword => '忘记密码？';

  @override
  String get authInviteOptional => '团队邀请码（选填）';

  @override
  String get authInviteRequired => '团队邀请码（必填）';

  @override
  String authInvitePreview(String scopeName, String inviter) {
    return '将加入团队「$scopeName」（由 $inviter 邀请）';
  }

  @override
  String authInvitePreviewWithTasks(
    String scopeName,
    String inviter,
    int count,
  ) {
    return '将加入团队「$scopeName」（由 $inviter 邀请，可认领 $count 条任务）';
  }

  @override
  String authPasswordStrength(String level) {
    return '密码强度：$level';
  }

  @override
  String get authStrengthWeak => '弱';

  @override
  String get authStrengthMedium => '中';

  @override
  String get authStrengthStrong => '强';

  @override
  String get authErrCredentialsRequired => '请输入账号/邮箱与密码';

  @override
  String get authErrInvalidEmail => '请输入有效的绑定邮箱地址';

  @override
  String get authErrPasswordMin => '密码至少需要 6 位';

  @override
  String get authErrPasswordMismatch => '两次输入的密码不一致';

  @override
  String get authErrForgotIdentRequired => '请输入账号 ID 或绑定邮箱';

  @override
  String get authErrForgotFailed => '发送重置邮件失败';

  @override
  String get authErrResetTokenRequired => '请输入密码重置令牌';

  @override
  String get authErrResetFailed => '重设密码失败，请检查令牌是否有效';

  @override
  String get authErrRegClosed => '当前服务器已关闭注册，请联系管理员';

  @override
  String get authErrRegInviteOnly => '当前服务器仅支持凭邀请码注册';

  @override
  String get authAccountCreatedVerify => '账号已创建，请先完成邮箱验证后再登录。';

  @override
  String get authPendingVerifyTitle => '等待邮箱验证';

  @override
  String get authResendVerifyBtn => '重发验证邮件';

  @override
  String get authResendingVerify => '重发中…';

  @override
  String get authEnterVerifyTokenBtn => '输入验证令牌';

  @override
  String get authVerifyDialogTitle => '输入邮箱验证令牌';

  @override
  String get authVerifyDialogHint => '粘贴邮件中的验证码';

  @override
  String get authVerifyDialogEmpty => '请输入邮箱中的验证令牌';

  @override
  String get authVerifyDialogConfirm => '确认验证';

  @override
  String get authVerifyDialogSubmitting => '验证中…';

  @override
  String authEmailVerifiedBanner(String username) {
    return '账号 @$username 的邮箱已完成验证，请输入密码登录。';
  }

  @override
  String get authForgotTitle => '找回密码';

  @override
  String get authForgotDescNoSmtp => '若站点尚未配置邮件服务，请联系管理员协助重置密码。';

  @override
  String get authForgotDescSmtp => '输入你的账号 ID 或绑定邮箱，系统将发送一次性的重置令牌邮件（1 小时内有效）。';

  @override
  String get authSendResetBtn => '发送重置邮件';

  @override
  String get authSendingReset => '发送中…';

  @override
  String get authEnterResetToken => '输入重置令牌';

  @override
  String get authBackToSignIn => '返回登录';

  @override
  String get authResetTitle => '重设密码';

  @override
  String get authResetDesc => '粘贴邮件中的重置令牌并设置新密码，重设后其他设备会话会自动失效。';

  @override
  String get authResetTokenLabel => '重置令牌';

  @override
  String get authNewPasswordMinLabel => '新密码（至少 6 位）';

  @override
  String get authConfirmResetBtn => '确认重置密码';

  @override
  String authPasswordResetDone(String username) {
    return '账号 @$username 密码已重置，请使用新密码登录。';
  }

  @override
  String get welcomeSubtitle => '个人与团队日程协调工作台';

  @override
  String get welcomeFeatViewsTitle => '时间轴、周视图与看板';

  @override
  String get welcomeFeatViewsDesc => '一处掌握每日排期与本周弹性任务，断网也能查阅近期日程';

  @override
  String get welcomeFeatNegTitle => '待处理协商与排期影响预览';

  @override
  String get welcomeFeatNegDesc => '确认、改期或转派一目了然，修改时间前先看关联冲突';

  @override
  String get welcomeFeatSyncTitle => '多端实时同步与到点提醒';

  @override
  String get welcomeFeatSyncDesc => '桌面托盘常驻、移动端合规定时提醒，重要变更及时送达';

  @override
  String get welcomeActionTitleDefault => '开始使用';

  @override
  String get welcomeActionTitleSelfHost => '连接你的 OnCue 服务';

  @override
  String get welcomeActionDescDefault => '使用官方云服务直接登录注册，或接入团队自部署实例。';

  @override
  String get welcomeActionDescSelfHost => '连接到自部署或团队托管的 OnCue 服务端后即可同步日程与协作。';

  @override
  String welcomeConnectErrorTitle(String name) {
    return '暂时无法连接到默认服务（$name）';
  }

  @override
  String get welcomeFallbackSelfHosted => '改用自部署服务器';

  @override
  String get welcomeSignInDefault => '登录 / 注册 OnCue';

  @override
  String get welcomeConnecting => '正在连接…';

  @override
  String get welcomeConnectSelfHosted => '连接自部署 / 团队服务器';

  @override
  String welcomeDefaultNote(String name) {
    return '默认连接 $name · 随时可切换至自部署服务器';
  }

  @override
  String get welcomeConnectServerBtn => '连接 OnCue 服务器';

  @override
  String get welcomeSelfHostNote => '支持连接自部署或团队托管的 OnCue 服务端';

  @override
  String welcomeManageSaved(int count) {
    return '管理已保存的服务器 ($count)';
  }

  @override
  String get welcomeConnectFailed => '连接服务器失败，请检查网络或改用自部署服务器';

  @override
  String get defaultServerFallbackName => 'OnCue 官方服务';

  @override
  String get instTitle => '连接 OnCue 服务器';

  @override
  String get instSubtitle => '输入你的服务器地址以开始使用';

  @override
  String get instBackToWorkspace => '返回工作台';

  @override
  String get instUrlLabel => '服务器地址';

  @override
  String instUseDefaultBtn(String name) {
    return '使用默认服务 ($name)';
  }

  @override
  String get instUrlHint => 'https://oncue.example.com 或 http://127.0.0.1:8000';

  @override
  String get instUrlEmpty => '请输入服务器地址';

  @override
  String get instUrlInvalid => '服务器地址须以 http:// 或 https:// 开头并包含有效主机名';

  @override
  String get instNameLabel => '备注名称（选填）';

  @override
  String get instNameHint => '例如：团队工作区、个人服务器';

  @override
  String get instProbeBtn => '测试连接';

  @override
  String get instProbing => '检测中…';

  @override
  String get instSaveConnectBtn => '连接并继续';

  @override
  String get instProbeFailed => '连接服务器失败，请检查地址是否正确';

  @override
  String get instSaveFailed => '保存或连接服务器失败，请稍后重试';

  @override
  String instSavedHeading(int count) {
    return '已保存的服务器 ($count)';
  }

  @override
  String get instActiveBtn => '当前使用';

  @override
  String get instSwitchBtn => '切换';

  @override
  String get instRemoveTooltip => '移除服务器';

  @override
  String get instRemoveTitle => '确认移除服务器？';

  @override
  String instRemoveMessage(String name) {
    return '将移除「$name」并清除该服务器的本地登录凭据与离线缓存。';
  }

  @override
  String get instRemoveConfirm => '确认移除';

  @override
  String get instCapInitialized => '已初始化';

  @override
  String get instCapNeedsSetup => '待初始化管理员';

  @override
  String get instRegOpen => '开放注册';

  @override
  String get instRegInviteOnly => '仅邀请注册';

  @override
  String get instRegClosed => '已关闭注册';

  @override
  String instCapAttachmentLimit(String size) {
    return '附件上限 $size';
  }

  @override
  String get instCapStorageS3 => '对象存储';

  @override
  String get instCapStorageLocal => '本地存储';

  @override
  String get instCapLlmReady => 'AI 模型已配置';

  @override
  String get instCapLlmOff => '基础模式（未配置 AI）';

  @override
  String get navSchedule => '排期';

  @override
  String get navScheduleDesktop => '我的排期';

  @override
  String get navInbox => '待处理';

  @override
  String get navFacts => '资料';

  @override
  String get navFactsDesktop => '项目资料';

  @override
  String get navAlerts => '通知';

  @override
  String get navNotifications => '通知中心';

  @override
  String get navNotificationsDesktop => '通知中心';

  @override
  String get navSettings => '设置';

  @override
  String get navWorkspaces => '工作区';

  @override
  String get navNewWorkspaceTooltip => '新建工作区';

  @override
  String get navTierScoped => '仅忙闲';

  @override
  String get navTierFederated => '外部';

  @override
  String get navTierShared => '共享';

  @override
  String get navAccountMenuTooltip => '账号菜单';

  @override
  String get navAccountAndPrefs => '账号与偏好设置';

  @override
  String get navWorkspacesAndMembers => '工作区与成员';

  @override
  String get navPlansAndBilling => '套餐与账单';

  @override
  String get navPlansAndQuota => '套餐与配额';

  @override
  String get navThemeSystem => '外观：跟随系统';

  @override
  String get navThemeLight => '外观：浅色';

  @override
  String get navThemeDark => '外观：深色';

  @override
  String get navSignOut => '退出登录';

  @override
  String get navSignOutTitle => '确认退出登录？';

  @override
  String get navSignOutMessage => '退出后将清除本设备的登录凭据和本地缓存数据。';

  @override
  String navHeaderTodaySummary(int todayCount, int readyCount) {
    return '今日 $todayCount 项 · $readyCount 项可执行';
  }

  @override
  String navHeaderInboxSummary(int count) {
    return '$count 项待处理';
  }

  @override
  String navHeaderFactsSummary(int count) {
    return '$count 条资料';
  }

  @override
  String get navSearchPlaceholder => '搜索任务、资料或命令…';

  @override
  String get navDismissAnnouncement => '关闭公告';

  @override
  String get navShortcutsTooltip => '操作演示与快捷键 (?)';

  @override
  String get navShortcutsTitle => '操作演示与快捷键';

  @override
  String get navShortcutSearch => '命令与搜索';

  @override
  String get navShortcutNew => '快速新建任务';

  @override
  String get navShortcutRefresh => '刷新当前工作区';

  @override
  String get navShortcutViews => '时间轴 / 周视图 / 看板';

  @override
  String get navHelpTabDemos => '操作演示';

  @override
  String get navHelpTabKeys => '键盘快捷键';

  @override
  String get navShortcutGroupGlobal => '全局与导航';

  @override
  String get navShortcutGroupSchedule => '排期与操作';

  @override
  String get navShortcutHelp => '打开帮助';

  @override
  String get navShortcutClose => '关闭浮层';

  @override
  String get navShortcutShiftWeek => '切换上一周 / 下一周 / 本周';

  @override
  String get navShortcutReadyOnly => '仅看可执行';

  @override
  String get navShortcutSave => '保存任务详情更改';

  @override
  String get navDemoSlotCreateTitle => '点击周视图空白时段快速新建';

  @override
  String get navDemoSlotCreateBadge => '+ 快速新建';

  @override
  String get navDemoLockTitle => '锁定个人重要时段';

  @override
  String get navDemoLockTask => '医院复查';

  @override
  String get navDemoLockBadge => '已锁';

  @override
  String get navDemoNegotiateTitle => '协商改期 · 预览顺延影响';

  @override
  String get navDemoNegotiateTask => '联调接口';

  @override
  String get navDemoNegotiateFollowUp => '后续发布';

  @override
  String get navDemoNegotiateShift => '→ 顺延预览';

  @override
  String get navDemoSearchTitle => '全局搜索任务、资料与快捷命令';

  @override
  String get navDemoSearchResult => '直达任务、资料或工作区';

  @override
  String get navThemeLabel => '界面外观';

  @override
  String get settingsThemeDesc => '切换浅色、深色或跟随系统';

  @override
  String get sseLive => '实时同步';

  @override
  String get sseLiveTip => '实时同步连接正常';

  @override
  String get sseConnecting => '连接中';

  @override
  String get sseConnectingTip => '正在建立实时同步连接';

  @override
  String get sseReconnecting => '重连中';

  @override
  String get sseReconnectingTap => '重连中 · 重试';

  @override
  String get sseReconnectingTip => '正在重新连接实时同步，点击立即重连';

  @override
  String get sseRateLimited => '连接达上限';

  @override
  String get sseRateLimitedTip => '实时同步连接数已达上限，请关闭多余设备或页面后点击重连';

  @override
  String get sseOffline => '离线';

  @override
  String get sseOfflineTap => '离线 · 重连';

  @override
  String get sseOfflineTip => '当前处于离线状态，点击尝试重连';

  @override
  String get errVersionConflict => '数据已被他人更新，请刷新后重试';

  @override
  String get errHardLockConflict => '目标时段与已锁定日程冲突，请选择其他时间';

  @override
  String get errIdempotencyConflict => '防重复提交参数与此前不一致，请刷新后重试';

  @override
  String get errRateLimited => '请求过于频繁，请稍后再试';

  @override
  String errRateLimitedWait(String wait) {
    return '操作过于频繁，$wait';
  }

  @override
  String errRetryAfterSec(int count) {
    return '请约 $count 秒后再试';
  }

  @override
  String errRetryAfterMin(int count) {
    return '请约 $count 分钟后再试';
  }

  @override
  String errRetryAfterMinSec(int mins, int secs) {
    return '请约 $mins 分 $secs 秒后再试';
  }

  @override
  String errInputTooLargeChunks(int count) {
    return '输入文本分段数超出单次上限（最多 $count 段），请拆分后再试';
  }

  @override
  String errInputTooLargeChars(int count) {
    return '输入内容超出单次上限（最多 $count 字），请精简或拆分后再试';
  }

  @override
  String get errInputTooLarge => '输入内容超出单次上限，请精简或拆分后再试';

  @override
  String errRequestTooLargeBytes(String size) {
    return '提交内容超出单次请求大小上限（最大 $size），请精简后重试';
  }

  @override
  String get errRequestTooLarge => '提交内容超出单次请求大小上限，请精简后重试';

  @override
  String get errParserFileTooLarge => '上传解析的文件超出大小上限，请精简或拆分后再试';

  @override
  String errAttachmentTooLargeBytes(String size) {
    return '单个附件超出服务器上限（最大 $size），请压缩后重试';
  }

  @override
  String get errAttachmentTooLarge => '附件体积超出服务器允许上限';

  @override
  String get errLlmNotConfigured => '服务器尚未配置 AI 服务，请使用手动创建或联系管理员';

  @override
  String get errEmailNotVerified => '账号尚未完成邮箱验证，请查收验证邮件后再登录';

  @override
  String get errPlanLimitExceeded => '已达到当前套餐额度上限';

  @override
  String get errAiQuotaExceeded => '今日 AI 额度已用完，请明日再试或升级套餐';

  @override
  String get errBillingConfigError => '支付渠道或计费配置异常，请联系管理员';

  @override
  String get errPaymentChannelDisabled => '当前支付渠道暂未启用，请选择其他支付方式';

  @override
  String get errPaymentGatewayError => '支付服务请求失败，请稍后重试';

  @override
  String get errCurrencyMismatch => '当前套餐或支付渠道不支持所选结算币种';

  @override
  String get errBillingNotFound => '未找到对应的套餐或支付订单';

  @override
  String get errUnauthorized => '登录状态已失效，请重新登录';

  @override
  String get errForbidden => '无权执行此操作';

  @override
  String get errServiceUnavailable => '服务暂时不可用，请稍后重试';

  @override
  String get errNetworkTimeout => '连接服务器超时，请检查网络或服务器地址是否正确';

  @override
  String get errNetworkUnreachable => '无法连接到 OnCue 服务器，请确认服务是否启动以及地址可访问';

  @override
  String get errTlsCertificate => '服务器 HTTPS 证书校验失败';

  @override
  String get errRequestCancelled => '请求已取消';

  @override
  String get errNetworkError => '网络通信异常';

  @override
  String get errInvalidRedirectLocation => '附件下载地址重定向缺少 Location 头';

  @override
  String get errInvalidRedirectScheme => '附件下载地址重定向协议无效';

  @override
  String errHttpStatus(int status) {
    return '请求失败（$status）';
  }

  @override
  String get errDialogPendingOrdersTitle => '待支付订单已达上限';

  @override
  String get errDialogPendingOrdersNote => '请先完成历史订单中的待支付订单，或等待超时关闭后再发起新订单。';

  @override
  String get errDialogRateLimitedTitle => '操作过于频繁';

  @override
  String get errDialogAttachmentTitle => '附件超出大小上限';

  @override
  String get errDialogParserFileTitle => '文件超出解析上限';

  @override
  String get errDialogInputTitle => '输入内容超出上限';

  @override
  String get errDialogRequestTitle => '提交内容超出大小上限';

  @override
  String get errDialogAiQuotaTitle => '今日 AI 额度已用完';

  @override
  String get errDialogPlanAttachmentTitle => '附件超出当前套餐上限';

  @override
  String get errDialogServerAttachmentTitle => '附件超出服务器上限';

  @override
  String get errDialogPlanStorageTitle => '附件空间已达当前套餐上限';

  @override
  String get errDialogServerStorageTitle => '附件空间已达服务器上限';

  @override
  String get errDialogMembersTitle => '工作区成员数已达上限';

  @override
  String get errDialogPlanGenericTitle => '当前套餐额度已达上限';

  @override
  String get errDialogServerGenericTitle => '当前服务器额度已达上限';

  @override
  String get errDialogWebBillingNote => '你可以在已连接的 OnCue 网页端管理套餐或查看配额';

  @override
  String errUsageAi(int used, int limit) {
    return '今日已用 $used / $limit 次';
  }

  @override
  String errUsageAiWithReq(int used, int limit, int required) {
    return '今日已用 $used / $limit 次 · 本次预计消耗 $required 次';
  }

  @override
  String errUsageStorage(String used, String limit) {
    return '已用空间 $used / $limit';
  }

  @override
  String errUsageAttachment(String actual, String limit) {
    return '当前文件 $actual · 上限 $limit';
  }

  @override
  String errUsageMembers(int current, int limit) {
    return '当前成员 $current / $limit 人';
  }

  @override
  String errPayloadChunks(int actual, int max) {
    return '当前分段 $actual 段 · 上限 $max 段';
  }

  @override
  String errPayloadChars(int actual, int max) {
    return '当前内容 $actual 字 · 上限 $max 字';
  }

  @override
  String errPayloadBytes(String actual, String max) {
    return '当前大小 $actual · 上限 $max';
  }

  @override
  String get dateToday => '今天';

  @override
  String get dateTomorrow => '明天';

  @override
  String get dateTbd => '待定';

  @override
  String get dateTbdFull => '待定时间';

  @override
  String get dateFlexible => '本周弹性';

  @override
  String get dateThisWeek => '本周';

  @override
  String get datePrevWeek => '上一周';

  @override
  String get dateNextWeek => '下一周';

  @override
  String get dateTimeCol => '时间';

  @override
  String get dateSpan1Day => '1日';

  @override
  String get dateSpan3Day => '3日';

  @override
  String get dateSpan7Day => '7日';

  @override
  String dateNowStamp(String time) {
    return '此刻 $time';
  }

  @override
  String get dateTodayChip => '今天 18:00';

  @override
  String get dateTomorrowChip => '明天 10:00';

  @override
  String get statePending => '待确认';

  @override
  String get stateWaiting => '等待前置';

  @override
  String get stateReady => '可执行';

  @override
  String get stateConflict => '排期冲突';

  @override
  String get stateDone => '已完成';

  @override
  String get stateCancelled => '已取消';

  @override
  String get timingOverdue => '已逾期';

  @override
  String get timingInProgress => '进行中';

  @override
  String get timingDueSoon => '即将开始';

  @override
  String get rigidityLocked => '已锁定';

  @override
  String get rigidityNegotiable => '可协商';

  @override
  String get timeModeExact => '指定时间';

  @override
  String get timeModeFlexible => '本周弹性';

  @override
  String get timeModeTbd => '待定';

  @override
  String get fieldTitle => '任务名称';

  @override
  String get fieldDueAt => '交付时间';

  @override
  String get fieldDurationMinutes => '预计耗时';

  @override
  String get fieldDeliverable => '交付物';

  @override
  String get fieldChecklist => '执行步骤';

  @override
  String get fieldAssigneeId => '负责人';

  @override
  String get fieldTimeMode => '时间模式';

  @override
  String get fieldRigidity => '日程锁定';

  @override
  String get fieldDependsOn => '前置任务';

  @override
  String get fieldFactRefs => '关联项目资料';

  @override
  String get schedChooseStart => '选择开始时间';

  @override
  String get schedAllMembers => '全部负责人';

  @override
  String get schedTeam => '团队排期';

  @override
  String get schedMoreScopes => '更多工作区';

  @override
  String get schedDraftHint => '输入任务标题，回车设置排期';

  @override
  String get schedNextHour => '安排到下个整点';

  @override
  String get schedReschedule => '调整时间';

  @override
  String get schedMoveFlex => '转为弹性任务';

  @override
  String get schedMoved => '已更新排期';

  @override
  String get schedBack => '返回我的排期';

  @override
  String get schedQuickCreate => '快速创建';

  @override
  String get schedQuickCreateTitle => '快速创建日程';

  @override
  String get schedLoadFailed => '加载排期失败，请稍后重试';

  @override
  String get schedModeTimeline => '时间轴';

  @override
  String get schedModeWeek => '周视图';

  @override
  String get schedModeBoard => '看板';

  @override
  String get schedHideWaiting => '仅看可执行';

  @override
  String get schedShowCompleted => '显示已完成';

  @override
  String get schedFlexDockTitle => '本周弹性任务';

  @override
  String get schedEmptyTitle => '当前筛选条件下暂无排期';

  @override
  String get schedEmptySubtitle => '点击下方按钮即可快速创建日程';

  @override
  String get schedLockTooltip => '锁定时间';

  @override
  String get schedUnlockTooltip => '已锁定时间（点击解锁）';

  @override
  String schedDeliverablePrefix(String text) {
    return '交付：$text';
  }

  @override
  String get schedUpstreamCancelled => '前置已取消';

  @override
  String schedWaitingDepsNamed(String names, int done, int total) {
    return '等待 $names ($done/$total)';
  }

  @override
  String schedWaitingDepsCount(int done, int total) {
    return '等待前置 ($done/$total)';
  }

  @override
  String schedDepsBadge(int count) {
    return '前置 $count';
  }

  @override
  String schedFactSemanticChanged(String label) {
    return '$label · 说明已变更';
  }

  @override
  String schedFactUpdated(String label) {
    return '$label · 已更新';
  }

  @override
  String schedMissingSlotsBadge(String labels) {
    return '待补 $labels';
  }

  @override
  String get schedAccept => '接受';

  @override
  String get schedComplete => '完成';

  @override
  String get schedAckCancel => '知晓并移出';

  @override
  String get qcTargetWorkspace => '目标工作区';

  @override
  String get qcAssignee => '负责人';

  @override
  String get qcTitleLabel => '任务标题';

  @override
  String get qcTitleHint => '例如：测场地投影仪 / Check API logs';

  @override
  String get qcTitleEmpty => '请输入任务标题';

  @override
  String qcTitleTooLong(int max) {
    return '标题视觉长度不可超过 $max 单位（约 15 个汉字）';
  }

  @override
  String get qcStepsLabel => '执行步骤（最多 3 行，每行一项，选填）';

  @override
  String get qcStepsTooLong => '执行步骤最多 3 项，每项不超过 25 字';

  @override
  String get qcDeliverableLabel => '交付物（选填）';

  @override
  String get qcDeliverableTooLong => '交付物说明不可超过 500 字';

  @override
  String get qcLockTitle => '锁定时间';

  @override
  String get qcLockSubtitle => '锁定后不会因协作排期自动顺延';

  @override
  String get qcCreateBtn => '创建任务';

  @override
  String get inboxLoadFailed => '加载待处理列表失败，请稍后重试';

  @override
  String get inboxEmptyTitle => '暂无待处理事项';

  @override
  String get inboxEmptySubtitle => '所有待确认与协作请求均已处理';

  @override
  String inboxSectionNeg(int count) {
    return '协商与拒绝（$count）';
  }

  @override
  String inboxSectionCancelled(int count) {
    return '任务取消通知（$count）';
  }

  @override
  String inboxSectionConflicts(int count) {
    return '冲突与协调（$count）';
  }

  @override
  String inboxSectionConfirm(int count) {
    return '待确认事项（$count）';
  }

  @override
  String inboxSectionSlots(int count) {
    return '待补充信息（$count）';
  }

  @override
  String get inboxUpstreamCancelledHint => '前置任务已取消，请知晓后移出或查看详情';

  @override
  String get inboxTaskCancelledHint => '该任务已取消，请知晓后移出';

  @override
  String get inboxConflictReview => '查看并改期';

  @override
  String get inboxDecline => '拒绝';

  @override
  String get inboxDetails => '详情';

  @override
  String get inboxAcceptHandoff => '接受转派';

  @override
  String get inboxConfirmChanges => '确认变更';

  @override
  String inboxAssigneeLine(String scope, String name) {
    return '$scope · 负责人：$name';
  }

  @override
  String get inboxRebalanceFallbackTask => '关联任务';

  @override
  String get inboxRebalanceOriginalTask => '原任务';

  @override
  String get inboxRebalanceCrossTeamTitle => '跨组协作事项';

  @override
  String inboxRebalanceApprovalTitle(String task, String time) {
    return '$task → 申请改至 $time';
  }

  @override
  String get inboxRebalanceApprove => '同意新时间';

  @override
  String get inboxRebalanceReject => '拒绝顺延';

  @override
  String inboxRebalanceRequestDesc(String task, String time, String slack) {
    return '建议将「$task」顺延至 $time（$slack）';
  }

  @override
  String get inboxRebalanceWithdraw => '撤回顺延建议';

  @override
  String get inboxRebalanceDefer => '顺延原任务';

  @override
  String get inboxRebalanceHandoff => '转交同事';

  @override
  String get inboxRebalanceDecline => '无法调整';

  @override
  String get inboxSlotOpenDetail => '打开详情';

  @override
  String inboxSlotHint(String label) {
    return '请输入$label';
  }

  @override
  String get inboxDeclinePendingBadge => '直接拒绝 · 待改派';

  @override
  String get inboxProposalBadge => '协商提案';

  @override
  String inboxFromLine(String scope, String name) {
    return '$scope · 来自 $name';
  }

  @override
  String get inboxNegUpdated => '协商结果已处理';

  @override
  String negChipAssignee(String name) {
    return '建议转派：$name';
  }

  @override
  String negChipLeaderAssignee(String name) {
    return '建议负责人：$name';
  }

  @override
  String negChipTime(String time) {
    return '建议时间：$time';
  }

  @override
  String negChipDuration(int count) {
    return '预计时长：$count 分钟';
  }

  @override
  String negChipDeliverable(String text) {
    return '交付物：$text';
  }

  @override
  String negChipStep(int index, String text) {
    return '步骤 $index：$text';
  }

  @override
  String get negSetUnassigned => '转为待指派';

  @override
  String get negImpactHardConflict => '目标时段与已锁定日程冲突';

  @override
  String negImpactCascade(String titles) {
    return '将顺延后续任务（$titles）';
  }

  @override
  String get negImpactCascadeGeneric => '顺延排期';

  @override
  String get negReplyHint => '补充说明（选填）';

  @override
  String get negAccept => '采纳建议';

  @override
  String get negKeepOriginal => '维持原安排';

  @override
  String get negConfirmReassign => '确认改派';

  @override
  String get negCancelTask => '取消任务';

  @override
  String get negStatusOpen => '待处理';

  @override
  String get negStatusAccepted => '已采纳';

  @override
  String get negStatusCountered => '已提出替代方案';

  @override
  String get negStatusRejected => '已驳回';

  @override
  String get negStatusWithdrawn => '已撤回';

  @override
  String get rippleProposalHardConflict => '建议时段存在已锁定冲突，对方审批前请留意';

  @override
  String get rippleHardConflict => '目标时段与已锁定日程冲突，无法保存';

  @override
  String rippleProposalCascade(int count) {
    return '建议时段将带动 $count 项后续任务顺延';
  }

  @override
  String rippleCascade(int count) {
    return '将带动 $count 项后续任务顺延';
  }

  @override
  String get rippleProposalClear => '建议时段余量充足，不会顺延后续任务';

  @override
  String get rippleClear => '余量充足，无需顺延后续任务';

  @override
  String get declineQuickReason1 => '本周已有高优先级排期冲突，暂无法承接';

  @override
  String get declineQuickReason2 => '需先确认前置依赖与输入条件后再推进';

  @override
  String get declineQuickReason3 => '当前并发任务较多，建议顺延排期或改派';

  @override
  String get factAddBtn => '新增资料';

  @override
  String get factLoadFailed => '加载项目资料失败，请稍后重试';

  @override
  String get factSearchHint => '搜索名称、内容或说明…';

  @override
  String get factEmptyTitle => '暂无项目资料';

  @override
  String get factEmptySearchTitle => '未找到匹配资料';

  @override
  String get factEmptySubtitle => '把易变的场地、名额或预算记在这里，引用该资料的任务将自动保持同步。';

  @override
  String get factEmptySearchSubtitle => '请更换关键词重试。';

  @override
  String factRefCount(int count) {
    return '$count 引用';
  }

  @override
  String get factUpdateBtn => '更新内容 / 修改说明';

  @override
  String get factCreateTitle => '新增项目资料';

  @override
  String factUpdateTitle(String label) {
    return '更新「$label」';
  }

  @override
  String get factScopeLabel => '所属工作区';

  @override
  String get factLabelField => '名称';

  @override
  String get factLabelHint => '例如：沙龙场地 / 预算上限';

  @override
  String get factValueField => '内容';

  @override
  String get factValueHint => '例如：漕河泾 3 楼路演厅';

  @override
  String get factDefField => '说明';

  @override
  String get factDefHint => '例如：含投影与 60 人坐席';

  @override
  String get factSaveEntryBtn => '保存条目';

  @override
  String get factSaveUpdateBtn => '保存更新';

  @override
  String get factModeValueOnly => '仅更新内容';

  @override
  String get factModeSemantic => '修改说明（通知核对）';

  @override
  String get factSemanticWarn => '修改说明后，关联任务将显示核对提示';

  @override
  String get factErrLabel => '名称不能为空且不超过 40 字';

  @override
  String get factErrValue => '内容不能为空且不超过 4000 字';

  @override
  String get factErrDef => '说明不可超过 240 字';

  @override
  String get factErrDefRequired => '说明不能为空且不超过 240 字';

  @override
  String get notifLoadFailed => '加载通知中心失败，请稍后重试';

  @override
  String get notifFilterAll => '全部';

  @override
  String get notifFilterUnread => '未读';

  @override
  String get notifFilterSchedule => '日程';

  @override
  String get notifFilterSystem => '系统';

  @override
  String get notifMarkAllRead => '全部已读';

  @override
  String get notifMarking => '处理中…';

  @override
  String get notifEmptyUnread => '暂无未读通知';

  @override
  String get notifEmptyCategory => '暂无该分类通知';

  @override
  String get notifEmptySubtitle => '任务变更、协商更新与系统公告都会显示在这里';

  @override
  String notifLoadMore(int shown, int total) {
    return '加载更多 ($shown/$total)';
  }

  @override
  String get notifKeySender => '发布人';

  @override
  String get notifKeyActor => '操作人';

  @override
  String get notifKeySource => '触发来源';

  @override
  String get notifKeyTriggerKind => '提醒类型';

  @override
  String get notifKeyScopeId => '工作区';

  @override
  String get notifKeyDueAt => '开始时间';

  @override
  String get notifKeyLabel => '项目资料';

  @override
  String get notifKeyTaskTitle => '关联任务';

  @override
  String get notifKeyReason => '原因说明';

  @override
  String get notifSourceDueSoon => '定时提醒';

  @override
  String get notifSourceScheduler => '排期调度';

  @override
  String get notifSourceAdmin => '管理员';

  @override
  String get notifSourceSystem => '系统';

  @override
  String get notifTriggerDueSoon => '临近截止提醒';

  @override
  String get notifTriggerBeforeStart => '临近开始提醒';

  @override
  String get notifDefaultTitle => 'OnCue 日程提醒';

  @override
  String get searchFailed => '搜索失败，请稍后重试';

  @override
  String get searchHint => '搜索任务、项目资料、成员或快速命令…';

  @override
  String get searchIncludeArchive => '含归档';

  @override
  String get searchSectionTasks => '任务';

  @override
  String get searchSectionFacts => '项目资料';

  @override
  String get searchSectionMembers => '工作区成员';

  @override
  String get searchSectionCommands => '快捷操作';

  @override
  String get searchNoResults => '未找到匹配的任务、资料或操作';

  @override
  String get searchGroupQuick => '快速动作';

  @override
  String get searchGroupViews => '视图切换';

  @override
  String get searchGroupNav => '导航';

  @override
  String get searchGroupWorkspaces => '工作区';

  @override
  String get searchCmdCreateTitle => '快速创建日程任务';

  @override
  String get searchCmdCreateSub => '新建日程卡片';

  @override
  String get searchCmdTimelineTitle => '切换到时间轴';

  @override
  String get searchCmdTimelineSub => '每日日程与当前时刻线';

  @override
  String get searchCmdWeekTitle => '切换到 7 日周视图';

  @override
  String get searchCmdWeekSub => '查看本周时间网格';

  @override
  String get searchCmdBoardTitle => '切换到状态看板';

  @override
  String get searchCmdBoardSub => '按待确认、前置、可执行分列查看';

  @override
  String get searchCmdInboxTitle => '打开待处理';

  @override
  String get searchCmdInboxSub => '协商、冲突与待确认事项';

  @override
  String get searchCmdFactsTitle => '打开项目资料';

  @override
  String get searchCmdFactsSub => '管理共享资料与口径同步';

  @override
  String get searchCmdNotifsTitle => '打开通知中心';

  @override
  String get searchCmdNotifsSub => '查看历史通知与系统消息';

  @override
  String get searchCmdWorkspacesTitle => '工作区与成员管理';

  @override
  String get searchCmdWorkspacesSub => '创建工作区、邀请或管理成员';

  @override
  String get searchCmdSettingsTitle => '打开设置';

  @override
  String get searchCmdSettingsSub => '账号资料、作息偏好、主题与同步设置';

  @override
  String searchCmdEnterWorkspace(String name) {
    return '进入工作区：$name';
  }

  @override
  String get searchCmdEnterWorkspaceSub => '筛选并查看该工作区日程';

  @override
  String get settingsBillingTitle => '套餐与账单';

  @override
  String get settingsBillingReadOnlyTitle => '套餐与配额';

  @override
  String settingsBillingSubCheckout(String tier) {
    return '当前套餐：$tier · 查看额度、升级或历史订单';
  }

  @override
  String settingsBillingSubReadOnly(String tier) {
    return '当前套餐：$tier · 查看实时配额与套餐说明';
  }

  @override
  String get planTierFree => '免费版';

  @override
  String get planTierPro => '专业版';

  @override
  String get planTierUnlimited => '团队版';

  @override
  String get settingsWorkspacesTitle => '工作区与成员';

  @override
  String get settingsWorkspacesSub => '管理个人与团队工作区、邀请码、成员角色与退出协作';

  @override
  String get settingsCurrentServerTitle => '当前连接服务器';

  @override
  String get settingsNotConfigured => '未配置';

  @override
  String get settingsManageServersBtn => '管理 / 切换 OnCue 服务器';

  @override
  String get settingsSignOutThis => '退出当前设备';

  @override
  String get settingsSignOutAll => '退出所有设备';

  @override
  String get settingsSignOutAllTitle => '退出所有设备';

  @override
  String get settingsSignOutAllMessage => '确定要注销当前账号在全部设备上的登录状态吗？所有设备都需要重新登录。';

  @override
  String get settingsSignOutAllConfirm => '确认全部退出';

  @override
  String get settingsAccountCardTitle => '账号资料与排期偏好';

  @override
  String get settingsProfileDisplayName => '显示名称';

  @override
  String get settingsProfileUsername => '用户名';

  @override
  String get settingsProfileEmailOptional => '邮箱（可选）';

  @override
  String get settingsProfileEmailHint => '留空可移除绑定';

  @override
  String get settingsProfileSaveBtn => '保存个人资料';

  @override
  String get settingsProfileSaved => '个人资料已保存';

  @override
  String get settingsProfileNameErr => '显示名称需为 1–40 个字符';

  @override
  String get settingsProfileUsernameErr => '用户名需为 1–32 个字符';

  @override
  String get settingsPwHeader => '修改登录密码';

  @override
  String get settingsPwCurrent => '当前密码';

  @override
  String get settingsPwNew => '新密码（至少 6 位）';

  @override
  String get settingsPwConfirm => '确认新密码';

  @override
  String get settingsPwRevokeOthers => '修改后同时注销其他设备会话';

  @override
  String get settingsPwSubmitBtn => '确认修改密码';

  @override
  String get settingsPwCurrentReq => '请输入当前密码';

  @override
  String get settingsPwNewMin => '新密码至少需要 6 位字符';

  @override
  String get settingsPwMismatch => '两次输入的新密码不一致';

  @override
  String get settingsPwUpdated => '密码已更新';

  @override
  String settingsPwUpdatedRevoked(int count) {
    return '密码已更新，并已注销 $count 个其他设备会话';
  }

  @override
  String get settingsWorkHoursTitle => '工作时段与作息偏好';

  @override
  String get settingsPresetStandard => '标准 (09:00–18:00)';

  @override
  String get settingsPresetDev => '研发 (10:00–20:00)';

  @override
  String get settingsPresetCustom => '自定义';

  @override
  String settingsWorkStart(String time) {
    return '开始 $time';
  }

  @override
  String settingsWorkEnd(String time) {
    return '结束 $time';
  }

  @override
  String get settingsQuietTitle => '启用夜间免打扰时段';

  @override
  String get settingsQuietSubOn => '免打扰时段内仅记录消息，避免高频提醒';

  @override
  String get settingsQuietSubOff => '未设置免打扰，按工作时段与常规策略提醒';

  @override
  String settingsQuietStart(String time) {
    return '免打扰起 $time';
  }

  @override
  String settingsQuietEnd(String time) {
    return '免打扰止 $time';
  }

  @override
  String get settingsCooldownLabel => '日程变更冷静期';

  @override
  String get settingsCooldownNone => '不限制 (0 分钟)';

  @override
  String get settingsCooldown60 => '60 分钟（1 小时）';

  @override
  String get settingsCooldown120 => '120 分钟（2 小时）';

  @override
  String get settingsCooldown240 => '240 分钟（4 小时）';

  @override
  String get settingsCooldown480 => '480 分钟（8 小时）';

  @override
  String settingsCooldownOther(int count) {
    return '$count 分钟';
  }

  @override
  String get settingsTimezoneLabel => '默认时区';

  @override
  String get settingsPrefsSaveBtn => '保存偏好设置';

  @override
  String get settingsPrefsSaved => '作息与排期偏好已保存';

  @override
  String get settingsWorkEndErr => '工作结束时间需晚于开始时间';

  @override
  String get settingsAppearanceTitle => '外观主题与本地提醒';

  @override
  String get settingsDueSoonSaved => '提醒提前量已保存并同步本地日程提醒';

  @override
  String get settingsDueSoonLabel => '开始前提醒时间';

  @override
  String get settingsDueSoonOff => '关闭开始前提醒';

  @override
  String get settingsDueSoon15 => '开始前 15 分钟';

  @override
  String get settingsDueSoon30 => '开始前 30 分钟';

  @override
  String get settingsDueSoon60 => '开始前 1 小时';

  @override
  String get settingsDueSoon120 => '开始前 2 小时';

  @override
  String get settingsDueSoon240 => '开始前 4 小时';

  @override
  String get settingsSuppressFgTitle => '应用在前台时静默系统弹窗';

  @override
  String get settingsSuppressFgSub => '窗口可见且处于前台时仅在应用内角标提醒，避免重复弹窗打断';

  @override
  String get settingsSyncTitle => '消息推送与后台保活';

  @override
  String get settingsSyncRateLimitedFallback => '实时同步连接数已达上限，请关闭多余设备或页面后重试';

  @override
  String get settingsSyncReconnectNow => '立即重连';

  @override
  String settingsSyncLastCatchup(String time) {
    return '上次未读同步：$time';
  }

  @override
  String get settingsSyncAutoCatchup => '切回前台或恢复网络时自动补拉未读通知';

  @override
  String get settingsSyncNowBtn => '立即同步未读消息';

  @override
  String get settingsSyncing => '同步中…';

  @override
  String settingsSyncCaughtUp(int count) {
    return '已补拉并同步 $count 条未读通知';
  }

  @override
  String get settingsSyncNoNew => '未读消息已全部同步，暂无漏收提醒';

  @override
  String get settingsTestNotifBtn => '发送测试通知';

  @override
  String get settingsSending => '发送中…';

  @override
  String get settingsTestNotifSent => '已发送测试通知，若未弹窗请检查系统通知权限或勿扰/专注模式';

  @override
  String get settingsTestNotifFailed => '无法发送系统通知，请检查系统通知权限设置';

  @override
  String get settingsIosBgNote => '后台策略：应用切入后台后采用系统日程提醒与定期后台刷新，不保持常驻连接';

  @override
  String get settingsPushEnabled => '当前服务器已启用远程推送通知';

  @override
  String get settingsPushLocal => '提醒方式：在线实时同步与系统定时提醒';

  @override
  String get settingsTrayMinimizeTitle => '关闭主窗口时最小化到系统托盘';

  @override
  String get settingsTrayMinimizeSub => '关闭窗口后继续在托盘保持消息连接与提醒';

  @override
  String get settingsTrayAutostartTitle => '开机自动启动';

  @override
  String get settingsAndroidFgTitle => '实时同步服务';

  @override
  String get settingsAndroidFgSub => '开启后台常驻通知，实时接收日程变更提醒';

  @override
  String get settingsAndroidPeriodicTitle => '后台定期同步未读通知';

  @override
  String get settingsAndroidPeriodicSub => '应用退至后台时定期检查未读提醒';

  @override
  String get settingsAndroidBatteryOn => '已忽略电池优化';

  @override
  String get settingsAndroidBatteryOff => '忽略电池优化';

  @override
  String get settingsAndroidAutostart => '自启动权限';

  @override
  String get settingsAndroidExactOn => '精确闹钟已允许';

  @override
  String get settingsAndroidExactOff => '授权精确闹钟';

  @override
  String get settingsAndroidNotifSettings => '系统通知设置';

  @override
  String get settingsSessionsTitle => '活跃登录会话';

  @override
  String get settingsSessionsSignOutOthers => '踢出其他设备';

  @override
  String get settingsSessionsSignOutOthersTitle => '踢出其他设备';

  @override
  String get settingsSessionsSignOutOthersMsg =>
      '确定要注销除当前设备外的所有其他登录会话吗？其他设备需要重新登录。';

  @override
  String get settingsSessionsSignOutOthersConfirm => '确认踢出';

  @override
  String settingsSessionsRevokedCount(int count) {
    return '已退出其他 $count 个设备会话';
  }

  @override
  String get settingsSessionsOffline => '暂无法获取设备会话列表（离线状态）';

  @override
  String get settingsSessionsEmpty => '暂无活跃会话';

  @override
  String get settingsSessionCurrentTitle => '当前设备会话';

  @override
  String get settingsSessionOtherTitle => '其他已登录设备';

  @override
  String get settingsSessionCurrentBadge => '当前设备';

  @override
  String settingsSessionMeta(String created, String expires) {
    return '登录于 $created · 过期 $expires';
  }

  @override
  String settingsSessionIdLine(String id) {
    return '会话标识：$id';
  }

  @override
  String get settingsSessionRevokeTitle => '注销该设备会话';

  @override
  String get settingsSessionRevokeMsg => '确定要强制下线该设备的登录会话吗？';

  @override
  String get settingsSessionRevokeConfirm => '确认注销';

  @override
  String get settingsSessionRevokeBtn => '注销';

  @override
  String get wsRoleOwner => '负责人';

  @override
  String get wsRoleAdmin => '管理员';

  @override
  String get wsRoleMember => '成员';

  @override
  String get wsShadowBadge => '占位成员';

  @override
  String get wsCreateTeamTitle => '新建团队工作区';

  @override
  String get wsCreateNameHint => '例如：产品研发组';

  @override
  String wsCreatedToast(String name) {
    return '已创建工作区「$name」';
  }

  @override
  String get wsJoinBtn => '通过邀请码加入';

  @override
  String get wsCreateBtn => '新建工作区';

  @override
  String get wsJoinedToast => '已成功加入工作区';

  @override
  String wsJoinedClaimedToast(int count) {
    return '已加入工作区，并认领 $count 项待分配任务';
  }

  @override
  String get wsEditTitle => '编辑工作区';

  @override
  String get wsUpdatedToast => '工作区设置已更新';

  @override
  String get wsNameLabel => '工作区名称';

  @override
  String get wsNameEmpty => '请输入工作区名称';

  @override
  String get wsAccentLabel => '标识色';

  @override
  String get wsJoinDialogTitle => '通过邀请码加入工作区';

  @override
  String get wsInviteCodeLabel => '邀请码';

  @override
  String get wsInviteCodeHint => '粘贴团队成员分享的邀请码';

  @override
  String get wsLookupBtn => '查看';

  @override
  String get wsLookingUp => '查询中';

  @override
  String wsInviterLine(String name) {
    return '邀请人：$name';
  }

  @override
  String wsShadowTakeover(String name, int count) {
    return '将接管占位成员「$name」（$count 项任务）';
  }

  @override
  String get wsConfirmJoinBtn => '确认加入';

  @override
  String get wsLoadFailed => '无法加载工作区，请稍后重试';

  @override
  String get wsEmptyTitle => '暂无工作区';

  @override
  String get wsEmptySubtitle => '可点击上方按钮新建团队工作区或输入邀请码加入。';

  @override
  String get wsPersonalOnlyMe => '仅自己可见';

  @override
  String get wsPersonalDesc =>
      '个人空间用于整理只属于你自己的日程与待办。需要与他人协作分配任务时，可新建团队工作区或通过邀请码加入团队。';

  @override
  String wsGovernanceSummary(String role, int count) {
    return '你的身份：$role · 共 $count 名成员';
  }

  @override
  String get wsInvitesTitle => '邀请与添加成员';

  @override
  String get wsCreateInviteBtn => '生成邀请码';

  @override
  String wsInviteExpires(String time) {
    return '有效期至 $time';
  }

  @override
  String get wsInviteCopied => '已复制邀请码';

  @override
  String get wsUserSearchLabel => '搜索已注册成员（用户名或昵称）';

  @override
  String wsAddedMember(String name) {
    return '已添加成员「$name」';
  }

  @override
  String wsAddedMemberClaimed(String name, int count) {
    return '已添加「$name」，并同步 $count 项待分配任务';
  }

  @override
  String get wsAlreadyInScope => '已在工作区';

  @override
  String get wsMembersListTitle => '成员列表';

  @override
  String get wsMembersEmpty => '暂无成员记录';

  @override
  String get wsRoleMenuTooltip => '调整角色';

  @override
  String get wsSetAdmin => '设为管理员';

  @override
  String get wsSetMember => '设为普通成员';

  @override
  String wsRoleUpdated(String name, String role) {
    return '已将「$name」设为$role';
  }

  @override
  String get wsRemoveMemberTitle => '移除成员';

  @override
  String wsRemoveMemberMsg(String name, String scope) {
    return '确定将「$name」移出「$scope」吗？该成员在该工作区内的未完成指派任务将自动转为待认领。';
  }

  @override
  String get wsRemoveMemberConfirm => '确认移除';

  @override
  String wsRemovedMember(String name) {
    return '已移除成员「$name」';
  }

  @override
  String wsRemovedMemberUnassigned(String name, int count) {
    return '已移除「$name」，$count 项指派任务已自动取消指派';
  }

  @override
  String get wsLeaveBtn => '退出当前工作区';

  @override
  String get wsLeaveTitle => '退出工作区';

  @override
  String wsLeaveMsg(String name) {
    return '确定退出「$name」吗？退出后你将不再收到该工作区的任务与通知。';
  }

  @override
  String get wsLeaveConfirm => '确认退出';

  @override
  String wsLeftToast(String name) {
    return '已退出工作区「$name」';
  }

  @override
  String get taskDetailTitle => '任务详情';

  @override
  String get taskCopyLinkTooltip => '复制任务链接';

  @override
  String get taskLinkCopied => '已复制任务链接';

  @override
  String get taskSaveChangesBtn => '保存修改';

  @override
  String get taskSavedToast => '日程详情已保存';

  @override
  String get taskLoadFailed => '加载任务详情失败，请稍后重试';

  @override
  String get taskDiscardTitle => '放弃未保存的修改？';

  @override
  String get taskDiscardMsg => '当前任务详情还有未保存的编辑内容，离开后将丢失这些改动。';

  @override
  String get taskDiscardConfirm => '放弃并离开';

  @override
  String get taskDiscardCancel => '继续编辑';

  @override
  String taskExternalUpdateBanner(int version) {
    return '远端任务已更新（v$version），点此重新加载最新内容';
  }

  @override
  String taskCompletedToast(String title) {
    return '已完成「$title」';
  }

  @override
  String get taskUndoBtn => '撤销';

  @override
  String taskLockedToast(String title) {
    return '已锁定「$title」';
  }

  @override
  String taskUnlockedToast(String title) {
    return '已解锁「$title」为可协商';
  }

  @override
  String taskAcceptedToast(String title) {
    return '已确认「$title」';
  }

  @override
  String taskDeclinedToast(String title) {
    return '已直接拒绝「$title」并通知发起人';
  }

  @override
  String taskAckCancelToast(String title) {
    return '已确认取消「$title」';
  }

  @override
  String get taskActionComplete => '标记完成';

  @override
  String get taskActionUndoComplete => '撤销完成';

  @override
  String get taskActionNegotiate => '协商调整';

  @override
  String get taskActionCannotDecline => '不可拒绝';

  @override
  String get taskDeclineBlockedDefault => '当前权限设置不允许直接拒绝';

  @override
  String get taskActionReschedule => '申请改期';

  @override
  String get taskRescheduleHint => '请说明冲突或延后原因…';

  @override
  String get taskActionRelay => '完成并交接';

  @override
  String get taskActionCancel => '取消任务';

  @override
  String get taskCancelTitle => '确认取消此任务？';

  @override
  String get taskCancelMsg => '取消后将通知当前负责人并移出活跃排期';

  @override
  String get taskCancelConfirm => '确认取消';

  @override
  String get taskCancelKeep => '暂不取消';

  @override
  String taskDeclineTitle(String title) {
    return '拒绝「$title」';
  }

  @override
  String get taskDeclineReasonLabel => '拒绝原因（选填，任务将退回发起人）';

  @override
  String get taskDeclineConfirm => '确认拒绝';

  @override
  String get taskRelayTitle => '完成并交接下一步';

  @override
  String get taskRelayAssigneeLabel => '交接给成员';

  @override
  String get taskRelayNextTitleLabel => '后续任务标题';

  @override
  String get taskRelayTitleEmpty => '请输入后续任务标题';

  @override
  String get taskRelayConfirm => '确认交接';

  @override
  String get taskStepsSection => '执行步骤（最多 3 项）';

  @override
  String taskStepLabel(int index) {
    return '步骤 $index';
  }

  @override
  String get taskStepHint => '添加新执行步骤…';

  @override
  String get taskStepAddTooltip => '添加步骤';

  @override
  String get taskStepTooLong => '每项执行步骤不可超过 25 字';

  @override
  String taskTitleInvalid(int max) {
    return '标题不能为空且视觉长度不可超过 $max 单位';
  }

  @override
  String get taskPendingDiffTitle => '任务内容有变更，请核对后确认';

  @override
  String get taskScheduleSection => '时间与排期影响预览';

  @override
  String taskDepsSection(int count) {
    return '前置依赖（$count）';
  }

  @override
  String get taskDepsAddBtn => '添加前置';

  @override
  String get taskDepsEmpty => '暂无前置任务限制';

  @override
  String taskDepsFallback(String id) {
    return '前置任务 ($id)';
  }

  @override
  String get taskDepsDialogTitle => '添加前置依赖';

  @override
  String get taskDepsDialogEmpty => '当前工作区暂无可关联的其他任务';

  @override
  String get taskHandoffSection => '负责人与转派';

  @override
  String get taskHandoffSelect => '选择目标成员';

  @override
  String taskHandoffRadar(int count) {
    return '当前进行中 $count 项';
  }

  @override
  String taskHandoffRadarSlot(int count, String time) {
    return '当前进行中 $count 项 · 最近空档 $time';
  }

  @override
  String get taskHandoffSelected => '已选择转派目标成员';

  @override
  String get taskHandoffConfirm => '确认转派';

  @override
  String get taskMissingSlotsTitle => '待补充信息';

  @override
  String get taskSlotRequested => '已向发起人请求补充';

  @override
  String get taskSlotMissing => '尚缺该信息';

  @override
  String get taskSlotRequestBtn => '请发起人补充';

  @override
  String get taskSlotFillBtn => '补全';

  @override
  String taskSlotFillTitle(String label) {
    return '补全：$label';
  }

  @override
  String taskSlotFillHint(String label) {
    return '填入$label…';
  }

  @override
  String get taskSlotSaveAsFact => '同时保存到项目资料';

  @override
  String get taskLinkedFactsTitle => '关联项目资料';

  @override
  String get taskFactAckBtn => '确认已核对';

  @override
  String taskNegSectionTitle(int count) {
    return '协商与拒绝记录（$count）';
  }

  @override
  String get taskNegCancelMsg => '同意取消后，该任务将标记为取消通知状态并移出活跃排期。';

  @override
  String get taskNegKindDecline => '直接拒绝';

  @override
  String get taskNegKindProposal => '协商调整';

  @override
  String taskNegRawMessage(String text) {
    return '原始说明：$text';
  }

  @override
  String taskNegLeaderReply(String text) {
    return '发起人回复：$text';
  }

  @override
  String get taskNegDialogTitle => '发起协商调整';

  @override
  String get taskNegPresetsLabel => '一键套用建议方案';

  @override
  String get taskNegStanceLabel => '调整诉求';

  @override
  String get taskNegStanceTime => '调整时间 / 时长';

  @override
  String get taskNegStanceDeliverable => '调整交付物';

  @override
  String get taskNegStanceReassign => '建议转派';

  @override
  String get taskNegStanceCancel => '建议取消';

  @override
  String get taskNegRawLabel => '协商说明';

  @override
  String get taskNegRawHint => '说明冲突原因、期望的新时间或调整建议…';

  @override
  String get taskNegSummaryLabel => '对方可见摘要（选填，留空将自动从说明截取）';

  @override
  String get taskNegPickTime => '选择建议时间';

  @override
  String get taskNegDeliverableLabel => '建议交付物';

  @override
  String get taskNegAssigneeLabel => '建议改派给（选填）';

  @override
  String get taskNegErrEmpty => '请填写协商说明或摘要';

  @override
  String get taskNegErrRawLen => '协商说明不能超过 800 字';

  @override
  String get taskNegErrSummaryLen => '摘要不能超过 240 字';

  @override
  String get taskNegSentToast => '协商提案已发送';

  @override
  String get taskNegSubmitBtn => '提交协商';

  @override
  String taskAttSectionTitle(int count, int max) {
    return '任务附件 ($count/$max)';
  }

  @override
  String taskAttLimitHint(String size) {
    return '单文件上限 $size';
  }

  @override
  String taskAttLimitHintWithStorage(String size, String used, String total) {
    return '单文件上限 $size · 已用 $used / $total';
  }

  @override
  String get taskAttUploadBtn => '上传附件';

  @override
  String get taskAttUploading => '上传中…';

  @override
  String get taskAttLimitReached => '已达附件上限';

  @override
  String get taskAttLoadFailed => '附件加载失败，点击重试';

  @override
  String get taskAttEmpty => '暂无附件';

  @override
  String get taskAttDeleteTitle => '确认删除附件？';

  @override
  String taskAttDeleteMsg(String name) {
    return '删除后「$name」无法恢复。';
  }

  @override
  String taskAttMaxCountToast(int max) {
    return '单个任务最多上传 $max 个附件，请先删除旧附件后再试';
  }

  @override
  String get taskAttEmptyFileToast => '所选文件为空，无法上传';

  @override
  String taskAttUploadedToast(String name) {
    return '已上传「$name」';
  }

  @override
  String taskAttSavedToast(String name) {
    return '已保存「$name」';
  }

  @override
  String get taskAttSaveTooltip => '保存到本地';

  @override
  String get taskAttPreviewTooltip => '安全预览图片';

  @override
  String taskAttPlanFileLimitDetail(String size) {
    return '单个附件大小超出当前套餐上限（最大 $size），请升级套餐或压缩文件。';
  }

  @override
  String taskAttPlanStorageLimitDetail(String size) {
    return '附件存储空间不足（总容量 $size），请清理旧附件或升级套餐。';
  }

  @override
  String get taskHistoryTitle => '原始记录与操作日志';

  @override
  String get taskHistoryManual => '手动创建';

  @override
  String get auditCreate => '创建任务';

  @override
  String get auditPatch => '编辑详情';

  @override
  String get auditAccept => '接受任务';

  @override
  String get auditDecline => '直接拒绝';

  @override
  String get auditRequestReschedule => '申请改期';

  @override
  String get auditComplete => '标记完成';

  @override
  String get auditUndoComplete => '撤销完成';

  @override
  String get auditHandoff => '转派他人';

  @override
  String get auditCompleteAndRelay => '完成并交接';

  @override
  String get auditToggleRigidity => '切换锁定状态';

  @override
  String get auditCancel => '取消任务';

  @override
  String get auditAckCancel => '知晓取消通知';

  @override
  String get auditUnassignRemoved => '成员移除自动取消指派';

  @override
  String get auditFillSlot => '补充待定信息';

  @override
  String get auditRequestSlotFill => '请求补充信息';

  @override
  String get auditNegSubmitted => '发起协商';

  @override
  String get auditNegAccept => '采纳协商建议';

  @override
  String get auditNegCounter => '提出替代方案';

  @override
  String get auditNegReject => '维持原安排';

  @override
  String get auditNegReassign => '协商转派';

  @override
  String get auditNegRelease => '转为待指派';

  @override
  String get auditNegCancel => '同意取消任务';

  @override
  String get auditAttAdded => '上传附件';

  @override
  String get auditAttRemoved => '删除附件';

  @override
  String get billingDisabledTitle => '当前未启用计费功能';

  @override
  String get billingDisabledSubtitle => '该 OnCue 服务器未开启套餐计费，所有标准协作功能均可直接使用';

  @override
  String get billingRefreshTooltip => '刷新状态';

  @override
  String get billingLoadFailed => '加载套餐与账单失败，请稍后重试';

  @override
  String get billingReadOnlyTitle => '套餐与配额说明';

  @override
  String get billingReadOnlyBody =>
      '当前客户端仅展示账号现有套餐与实时配额。如需变更套餐、调整周期或获取账单，请用网页浏览器访问所连服务器的「设置 → 套餐与账单」';

  @override
  String billingReadOnlyServer(String url) {
    return '当前服务器：$url';
  }

  @override
  String billingPendingNotice(int count) {
    return '当前有 $count 笔待支付订单，请先完成现有支付或等待超时后再新建（上限 5 笔）';
  }

  @override
  String get billingCycleMonthly => '按月';

  @override
  String get billingCycleYearly => '按年';

  @override
  String get billingPerMonth => '月';

  @override
  String get billingPerYear => '年';

  @override
  String get billingSandboxTag => ' (测试)';

  @override
  String get billingCurrencyUnavailable => '该币种未开放';

  @override
  String get billingCurrentPlanBadge => '当前套餐';

  @override
  String get billingCurrentActive => '当前生效中';

  @override
  String get billingDefaultPlan => '默认套餐';

  @override
  String get billingOrdering => '下单中…';

  @override
  String get billingNoChannelBtn => '暂未开通在线支付';

  @override
  String get billingDowngradeBlockedBtn => '高阶套餐未到期';

  @override
  String get billingDowngradeBlockedNote => '当前高阶套餐未到期，暂不支持直接降级';

  @override
  String get billingRenewBtn => '续费套餐';

  @override
  String get billingSubscribeBtn => '立即开通';

  @override
  String get billingNoChannelToast => '当前币种暂不支持在线支付，请联系管理员';

  @override
  String get billingUpdatedToast => '套餐或支付状态已更新';

  @override
  String get billingOrderPaidMsg => '支付成功，套餐已生效';

  @override
  String billingOrderStatusMsg(String status) {
    return '当前订单状态：$status';
  }

  @override
  String get billingOrderCheckFailed => '查询订单状态失败，请稍后重试';

  @override
  String billingCheckoutPaidTitle(String plan) {
    return '支付成功 · $plan';
  }

  @override
  String billingCheckoutTitle(String status, String plan, String amount) {
    return '$status · $plan（$amount）';
  }

  @override
  String billingCheckoutOrderLine(String orderId, String status) {
    return '订单号：$orderId · $status';
  }

  @override
  String get billingQrHint => '请使用对应应用扫码支付，页面将自动更新状态';

  @override
  String get billingChecking => '查询中…';

  @override
  String get billingRefreshPayment => '刷新支付状态';

  @override
  String get billingRefreshAfterPaid => '已完成支付？刷新状态';

  @override
  String get billingOpenCheckout => '前往支付收银台';

  @override
  String get billingCopyCode => '复制支付码';

  @override
  String get billingCopiedCode => '已复制支付链接';

  @override
  String get billingQrExpiredOverlay => '二维码已过期\n请重新发起下单';

  @override
  String get billingQrExpired => '订单二维码已过期';

  @override
  String billingQrRemaining(String time) {
    return '二维码有效剩余 $time';
  }

  @override
  String get billingSubActive => '生效中';

  @override
  String get billingSubPastDue => '宽限期';

  @override
  String get billingSubExpired => '已过期（当前为免费版）';

  @override
  String get billingSubTrialing => '试用中';

  @override
  String get billingSubCanceled => '已取消';

  @override
  String billingValidUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String billingContact(String email) {
    return '账单咨询：$email';
  }

  @override
  String get billingQuotaAi => '今日 AI 额度';

  @override
  String get billingQuotaMembers => '单工作区成员上限';

  @override
  String get billingQuotaFile => '单附件上限';

  @override
  String get billingQuotaStorage => '已用附件空间';

  @override
  String billingQuotaMembersVal(int count) {
    return '$count 人';
  }

  @override
  String billingOrderHistory(int count) {
    return '历史订单（$count）';
  }

  @override
  String billingRefundedAmount(String amount) {
    return '已退 $amount';
  }

  @override
  String get orderStatusPending => '待支付';

  @override
  String get orderStatusPaid => '已支付';

  @override
  String get orderStatusFailed => '下单失败';

  @override
  String get orderStatusExpired => '已超时';

  @override
  String get orderStatusRefunded => '已退款';

  @override
  String get orderStatusCanceled => '已取消';

  @override
  String get trayOpen => '打开 OnCue';

  @override
  String trayUnread(int count) {
    return '未读通知 ($count)';
  }

  @override
  String get traySchedule => '我的日程';

  @override
  String get trayInbox => '待处理';

  @override
  String get traySettings => '设置';

  @override
  String get trayQuit => '退出 OnCue';

  @override
  String trayTooltipUnread(int count) {
    return 'OnCue · $count 条未读通知';
  }

  @override
  String get trayTooltipConnected => 'OnCue · 实时同步';

  @override
  String get trayTooltipConnecting => 'OnCue · 连接中';

  @override
  String get trayTooltipReconnecting => 'OnCue · 重连中';

  @override
  String get trayTooltipRateLimited => 'OnCue · 连接达上限';

  @override
  String get trayTooltipOffline => 'OnCue · 离线';

  @override
  String reminderDueBody(String time, int minutes) {
    return '日程将在 $time 开始（提前 $minutes 分钟提醒）';
  }

  @override
  String get reminderDueChannelName => '日程开始提醒';

  @override
  String get reminderDueChannelDesc => '日程开始前发送本地提醒';

  @override
  String get reminderLiveChannelName => 'OnCue 实时通知';

  @override
  String get reminderLiveChannelDesc => '实时任务变更、套餐与系统通知';

  @override
  String get reminderTestTitle => 'OnCue 通知测试';

  @override
  String get reminderTestBody => '系统通知通道正常，日程和协作提醒将通过这里送达';

  @override
  String get androidSyncForegroundText => 'OnCue 正在实时同步日程提醒';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';
}
