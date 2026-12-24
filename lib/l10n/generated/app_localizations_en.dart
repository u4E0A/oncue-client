// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OnCue';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageFollowSystem => 'Follow System';

  @override
  String get languageSystemShort => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChineseSimplified => '简体中文';

  @override
  String get commonOk => 'OK';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaving => 'Saving...';

  @override
  String get commonSubmitting => 'Submitting...';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonReload => 'Reload';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSearching => 'Searching...';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonCreating => 'Creating...';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonDownload => 'Download';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonNone => 'None';

  @override
  String get commonEmpty => 'Empty';

  @override
  String get commonMe => 'Me';

  @override
  String get commonMeSuffix => ' (Me)';

  @override
  String get commonCollaborator => 'Collaborator';

  @override
  String get commonAdminBadge => 'Admin';

  @override
  String get commonUnassigned => 'Unassigned';

  @override
  String get commonPersonalSpace => 'Personal Space';

  @override
  String get commonPersonalSpaceSelf => 'Personal Space (Private)';

  @override
  String get commonAllWorkspaces => 'All Workspaces';

  @override
  String get commonWorkspace => 'Workspace';

  @override
  String commonMinutesShort(int count) {
    return '$count min';
  }

  @override
  String commonDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String commonCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String commonVersionTag(int version) {
    return 'v$version';
  }

  @override
  String get commonLocalSnapshot => 'Local snapshot';

  @override
  String commonOfflineCacheBanner(String stamp) {
    return 'Offline cache ($stamp) - read-only';
  }

  @override
  String get commonOfflineReadOnlyBadge => 'Offline read-only';

  @override
  String get commonOperationFailed => 'Request failed. Try again.';

  @override
  String get commonUnlimited => 'Unlimited';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonListSeparator => ', ';

  @override
  String get authDefaultSubtitle => 'Team scheduling and coordination';

  @override
  String get authCheckingSession => 'Checking session...';

  @override
  String get authSessionExpired => 'Session expired. Sign in again.';

  @override
  String get authNoServer => 'Select or connect an OnCue server first.';

  @override
  String get authSwitchServer => 'Switch server';

  @override
  String get authFirstRunBanner =>
      'First run: create the initial admin account.';

  @override
  String get authTabSignIn => 'Sign in';

  @override
  String get authTabRegister => 'Register';

  @override
  String get authSignInBtn => 'Sign in';

  @override
  String get authCreateAccountBtn => 'Create account';

  @override
  String get authUsernameOrEmailLabel => 'Username or email';

  @override
  String get authUsernameHandleLabel => 'Username (@handle, optional)';

  @override
  String get authDisplayNameLabel => 'Display name';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authInviteOptional => 'Team invite code (optional)';

  @override
  String get authInviteRequired => 'Team invite code (required)';

  @override
  String authInvitePreview(String scopeName, String inviter) {
    return 'Join \"$scopeName\" (invited by $inviter)';
  }

  @override
  String authInvitePreviewWithTasks(
    String scopeName,
    String inviter,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks to claim',
      one: '1 task to claim',
    );
    return 'Join \"$scopeName\" (invited by $inviter, $_temp0)';
  }

  @override
  String authPasswordStrength(String level) {
    return 'Password strength: $level';
  }

  @override
  String get authStrengthWeak => 'Weak';

  @override
  String get authStrengthMedium => 'Medium';

  @override
  String get authStrengthStrong => 'Strong';

  @override
  String get authErrCredentialsRequired => 'Enter username/email and password.';

  @override
  String get authErrInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrPasswordMin => 'Password must be at least 6 characters.';

  @override
  String get authErrPasswordMismatch => 'Passwords do not match.';

  @override
  String get authErrForgotIdentRequired => 'Enter your username or email.';

  @override
  String get authErrForgotFailed => 'Failed to send reset email.';

  @override
  String get authErrResetTokenRequired => 'Enter the reset token.';

  @override
  String get authErrResetFailed =>
      'Password reset failed. Check the token and try again.';

  @override
  String get authErrRegClosed =>
      'Registration is closed on this server. Contact an admin.';

  @override
  String get authErrRegInviteOnly =>
      'Registration requires an invite code on this server.';

  @override
  String get authAccountCreatedVerify =>
      'Account created. Verify your email before signing in.';

  @override
  String get authPendingVerifyTitle => 'Email verification required';

  @override
  String get authResendVerifyBtn => 'Resend verification email';

  @override
  String get authResendingVerify => 'Sending...';

  @override
  String get authEnterVerifyTokenBtn => 'Enter verification token';

  @override
  String get authVerifyDialogTitle => 'Verify email';

  @override
  String get authVerifyDialogHint => 'Paste the token from the email';

  @override
  String get authVerifyDialogEmpty => 'Enter the verification token.';

  @override
  String get authVerifyDialogConfirm => 'Verify';

  @override
  String get authVerifyDialogSubmitting => 'Verifying...';

  @override
  String authEmailVerifiedBanner(String username) {
    return 'Email verified for @$username. Sign in with your password.';
  }

  @override
  String get authForgotTitle => 'Reset password';

  @override
  String get authForgotDescNoSmtp =>
      'Mail delivery is not configured on this server. Contact an admin to reset your password.';

  @override
  String get authForgotDescSmtp =>
      'Enter your username or email. A one-time reset token will be sent (valid for 1 hour).';

  @override
  String get authSendResetBtn => 'Send reset email';

  @override
  String get authSendingReset => 'Sending...';

  @override
  String get authEnterResetToken => 'Enter reset token';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authResetTitle => 'Set new password';

  @override
  String get authResetDesc =>
      'Paste the reset token from your email and choose a new password. Other sessions will be signed out.';

  @override
  String get authResetTokenLabel => 'Reset token';

  @override
  String get authNewPasswordMinLabel => 'New password (6+ chars)';

  @override
  String get authConfirmResetBtn => 'Reset password';

  @override
  String authPasswordResetDone(String username) {
    return 'Password reset for @$username. Sign in with your new password.';
  }

  @override
  String get welcomeSubtitle => 'Personal and team scheduling workspace';

  @override
  String get welcomeFeatViewsTitle => 'Timeline, week grid, and board';

  @override
  String get welcomeFeatViewsDesc =>
      'Track daily schedules and flexible weekly work, with offline read-only access.';

  @override
  String get welcomeFeatNegTitle => 'Negotiation and ripple previews';

  @override
  String get welcomeFeatNegDesc =>
      'Accept, reschedule, or reassign clearly with conflict checks before saving.';

  @override
  String get welcomeFeatSyncTitle => 'Live sync and timely reminders';

  @override
  String get welcomeFeatSyncDesc =>
      'Desktop tray status and compliant mobile scheduling reminders.';

  @override
  String get welcomeActionTitleDefault => 'Get started';

  @override
  String get welcomeActionTitleSelfHost => 'Connect your OnCue server';

  @override
  String get welcomeActionDescDefault =>
      'Sign in to the default service or connect a self-hosted instance.';

  @override
  String get welcomeActionDescSelfHost =>
      'Connect to a self-hosted or team OnCue server to sync schedules.';

  @override
  String welcomeConnectErrorTitle(String name) {
    return 'Could not reach default server ($name)';
  }

  @override
  String get welcomeFallbackSelfHosted => 'Use a self-hosted server';

  @override
  String get welcomeSignInDefault => 'Sign in / Register';

  @override
  String get welcomeConnecting => 'Connecting...';

  @override
  String get welcomeConnectSelfHosted => 'Connect self-hosted server';

  @override
  String welcomeDefaultNote(String name) {
    return 'Default: $name. Switch servers anytime.';
  }

  @override
  String get welcomeConnectServerBtn => 'Connect OnCue server';

  @override
  String get welcomeSelfHostNote =>
      'Works with self-hosted or team OnCue servers.';

  @override
  String welcomeManageSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Manage saved servers ($count)',
      one: 'Manage saved server (1)',
    );
    return '$_temp0';
  }

  @override
  String get welcomeConnectFailed =>
      'Connection failed. Check the network or try a self-hosted server.';

  @override
  String get defaultServerFallbackName => 'OnCue Cloud';

  @override
  String get instTitle => 'Connect OnCue server';

  @override
  String get instSubtitle => 'Enter your server URL to continue';

  @override
  String get instBackToWorkspace => 'Back to app';

  @override
  String get instUrlLabel => 'Server URL';

  @override
  String instUseDefaultBtn(String name) {
    return 'Use default ($name)';
  }

  @override
  String get instUrlHint =>
      'https://oncue.example.com or http://127.0.0.1:8000';

  @override
  String get instUrlEmpty => 'Enter a server URL.';

  @override
  String get instUrlInvalid =>
      'Enter a valid http:// or https:// URL with a hostname.';

  @override
  String get instNameLabel => 'Display label (optional)';

  @override
  String get instNameHint => 'e.g., Team workspace, Personal server';

  @override
  String get instProbeBtn => 'Test connection';

  @override
  String get instProbing => 'Testing...';

  @override
  String get instSaveConnectBtn => 'Connect and continue';

  @override
  String get instProbeFailed => 'Could not reach server. Check the URL.';

  @override
  String get instSaveFailed =>
      'Failed to save or connect to server. Try again.';

  @override
  String instSavedHeading(int count) {
    return 'Saved servers ($count)';
  }

  @override
  String get instActiveBtn => 'Active';

  @override
  String get instSwitchBtn => 'Switch';

  @override
  String get instRemoveTooltip => 'Remove server';

  @override
  String get instRemoveTitle => 'Remove server?';

  @override
  String instRemoveMessage(String name) {
    return 'Remove \"$name\" and clear local credentials and cached data?';
  }

  @override
  String get instRemoveConfirm => 'Remove';

  @override
  String get instCapInitialized => 'Initialized';

  @override
  String get instCapNeedsSetup => 'Admin setup pending';

  @override
  String get instRegOpen => 'Open registration';

  @override
  String get instRegInviteOnly => 'Invite only';

  @override
  String get instRegClosed => 'Registration closed';

  @override
  String instCapAttachmentLimit(String size) {
    return 'Max file $size';
  }

  @override
  String get instCapStorageS3 => 'Object storage';

  @override
  String get instCapStorageLocal => 'Local storage';

  @override
  String get instCapLlmReady => 'AI configured';

  @override
  String get instCapLlmOff => 'Standard mode (no AI)';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navScheduleDesktop => 'My Schedule';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navFacts => 'Facts';

  @override
  String get navFactsDesktop => 'Project Facts';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navNotificationsDesktop => 'Notification Center';

  @override
  String get navSettings => 'Settings';

  @override
  String get navWorkspaces => 'Workspaces';

  @override
  String get navNewWorkspaceTooltip => 'New workspace';

  @override
  String get navTierScoped => 'Busy only';

  @override
  String get navTierFederated => 'External';

  @override
  String get navTierShared => 'Shared';

  @override
  String get navAccountMenuTooltip => 'Account menu';

  @override
  String get navAccountAndPrefs => 'Account & preferences';

  @override
  String get navWorkspacesAndMembers => 'Workspaces & members';

  @override
  String get navPlansAndBilling => 'Plans & billing';

  @override
  String get navPlansAndQuota => 'Plans & quota';

  @override
  String get navThemeSystem => 'Theme: System';

  @override
  String get navThemeLight => 'Theme: Light';

  @override
  String get navThemeDark => 'Theme: Dark';

  @override
  String get navSignOut => 'Sign out';

  @override
  String get navSignOutTitle => 'Sign out?';

  @override
  String get navSignOutMessage =>
      'This clears credentials and cached data on this device.';

  @override
  String navHeaderTodaySummary(int todayCount, int readyCount) {
    return '$todayCount today · $readyCount ready';
  }

  @override
  String navHeaderInboxSummary(int count) {
    return '$count pending';
  }

  @override
  String navHeaderFactsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count facts',
      one: '1 fact',
    );
    return '$_temp0';
  }

  @override
  String get navSearchPlaceholder => 'Search tasks, facts, or commands...';

  @override
  String get navDismissAnnouncement => 'Dismiss announcement';

  @override
  String get navShortcutsTooltip => 'Walkthroughs and shortcuts (?)';

  @override
  String get navShortcutsTitle => 'Walkthroughs and shortcuts';

  @override
  String get navShortcutSearch => 'Command palette & search';

  @override
  String get navShortcutNew => 'Quick-create a task';

  @override
  String get navShortcutRefresh => 'Refresh workspace';

  @override
  String get navShortcutViews => 'Timeline / Week / Board';

  @override
  String get navHelpTabDemos => 'Walkthroughs';

  @override
  String get navHelpTabKeys => 'Keyboard shortcuts';

  @override
  String get navShortcutGroupGlobal => 'Global & navigation';

  @override
  String get navShortcutGroupSchedule => 'Schedule & actions';

  @override
  String get navShortcutHelp => 'Open help';

  @override
  String get navShortcutClose => 'Close overlay';

  @override
  String get navShortcutShiftWeek => 'Previous / next / this week';

  @override
  String get navShortcutReadyOnly => 'Ready tasks only';

  @override
  String get navShortcutSave => 'Save task changes';

  @override
  String get navDemoSlotCreateTitle => 'Click an empty slot to quick-create';

  @override
  String get navDemoSlotCreateBadge => '+ New task';

  @override
  String get navDemoLockTitle => 'Lock important time blocks';

  @override
  String get navDemoLockTask => 'Clinic visit';

  @override
  String get navDemoLockBadge => 'Locked';

  @override
  String get navDemoNegotiateTitle => 'Reschedule & preview ripple impact';

  @override
  String get navDemoNegotiateTask => 'API sync';

  @override
  String get navDemoNegotiateFollowUp => 'Release prep';

  @override
  String get navDemoNegotiateShift => '-> Shifted';

  @override
  String get navDemoSearchTitle => 'Jump anywhere with Command Search';

  @override
  String get navDemoSearchResult => 'Jump to task / fact / workspace';

  @override
  String get navThemeLabel => 'Appearance';

  @override
  String get settingsThemeDesc => 'Switch light, dark, or follow system';

  @override
  String get sseLive => 'Live';

  @override
  String get sseLiveTip => 'Live sync connected';

  @override
  String get sseConnecting => 'Connecting';

  @override
  String get sseConnectingTip => 'Establishing live sync connection';

  @override
  String get sseReconnecting => 'Reconnecting';

  @override
  String get sseReconnectingTap => 'Reconnecting - retry';

  @override
  String get sseReconnectingTip => 'Reconnecting live sync. Tap to retry now.';

  @override
  String get sseRateLimited => 'Limit reached';

  @override
  String get sseRateLimitedTip =>
      'Live connection limit reached. Close extra tabs or devices and retry.';

  @override
  String get sseOffline => 'Offline';

  @override
  String get sseOfflineTap => 'Offline - retry';

  @override
  String get sseOfflineTip => 'Offline. Tap to reconnect.';

  @override
  String get errVersionConflict =>
      'Updated by someone else. Refresh and try again.';

  @override
  String get errHardLockConflict =>
      'Conflicts with a locked schedule item. Choose another time.';

  @override
  String get errIdempotencyConflict =>
      'Duplicate-protection parameters changed. Refresh and try again.';

  @override
  String get errRateLimited => 'Too many requests. Try again later.';

  @override
  String errRateLimitedWait(String wait) {
    return 'Too many requests. $wait';
  }

  @override
  String errRetryAfterSec(int count) {
    return 'Try again in ${count}s';
  }

  @override
  String errRetryAfterMin(int count) {
    return 'Try again in ${count}m';
  }

  @override
  String errRetryAfterMinSec(int mins, int secs) {
    return 'Try again in ${mins}m ${secs}s';
  }

  @override
  String errInputTooLargeChunks(int count) {
    return 'Too many segments (max $count). Split the input and try again.';
  }

  @override
  String errInputTooLargeChars(int count) {
    return 'Input exceeds the limit (max $count chars). Shorten or split it.';
  }

  @override
  String get errInputTooLarge =>
      'Input exceeds the single-request limit. Shorten or split it.';

  @override
  String errRequestTooLargeBytes(String size) {
    return 'Request exceeds size limit (max $size). Reduce and retry.';
  }

  @override
  String get errRequestTooLarge =>
      'Request exceeds server size limit. Reduce and retry.';

  @override
  String get errParserFileTooLarge =>
      'Uploaded file exceeds the parser size limit. Shorten or split it.';

  @override
  String errAttachmentTooLargeBytes(String size) {
    return 'File exceeds server limit (max $size). Compress and retry.';
  }

  @override
  String get errAttachmentTooLarge =>
      'File exceeds the server attachment limit.';

  @override
  String get errLlmNotConfigured =>
      'AI service is not configured on this server. Create manually or contact an admin.';

  @override
  String get errEmailNotVerified =>
      'Email is not verified yet. Check your inbox and try again.';

  @override
  String get errPlanLimitExceeded => 'Current plan limit reached.';

  @override
  String get errAiQuotaExceeded =>
      'Daily AI quota reached. Try again tomorrow or upgrade.';

  @override
  String get errBillingConfigError =>
      'Billing or payment configuration error. Contact an admin.';

  @override
  String get errPaymentChannelDisabled =>
      'This payment channel is unavailable. Choose another method.';

  @override
  String get errPaymentGatewayError =>
      'Payment service request failed. Try again later.';

  @override
  String get errCurrencyMismatch =>
      'Selected currency is not supported by this plan or channel.';

  @override
  String get errBillingNotFound => 'Plan or order not found.';

  @override
  String get errUnauthorized => 'Session expired. Sign in again.';

  @override
  String get errForbidden => 'Permission denied.';

  @override
  String get errServiceUnavailable =>
      'Service temporarily unavailable. Try again later.';

  @override
  String get errNetworkTimeout =>
      'Connection timed out. Check your network and server URL.';

  @override
  String get errNetworkUnreachable =>
      'Could not reach OnCue server. Check the service status and URL.';

  @override
  String get errTlsCertificate => 'HTTPS certificate verification failed.';

  @override
  String get errRequestCancelled => 'Request cancelled.';

  @override
  String get errNetworkError => 'Network error occurred.';

  @override
  String get errInvalidRedirectLocation =>
      'Attachment download redirect is missing a Location header.';

  @override
  String get errInvalidRedirectScheme =>
      'Attachment download redirect uses an unsupported scheme.';

  @override
  String errHttpStatus(int status) {
    return 'Request failed ($status)';
  }

  @override
  String get errDialogPendingOrdersTitle => 'Pending order limit reached';

  @override
  String get errDialogPendingOrdersNote =>
      'Complete or wait for existing pending orders to expire before creating a new one.';

  @override
  String get errDialogRateLimitedTitle => 'Too many requests';

  @override
  String get errDialogAttachmentTitle => 'Attachment too large';

  @override
  String get errDialogParserFileTitle => 'File too large to parse';

  @override
  String get errDialogInputTitle => 'Input too large';

  @override
  String get errDialogRequestTitle => 'Request too large';

  @override
  String get errDialogAiQuotaTitle => 'Daily AI quota reached';

  @override
  String get errDialogPlanAttachmentTitle => 'Attachment exceeds plan limit';

  @override
  String get errDialogServerAttachmentTitle =>
      'Attachment exceeds server limit';

  @override
  String get errDialogPlanStorageTitle => 'Storage quota reached';

  @override
  String get errDialogServerStorageTitle => 'Server storage limit reached';

  @override
  String get errDialogMembersTitle => 'Workspace member limit reached';

  @override
  String get errDialogPlanGenericTitle => 'Plan limit reached';

  @override
  String get errDialogServerGenericTitle => 'Server limit reached';

  @override
  String get errDialogWebBillingNote =>
      'Manage plans and quotas in the OnCue web app.';

  @override
  String errUsageAi(int used, int limit) {
    return 'Used today: $used / $limit';
  }

  @override
  String errUsageAiWithReq(int used, int limit, int required) {
    return 'Used today: $used / $limit · Est. $required units';
  }

  @override
  String errUsageStorage(String used, String limit) {
    return 'Storage: $used / $limit';
  }

  @override
  String errUsageAttachment(String actual, String limit) {
    return 'File: $actual · Limit: $limit';
  }

  @override
  String errUsageMembers(int current, int limit) {
    return 'Members: $current / $limit';
  }

  @override
  String errPayloadChunks(int actual, int max) {
    return 'Segments: $actual · Limit: $max';
  }

  @override
  String errPayloadChars(int actual, int max) {
    return 'Length: $actual chars · Limit: $max';
  }

  @override
  String errPayloadBytes(String actual, String max) {
    return 'Size: $actual · Limit: $max';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get dateTbd => 'TBD';

  @override
  String get dateTbdFull => 'Unscheduled';

  @override
  String get dateFlexible => 'Flexible This Week';

  @override
  String get dateThisWeek => 'This week';

  @override
  String get datePrevWeek => 'Previous week';

  @override
  String get dateNextWeek => 'Next week';

  @override
  String get dateTimeCol => 'Time';

  @override
  String get dateSpan1Day => '1d';

  @override
  String get dateSpan3Day => '3d';

  @override
  String get dateSpan7Day => '7d';

  @override
  String dateNowStamp(String time) {
    return 'Now $time';
  }

  @override
  String get dateTodayChip => 'Today 18:00';

  @override
  String get dateTomorrowChip => 'Tomorrow 10:00';

  @override
  String get statePending => 'Pending';

  @override
  String get stateWaiting => 'Waiting';

  @override
  String get stateReady => 'Ready';

  @override
  String get stateConflict => 'Conflict';

  @override
  String get stateDone => 'Done';

  @override
  String get stateCancelled => 'Cancelled';

  @override
  String get timingOverdue => 'Overdue';

  @override
  String get timingInProgress => 'In progress';

  @override
  String get timingDueSoon => 'Due soon';

  @override
  String get rigidityLocked => 'Locked';

  @override
  String get rigidityNegotiable => 'Negotiable';

  @override
  String get timeModeExact => 'Exact time';

  @override
  String get timeModeFlexible => 'Flexible';

  @override
  String get timeModeTbd => 'TBD';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDueAt => 'Due time';

  @override
  String get fieldDurationMinutes => 'Duration';

  @override
  String get fieldDeliverable => 'Deliverable';

  @override
  String get fieldChecklist => 'Steps';

  @override
  String get fieldAssigneeId => 'Assignee';

  @override
  String get fieldTimeMode => 'Time mode';

  @override
  String get fieldRigidity => 'Lock status';

  @override
  String get fieldDependsOn => 'Dependencies';

  @override
  String get fieldFactRefs => 'Linked facts';

  @override
  String get schedChooseStart => 'Select start time';

  @override
  String get schedAllMembers => 'All assignees';

  @override
  String get schedTeam => 'Team schedule';

  @override
  String get schedMoreScopes => 'More workspaces';

  @override
  String get schedDraftHint =>
      'Enter a task title, then press Enter to schedule';

  @override
  String get schedNextHour => 'Next hour';

  @override
  String get schedReschedule => 'Reschedule';

  @override
  String get schedMoveFlex => 'Move to flexible';

  @override
  String get schedMoved => 'Schedule updated';

  @override
  String get schedBack => 'Back to my schedule';

  @override
  String get schedQuickCreate => 'New task';

  @override
  String get schedQuickCreateTitle => 'Quick create task';

  @override
  String get schedLoadFailed => 'Failed to load schedule.';

  @override
  String get schedModeTimeline => 'Timeline';

  @override
  String get schedModeWeek => 'Week';

  @override
  String get schedModeBoard => 'Board';

  @override
  String get schedHideWaiting => 'Ready only';

  @override
  String get schedShowCompleted => 'Show completed';

  @override
  String get schedFlexDockTitle => 'Flexible This Week';

  @override
  String get schedEmptyTitle => 'No scheduled tasks';

  @override
  String get schedEmptySubtitle => 'Create a task to populate your timeline.';

  @override
  String get schedLockTooltip => 'Lock time';

  @override
  String get schedUnlockTooltip => 'Locked (tap to unlock)';

  @override
  String schedDeliverablePrefix(String text) {
    return 'Deliverable: $text';
  }

  @override
  String get schedUpstreamCancelled => 'Dependency cancelled';

  @override
  String schedWaitingDepsNamed(String names, int done, int total) {
    return 'Waiting on $names ($done/$total)';
  }

  @override
  String schedWaitingDepsCount(int done, int total) {
    return 'Waiting ($done/$total)';
  }

  @override
  String schedDepsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deps',
      one: '1 dep',
    );
    return '$_temp0';
  }

  @override
  String schedFactSemanticChanged(String label) {
    return '$label - definition changed';
  }

  @override
  String schedFactUpdated(String label) {
    return '$label - updated';
  }

  @override
  String schedMissingSlotsBadge(String labels) {
    return 'Missing: $labels';
  }

  @override
  String get schedAccept => 'Accept';

  @override
  String get schedComplete => 'Done';

  @override
  String get schedAckCancel => 'Acknowledge';

  @override
  String get qcTargetWorkspace => 'Workspace';

  @override
  String get qcAssignee => 'Assignee';

  @override
  String get qcTitleLabel => 'Title';

  @override
  String get qcTitleHint => 'e.g., Check projector / Review API logs';

  @override
  String get qcTitleEmpty => 'Enter a task title.';

  @override
  String qcTitleTooLong(int max) {
    return 'Title limit: up to $max characters.';
  }

  @override
  String get qcStepsLabel => 'Steps (up to 3 lines, optional)';

  @override
  String get qcStepsTooLong => 'Up to 3 steps, max 25 characters each.';

  @override
  String get qcDeliverableLabel => 'Deliverable (optional)';

  @override
  String get qcDeliverableTooLong =>
      'Deliverable must be 500 characters or fewer.';

  @override
  String get qcLockTitle => 'Lock time';

  @override
  String get qcLockSubtitle => 'Prevents automatic shifts during rescheduling.';

  @override
  String get qcCreateBtn => 'Create task';

  @override
  String get inboxLoadFailed => 'Failed to load inbox.';

  @override
  String get inboxEmptyTitle => 'Inbox is clear';

  @override
  String get inboxEmptySubtitle =>
      'All confirmations and collaboration requests are handled.';

  @override
  String inboxSectionNeg(int count) {
    return 'Negotiations & declines ($count)';
  }

  @override
  String inboxSectionCancelled(int count) {
    return 'Cancellations ($count)';
  }

  @override
  String inboxSectionConflicts(int count) {
    return 'Conflicts & rebalancing ($count)';
  }

  @override
  String inboxSectionConfirm(int count) {
    return 'Pending confirmation ($count)';
  }

  @override
  String inboxSectionSlots(int count) {
    return 'Missing info requests ($count)';
  }

  @override
  String get inboxUpstreamCancelledHint =>
      'An upstream dependency was cancelled. Acknowledge to clear or inspect details.';

  @override
  String get inboxTaskCancelledHint =>
      'This task was cancelled. Acknowledge to remove it.';

  @override
  String get inboxConflictReview => 'Review & reschedule';

  @override
  String get inboxDecline => 'Decline';

  @override
  String get inboxDetails => 'Details';

  @override
  String get inboxAcceptHandoff => 'Accept handoff';

  @override
  String get inboxConfirmChanges => 'Confirm changes';

  @override
  String inboxAssigneeLine(String scope, String name) {
    return '$scope · Assignee: $name';
  }

  @override
  String get inboxRebalanceFallbackTask => 'Linked task';

  @override
  String get inboxRebalanceOriginalTask => 'Original task';

  @override
  String get inboxRebalanceCrossTeamTitle => 'Cross-team request';

  @override
  String inboxRebalanceApprovalTitle(String task, String time) {
    return '$task -> move to $time';
  }

  @override
  String get inboxRebalanceApprove => 'Approve new time';

  @override
  String get inboxRebalanceReject => 'Reject defer';

  @override
  String inboxRebalanceRequestDesc(String task, String time, String slack) {
    return 'Suggest deferring \"$task\" to $time ($slack)';
  }

  @override
  String get inboxRebalanceWithdraw => 'Withdraw proposal';

  @override
  String get inboxRebalanceDefer => 'Defer task';

  @override
  String get inboxRebalanceHandoff => 'Handoff';

  @override
  String get inboxRebalanceDecline => 'Cannot adjust';

  @override
  String get inboxSlotOpenDetail => 'Open task';

  @override
  String inboxSlotHint(String label) {
    return 'Enter $label';
  }

  @override
  String get inboxDeclinePendingBadge => 'Declined - reassign';

  @override
  String get inboxProposalBadge => 'Proposal';

  @override
  String inboxFromLine(String scope, String name) {
    return '$scope · from $name';
  }

  @override
  String get inboxNegUpdated => 'Negotiation updated.';

  @override
  String negChipAssignee(String name) {
    return 'Suggested assignee: $name';
  }

  @override
  String negChipLeaderAssignee(String name) {
    return 'Proposed owner: $name';
  }

  @override
  String negChipTime(String time) {
    return 'Proposed time: $time';
  }

  @override
  String negChipDuration(int count) {
    return 'Duration: $count min';
  }

  @override
  String negChipDeliverable(String text) {
    return 'Deliverable: $text';
  }

  @override
  String negChipStep(int index, String text) {
    return 'Step $index: $text';
  }

  @override
  String get negSetUnassigned => 'Move to unassigned';

  @override
  String get negImpactHardConflict => 'Conflicts with a locked item';

  @override
  String negImpactCascade(String titles) {
    return 'Shifts downstream ($titles)';
  }

  @override
  String get negImpactCascadeGeneric => 'dependent schedule';

  @override
  String get negReplyHint => 'Reply note (optional)';

  @override
  String get negAccept => 'Accept proposal';

  @override
  String get negKeepOriginal => 'Keep original';

  @override
  String get negConfirmReassign => 'Reassign';

  @override
  String get negCancelTask => 'Cancel task';

  @override
  String get negStatusOpen => 'Open';

  @override
  String get negStatusAccepted => 'Accepted';

  @override
  String get negStatusCountered => 'Countered';

  @override
  String get negStatusRejected => 'Rejected';

  @override
  String get negStatusWithdrawn => 'Withdrawn';

  @override
  String get rippleProposalHardConflict =>
      'Proposed time conflicts with a locked item.';

  @override
  String get rippleHardConflict => 'Conflicts with a locked item. Cannot save.';

  @override
  String rippleProposalCascade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Proposed time shifts $count downstream tasks.',
      one: 'Proposed time shifts 1 downstream task.',
    );
    return '$_temp0';
  }

  @override
  String rippleCascade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Shifts $count downstream tasks.',
      one: 'Shifts 1 downstream task.',
    );
    return '$_temp0';
  }

  @override
  String get rippleProposalClear =>
      'Proposed time has room and shifts no downstream tasks.';

  @override
  String get rippleClear => 'No downstream tasks affected.';

  @override
  String get declineQuickReason1 => 'High-priority schedule conflict this week';

  @override
  String get declineQuickReason2 =>
      'Need to confirm upstream dependencies first';

  @override
  String get declineQuickReason3 =>
      'Too many concurrent tasks; suggest defer or reassign';

  @override
  String get factAddBtn => 'New fact';

  @override
  String get factLoadFailed => 'Failed to load project facts.';

  @override
  String get factSearchHint => 'Search label, value, or description...';

  @override
  String get factEmptyTitle => 'No project facts yet';

  @override
  String get factEmptySearchTitle => 'No matching facts';

  @override
  String get factEmptySubtitle =>
      'Store changing venues, quotas, or budgets here so linked tasks stay aligned.';

  @override
  String get factEmptySearchSubtitle => 'Try another search term.';

  @override
  String factRefCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refs',
      one: '1 ref',
    );
    return '$_temp0';
  }

  @override
  String get factUpdateBtn => 'Update value / definition';

  @override
  String get factCreateTitle => 'New project fact';

  @override
  String factUpdateTitle(String label) {
    return 'Update \"$label\"';
  }

  @override
  String get factScopeLabel => 'Workspace';

  @override
  String get factLabelField => 'Label';

  @override
  String get factLabelHint => 'e.g., Venue / Budget cap';

  @override
  String get factValueField => 'Value';

  @override
  String get factValueHint => 'e.g., Room 3F Auditorium';

  @override
  String get factDefField => 'Definition';

  @override
  String get factDefHint => 'e.g., Includes projector and 60 seats';

  @override
  String get factSaveEntryBtn => 'Save fact';

  @override
  String get factSaveUpdateBtn => 'Save update';

  @override
  String get factModeValueOnly => 'Value only';

  @override
  String get factModeSemantic => 'Definition (flag review)';

  @override
  String get factSemanticWarn =>
      'Updating the definition flags linked tasks for review.';

  @override
  String get factErrLabel => 'Label is required (max 40 chars).';

  @override
  String get factErrValue => 'Value is required (max 4000 chars).';

  @override
  String get factErrDef => 'Definition must be 240 chars or fewer.';

  @override
  String get factErrDefRequired => 'Definition is required (max 240 chars).';

  @override
  String get notifLoadFailed => 'Failed to load notifications.';

  @override
  String get notifFilterAll => 'All';

  @override
  String get notifFilterUnread => 'Unread';

  @override
  String get notifFilterSchedule => 'Schedule';

  @override
  String get notifFilterSystem => 'System';

  @override
  String get notifMarkAllRead => 'Mark all read';

  @override
  String get notifMarking => 'Updating...';

  @override
  String get notifEmptyUnread => 'No unread notifications';

  @override
  String get notifEmptyCategory => 'No notifications in this category';

  @override
  String get notifEmptySubtitle =>
      'Task updates, negotiations, and system notices appear here.';

  @override
  String notifLoadMore(int shown, int total) {
    return 'Load more ($shown/$total)';
  }

  @override
  String get notifKeySender => 'Sender';

  @override
  String get notifKeyActor => 'Actor';

  @override
  String get notifKeySource => 'Source';

  @override
  String get notifKeyTriggerKind => 'Type';

  @override
  String get notifKeyScopeId => 'Workspace';

  @override
  String get notifKeyDueAt => 'Start time';

  @override
  String get notifKeyLabel => 'Fact';

  @override
  String get notifKeyTaskTitle => 'Task';

  @override
  String get notifKeyReason => 'Reason';

  @override
  String get notifSourceDueSoon => 'Scheduled reminder';

  @override
  String get notifSourceScheduler => 'Scheduler';

  @override
  String get notifSourceAdmin => 'Admin';

  @override
  String get notifSourceSystem => 'System';

  @override
  String get notifTriggerDueSoon => 'Due soon';

  @override
  String get notifTriggerBeforeStart => 'Starting soon';

  @override
  String get notifDefaultTitle => 'OnCue reminder';

  @override
  String get searchFailed => 'Search failed. Try again.';

  @override
  String get searchHint => 'Search tasks, facts, members, or commands...';

  @override
  String get searchIncludeArchive => 'Archive';

  @override
  String get searchSectionTasks => 'Tasks';

  @override
  String get searchSectionFacts => 'Project facts';

  @override
  String get searchSectionMembers => 'Members';

  @override
  String get searchSectionCommands => 'Quick commands';

  @override
  String get searchNoResults => 'No matching tasks, facts, or commands.';

  @override
  String get searchGroupQuick => 'Quick actions';

  @override
  String get searchGroupViews => 'Views';

  @override
  String get searchGroupNav => 'Navigation';

  @override
  String get searchGroupWorkspaces => 'Workspaces';

  @override
  String get searchCmdCreateTitle => 'Create task';

  @override
  String get searchCmdCreateSub => 'New schedule card';

  @override
  String get searchCmdTimelineTitle => 'Switch to Timeline';

  @override
  String get searchCmdTimelineSub =>
      'Daily schedule with current-time indicator';

  @override
  String get searchCmdWeekTitle => 'Switch to 7-day Week view';

  @override
  String get searchCmdWeekSub => 'Weekly time grid';

  @override
  String get searchCmdBoardTitle => 'Switch to Status Board';

  @override
  String get searchCmdBoardSub => 'Group by Pending, Waiting, and Ready';

  @override
  String get searchCmdInboxTitle => 'Open Inbox';

  @override
  String get searchCmdInboxSub => 'Negotiations, conflicts, and confirmations';

  @override
  String get searchCmdFactsTitle => 'Open Project Facts';

  @override
  String get searchCmdFactsSub => 'Manage shared facts and definitions';

  @override
  String get searchCmdNotifsTitle => 'Open Notification Center';

  @override
  String get searchCmdNotifsSub => 'History and system notices';

  @override
  String get searchCmdWorkspacesTitle => 'Workspaces & members';

  @override
  String get searchCmdWorkspacesSub =>
      'Create workspaces, invite or manage members';

  @override
  String get searchCmdSettingsTitle => 'Open Settings';

  @override
  String get searchCmdSettingsSub => 'Account, working hours, theme, and sync';

  @override
  String searchCmdEnterWorkspace(String name) {
    return 'Workspace: $name';
  }

  @override
  String get searchCmdEnterWorkspaceSub => 'Filter schedule by this workspace';

  @override
  String get settingsBillingTitle => 'Plans & billing';

  @override
  String get settingsBillingReadOnlyTitle => 'Plans & quota';

  @override
  String settingsBillingSubCheckout(String tier) {
    return 'Current plan: $tier · Quotas, upgrades, and orders';
  }

  @override
  String settingsBillingSubReadOnly(String tier) {
    return 'Current plan: $tier · View quotas and plan details';
  }

  @override
  String get planTierFree => 'Free';

  @override
  String get planTierPro => 'Pro';

  @override
  String get planTierUnlimited => 'Team';

  @override
  String get settingsWorkspacesTitle => 'Workspaces & members';

  @override
  String get settingsWorkspacesSub =>
      'Manage personal and team workspaces, invites, and roles';

  @override
  String get settingsCurrentServerTitle => 'Connected server';

  @override
  String get settingsNotConfigured => 'Not configured';

  @override
  String get settingsManageServersBtn => 'Manage / switch servers';

  @override
  String get settingsSignOutThis => 'Sign out';

  @override
  String get settingsSignOutAll => 'Sign out all';

  @override
  String get settingsSignOutAllTitle => 'Sign out all devices?';

  @override
  String get settingsSignOutAllMessage =>
      'This signs out your account on every device. Each device will need to sign in again.';

  @override
  String get settingsSignOutAllConfirm => 'Sign out all';

  @override
  String get settingsAccountCardTitle => 'Account & schedule preferences';

  @override
  String get settingsProfileDisplayName => 'Display name';

  @override
  String get settingsProfileUsername => 'Username';

  @override
  String get settingsProfileEmailOptional => 'Email (optional)';

  @override
  String get settingsProfileEmailHint => 'Leave empty to unlink';

  @override
  String get settingsProfileSaveBtn => 'Save profile';

  @override
  String get settingsProfileSaved => 'Profile saved.';

  @override
  String get settingsProfileNameErr => 'Display name must be 1-40 characters.';

  @override
  String get settingsProfileUsernameErr => 'Username must be 1-32 characters.';

  @override
  String get settingsPwHeader => 'Change password';

  @override
  String get settingsPwCurrent => 'Current password';

  @override
  String get settingsPwNew => 'New password (6+ chars)';

  @override
  String get settingsPwConfirm => 'Confirm new password';

  @override
  String get settingsPwRevokeOthers => 'Sign out other devices after change';

  @override
  String get settingsPwSubmitBtn => 'Update password';

  @override
  String get settingsPwCurrentReq => 'Enter your current password.';

  @override
  String get settingsPwNewMin => 'New password must be at least 6 characters.';

  @override
  String get settingsPwMismatch => 'New passwords do not match.';

  @override
  String get settingsPwUpdated => 'Password updated.';

  @override
  String settingsPwUpdatedRevoked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Password updated and $count other sessions signed out.',
      one: 'Password updated and 1 other session signed out.',
    );
    return '$_temp0';
  }

  @override
  String get settingsWorkHoursTitle => 'Working hours & quiet time';

  @override
  String get settingsPresetStandard => 'Standard (09:00-18:00)';

  @override
  String get settingsPresetDev => 'Dev (10:00-20:00)';

  @override
  String get settingsPresetCustom => 'Custom';

  @override
  String settingsWorkStart(String time) {
    return 'Start $time';
  }

  @override
  String settingsWorkEnd(String time) {
    return 'End $time';
  }

  @override
  String get settingsQuietTitle => 'Quiet hours';

  @override
  String get settingsQuietSubOn => 'Suppress alerts during quiet hours.';

  @override
  String get settingsQuietSubOff =>
      'Alerts follow working hours and default rules.';

  @override
  String settingsQuietStart(String time) {
    return 'Quiet from $time';
  }

  @override
  String settingsQuietEnd(String time) {
    return 'Quiet to $time';
  }

  @override
  String get settingsCooldownLabel => 'Schedule change cooldown';

  @override
  String get settingsCooldownNone => 'None (0 min)';

  @override
  String get settingsCooldown60 => '60 min (1 hour)';

  @override
  String get settingsCooldown120 => '120 min (2 hours)';

  @override
  String get settingsCooldown240 => '240 min (4 hours)';

  @override
  String get settingsCooldown480 => '480 min (8 hours)';

  @override
  String settingsCooldownOther(int count) {
    return '$count min';
  }

  @override
  String get settingsTimezoneLabel => 'Default timezone';

  @override
  String get settingsPrefsSaveBtn => 'Save preferences';

  @override
  String get settingsPrefsSaved => 'Preferences saved.';

  @override
  String get settingsWorkEndErr => 'End time must be after start time.';

  @override
  String get settingsAppearanceTitle => 'Appearance & reminders';

  @override
  String get settingsDueSoonSaved => 'Reminder lead time saved and synced.';

  @override
  String get settingsDueSoonLabel => 'Due-soon reminder';

  @override
  String get settingsDueSoonOff => 'Off';

  @override
  String get settingsDueSoon15 => '15 minutes before';

  @override
  String get settingsDueSoon30 => '30 minutes before';

  @override
  String get settingsDueSoon60 => '1 hour before';

  @override
  String get settingsDueSoon120 => '2 hours before';

  @override
  String get settingsDueSoon240 => '4 hours before';

  @override
  String get settingsSuppressFgTitle => 'Silence popups in foreground';

  @override
  String get settingsSuppressFgSub =>
      'Show badge updates only while the window is active.';

  @override
  String get settingsSyncTitle => 'Push & background sync';

  @override
  String get settingsSyncRateLimitedFallback =>
      'Live connection limit reached. Close extra tabs or devices and retry.';

  @override
  String get settingsSyncReconnectNow => 'Reconnect now';

  @override
  String settingsSyncLastCatchup(String time) {
    return 'Last unread sync: $time';
  }

  @override
  String get settingsSyncAutoCatchup =>
      'Unread notifications sync automatically when returning online.';

  @override
  String get settingsSyncNowBtn => 'Sync unread now';

  @override
  String get settingsSyncing => 'Syncing...';

  @override
  String settingsSyncCaughtUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced $count unread notifications.',
      one: 'Synced 1 unread notification.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncNoNew =>
      'All unread notifications are already synced.';

  @override
  String get settingsTestNotifBtn => 'Send test notification';

  @override
  String get settingsSending => 'Sending...';

  @override
  String get settingsTestNotifSent =>
      'Test notification sent. Check OS permissions or Focus mode if hidden.';

  @override
  String get settingsTestNotifFailed =>
      'Could not send notification. Check system notification permissions.';

  @override
  String get settingsIosBgNote =>
      'Background mode: uses scheduled reminders and periodic refresh without persistent sockets.';

  @override
  String get settingsPushEnabled =>
      'Remote push notifications are enabled on this server.';

  @override
  String get settingsPushLocal =>
      'Delivery: live sync and scheduled local reminders.';

  @override
  String get settingsTrayMinimizeTitle => 'Minimize to tray on close';

  @override
  String get settingsTrayMinimizeSub =>
      'Keep live sync and reminders running in the system tray.';

  @override
  String get settingsTrayAutostartTitle => 'Launch at startup';

  @override
  String get settingsAndroidFgTitle => 'Live sync service';

  @override
  String get settingsAndroidFgSub =>
      'Keep a persistent status notification for real-time reminders.';

  @override
  String get settingsAndroidPeriodicTitle => 'Periodic unread sync';

  @override
  String get settingsAndroidPeriodicSub =>
      'Check missed notifications periodically in the background.';

  @override
  String get settingsAndroidBatteryOn => 'Battery exemption on';

  @override
  String get settingsAndroidBatteryOff => 'Ignore battery opt.';

  @override
  String get settingsAndroidAutostart => 'Autostart';

  @override
  String get settingsAndroidExactOn => 'Exact alarms allowed';

  @override
  String get settingsAndroidExactOff => 'Allow exact alarms';

  @override
  String get settingsAndroidNotifSettings => 'Notification settings';

  @override
  String get settingsSessionsTitle => 'Active sessions';

  @override
  String get settingsSessionsSignOutOthers => 'Sign out others';

  @override
  String get settingsSessionsSignOutOthersTitle => 'Sign out other devices?';

  @override
  String get settingsSessionsSignOutOthersMsg =>
      'Sign out all sessions except this device? Other devices will need to sign in again.';

  @override
  String get settingsSessionsSignOutOthersConfirm => 'Sign out others';

  @override
  String settingsSessionsRevokedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signed out $count other sessions.',
      one: 'Signed out 1 other session.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSessionsOffline => 'Sessions unavailable offline.';

  @override
  String get settingsSessionsEmpty => 'No active sessions.';

  @override
  String get settingsSessionCurrentTitle => 'This device';

  @override
  String get settingsSessionOtherTitle => 'Other device';

  @override
  String get settingsSessionCurrentBadge => 'Current';

  @override
  String settingsSessionMeta(String created, String expires) {
    return 'Signed in $created · Expires $expires';
  }

  @override
  String settingsSessionIdLine(String id) {
    return 'Session ID: $id';
  }

  @override
  String get settingsSessionRevokeTitle => 'Sign out device?';

  @override
  String get settingsSessionRevokeMsg => 'Force sign-out for this session?';

  @override
  String get settingsSessionRevokeConfirm => 'Sign out';

  @override
  String get settingsSessionRevokeBtn => 'Revoke';

  @override
  String get wsRoleOwner => 'Owner';

  @override
  String get wsRoleAdmin => 'Admin';

  @override
  String get wsRoleMember => 'Member';

  @override
  String get wsShadowBadge => 'Placeholder';

  @override
  String get wsCreateTeamTitle => 'New team workspace';

  @override
  String get wsCreateNameHint => 'e.g., Product engineering';

  @override
  String wsCreatedToast(String name) {
    return 'Created workspace \"$name\".';
  }

  @override
  String get wsJoinBtn => 'Join with invite';

  @override
  String get wsCreateBtn => 'New workspace';

  @override
  String get wsJoinedToast => 'Joined workspace.';

  @override
  String wsJoinedClaimedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Joined workspace and claimed $count tasks.',
      one: 'Joined workspace and claimed 1 task.',
    );
    return '$_temp0';
  }

  @override
  String get wsEditTitle => 'Edit workspace';

  @override
  String get wsUpdatedToast => 'Workspace updated.';

  @override
  String get wsNameLabel => 'Workspace name';

  @override
  String get wsNameEmpty => 'Enter a workspace name.';

  @override
  String get wsAccentLabel => 'Accent color';

  @override
  String get wsJoinDialogTitle => 'Join workspace with invite';

  @override
  String get wsInviteCodeLabel => 'Invite code';

  @override
  String get wsInviteCodeHint => 'Paste a code shared by a teammate';

  @override
  String get wsLookupBtn => 'Look up';

  @override
  String get wsLookingUp => 'Checking...';

  @override
  String wsInviterLine(String name) {
    return 'Invited by $name';
  }

  @override
  String wsShadowTakeover(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return 'Claims placeholder \"$name\" ($_temp0)';
  }

  @override
  String get wsConfirmJoinBtn => 'Join';

  @override
  String get wsLoadFailed => 'Failed to load workspaces.';

  @override
  String get wsEmptyTitle => 'No workspaces';

  @override
  String get wsEmptySubtitle =>
      'Create a team workspace or join one with an invite code.';

  @override
  String get wsPersonalOnlyMe => 'Private';

  @override
  String get wsPersonalDesc =>
      'Your private space for personal schedules. Create or join a team workspace to collaborate.';

  @override
  String wsGovernanceSummary(String role, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'Role: $role · $_temp0';
  }

  @override
  String get wsInvitesTitle => 'Invites & members';

  @override
  String get wsCreateInviteBtn => 'Create invite';

  @override
  String wsInviteExpires(String time) {
    return 'Expires $time';
  }

  @override
  String get wsInviteCopied => 'Invite code copied.';

  @override
  String get wsUserSearchLabel => 'Search registered users';

  @override
  String wsAddedMember(String name) {
    return 'Added \"$name\".';
  }

  @override
  String wsAddedMemberClaimed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added \"$name\" and linked $count tasks.',
      one: 'Added \"$name\" and linked 1 task.',
    );
    return '$_temp0';
  }

  @override
  String get wsAlreadyInScope => 'Joined';

  @override
  String get wsMembersListTitle => 'Members';

  @override
  String get wsMembersEmpty => 'No members yet.';

  @override
  String get wsRoleMenuTooltip => 'Change role';

  @override
  String get wsSetAdmin => 'Set as Admin';

  @override
  String get wsSetMember => 'Set as Member';

  @override
  String wsRoleUpdated(String name, String role) {
    return 'Set \"$name\" to $role.';
  }

  @override
  String get wsRemoveMemberTitle => 'Remove member';

  @override
  String wsRemoveMemberMsg(String name, String scope) {
    return 'Remove \"$name\" from \"$scope\"? Their open tasks become unassigned.';
  }

  @override
  String get wsRemoveMemberConfirm => 'Remove';

  @override
  String wsRemovedMember(String name) {
    return 'Removed \"$name\".';
  }

  @override
  String wsRemovedMemberUnassigned(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed \"$name\"; $count tasks unassigned.',
      one: 'Removed \"$name\"; 1 task unassigned.',
    );
    return '$_temp0';
  }

  @override
  String get wsLeaveBtn => 'Leave workspace';

  @override
  String get wsLeaveTitle => 'Leave workspace';

  @override
  String wsLeaveMsg(String name) {
    return 'Leave \"$name\"? You will stop receiving its tasks and notifications.';
  }

  @override
  String get wsLeaveConfirm => 'Leave';

  @override
  String wsLeftToast(String name) {
    return 'Left workspace \"$name\".';
  }

  @override
  String get taskDetailTitle => 'Task details';

  @override
  String get taskCopyLinkTooltip => 'Copy task link';

  @override
  String get taskLinkCopied => 'Task link copied.';

  @override
  String get taskSaveChangesBtn => 'Save changes';

  @override
  String get taskSavedToast => 'Task saved.';

  @override
  String get taskLoadFailed => 'Failed to load task details.';

  @override
  String get taskDiscardTitle => 'Discard unsaved changes?';

  @override
  String get taskDiscardMsg => 'Unsaved changes will be lost.';

  @override
  String get taskDiscardConfirm => 'Discard';

  @override
  String get taskDiscardCancel => 'Keep editing';

  @override
  String taskExternalUpdateBanner(int version) {
    return 'Task updated remotely (v$version). Reload to see the latest version.';
  }

  @override
  String taskCompletedToast(String title) {
    return 'Completed \"$title\"';
  }

  @override
  String get taskUndoBtn => 'Undo';

  @override
  String taskLockedToast(String title) {
    return 'Locked \"$title\".';
  }

  @override
  String taskUnlockedToast(String title) {
    return 'Set \"$title\" to negotiable.';
  }

  @override
  String taskAcceptedToast(String title) {
    return 'Accepted \"$title\".';
  }

  @override
  String taskDeclinedToast(String title) {
    return 'Declined \"$title\" and notified sender.';
  }

  @override
  String taskAckCancelToast(String title) {
    return 'Acknowledged cancellation for \"$title\".';
  }

  @override
  String get taskActionComplete => 'Mark done';

  @override
  String get taskActionUndoComplete => 'Reopen';

  @override
  String get taskActionNegotiate => 'Propose Change';

  @override
  String get taskActionCannotDecline => 'Cannot decline';

  @override
  String get taskDeclineBlockedDefault =>
      'Direct decline is disabled by workspace permissions.';

  @override
  String get taskActionReschedule => 'Request reschedule';

  @override
  String get taskRescheduleHint => 'Explain the conflict or requested delay...';

  @override
  String get taskActionRelay => 'Complete & relay';

  @override
  String get taskActionCancel => 'Cancel task';

  @override
  String get taskCancelTitle => 'Cancel this task?';

  @override
  String get taskCancelMsg =>
      'The assignee will be notified and the task will leave active schedules.';

  @override
  String get taskCancelConfirm => 'Cancel task';

  @override
  String get taskCancelKeep => 'Keep task';

  @override
  String taskDeclineTitle(String title) {
    return 'Decline \"$title\"';
  }

  @override
  String get taskDeclineReasonLabel =>
      'Reason (optional; returns task to sender)';

  @override
  String get taskDeclineConfirm => 'Decline';

  @override
  String get taskRelayTitle => 'Complete & relay next step';

  @override
  String get taskRelayAssigneeLabel => 'Relay to';

  @override
  String get taskRelayNextTitleLabel => 'Follow-up task title';

  @override
  String get taskRelayTitleEmpty => 'Enter a follow-up task title.';

  @override
  String get taskRelayConfirm => 'Complete & relay';

  @override
  String get taskStepsSection => 'Steps (up to 3)';

  @override
  String taskStepLabel(int index) {
    return 'Step $index';
  }

  @override
  String get taskStepHint => 'Add a step...';

  @override
  String get taskStepAddTooltip => 'Add step';

  @override
  String get taskStepTooLong => 'Each step must be 25 characters or fewer.';

  @override
  String taskTitleInvalid(int max) {
    return 'Title is required and must be up to $max characters.';
  }

  @override
  String get taskPendingDiffTitle =>
      'Substantive changes - review before confirming';

  @override
  String get taskScheduleSection => 'Schedule & ripple preview';

  @override
  String taskDepsSection(int count) {
    return 'Dependencies ($count)';
  }

  @override
  String get taskDepsAddBtn => 'Add dependency';

  @override
  String get taskDepsEmpty => 'No dependencies.';

  @override
  String taskDepsFallback(String id) {
    return 'Dependency ($id)';
  }

  @override
  String get taskDepsDialogTitle => 'Add dependency';

  @override
  String get taskDepsDialogEmpty => 'No other tasks in this workspace.';

  @override
  String get taskHandoffSection => 'Assignee & handoff';

  @override
  String get taskHandoffSelect => 'Select member';

  @override
  String taskHandoffRadar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active tasks',
      one: '1 active task',
    );
    return '$_temp0';
  }

  @override
  String taskHandoffRadarSlot(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active tasks',
      one: '1 active task',
    );
    return '$_temp0 · Next slot $time';
  }

  @override
  String get taskHandoffSelected => 'Target member selected.';

  @override
  String get taskHandoffConfirm => 'Handoff';

  @override
  String get taskMissingSlotsTitle => 'Missing info';

  @override
  String get taskSlotRequested => 'Requested from sender';

  @override
  String get taskSlotMissing => 'Missing';

  @override
  String get taskSlotRequestBtn => 'Request info';

  @override
  String get taskSlotFillBtn => 'Fill';

  @override
  String taskSlotFillTitle(String label) {
    return 'Fill: $label';
  }

  @override
  String taskSlotFillHint(String label) {
    return 'Enter $label...';
  }

  @override
  String get taskSlotSaveAsFact => 'Also save as a project fact';

  @override
  String get taskLinkedFactsTitle => 'Linked project facts';

  @override
  String get taskFactAckBtn => 'Acknowledge';

  @override
  String taskNegSectionTitle(int count) {
    return 'Negotiations & declines ($count)';
  }

  @override
  String get taskNegCancelMsg =>
      'The task will be marked cancelled and removed from active schedules.';

  @override
  String get taskNegKindDecline => 'Decline';

  @override
  String get taskNegKindProposal => 'Proposal';

  @override
  String taskNegRawMessage(String text) {
    return 'Original note: $text';
  }

  @override
  String taskNegLeaderReply(String text) {
    return 'Reply: $text';
  }

  @override
  String get taskNegDialogTitle => 'Propose Change';

  @override
  String get taskNegPresetsLabel => 'Quick presets';

  @override
  String get taskNegStanceLabel => 'Request type';

  @override
  String get taskNegStanceTime => 'Time / duration';

  @override
  String get taskNegStanceDeliverable => 'Deliverable';

  @override
  String get taskNegStanceReassign => 'Reassign';

  @override
  String get taskNegStanceCancel => 'Cancel task';

  @override
  String get taskNegRawLabel => 'Details';

  @override
  String get taskNegRawHint =>
      'Describe the conflict, preferred time, or requested change...';

  @override
  String get taskNegSummaryLabel => 'Summary for sender (optional)';

  @override
  String get taskNegPickTime => 'Pick proposed time';

  @override
  String get taskNegDeliverableLabel => 'Proposed deliverable';

  @override
  String get taskNegAssigneeLabel => 'Suggest reassign to (optional)';

  @override
  String get taskNegErrEmpty => 'Enter negotiation details or a summary.';

  @override
  String get taskNegErrRawLen => 'Details must be 800 characters or fewer.';

  @override
  String get taskNegErrSummaryLen => 'Summary must be 240 characters or fewer.';

  @override
  String get taskNegSentToast => 'Proposal sent.';

  @override
  String get taskNegSubmitBtn => 'Propose Change';

  @override
  String taskAttSectionTitle(int count, int max) {
    return 'Attachments ($count/$max)';
  }

  @override
  String taskAttLimitHint(String size) {
    return 'Max $size per file';
  }

  @override
  String taskAttLimitHintWithStorage(String size, String used, String total) {
    return 'Max $size per file · Used $used / $total';
  }

  @override
  String get taskAttUploadBtn => 'Upload';

  @override
  String get taskAttUploading => 'Uploading...';

  @override
  String get taskAttLimitReached => 'Limit reached';

  @override
  String get taskAttLoadFailed => 'Failed to load attachments. Retry.';

  @override
  String get taskAttEmpty => 'No attachments.';

  @override
  String get taskAttDeleteTitle => 'Delete attachment?';

  @override
  String taskAttDeleteMsg(String name) {
    return '\"$name\" cannot be recovered after deletion.';
  }

  @override
  String taskAttMaxCountToast(int max) {
    return 'Max $max attachments per task. Remove one first.';
  }

  @override
  String get taskAttEmptyFileToast => 'Selected file is empty.';

  @override
  String taskAttUploadedToast(String name) {
    return 'Uploaded \"$name\".';
  }

  @override
  String taskAttSavedToast(String name) {
    return 'Saved \"$name\".';
  }

  @override
  String get taskAttSaveTooltip => 'Save to device';

  @override
  String get taskAttPreviewTooltip => 'Preview image';

  @override
  String taskAttPlanFileLimitDetail(String size) {
    return 'File exceeds your plan limit (max $size). Compress the file or upgrade.';
  }

  @override
  String taskAttPlanStorageLimitDetail(String size) {
    return 'Not enough storage ($size limit). Remove old attachments or upgrade.';
  }

  @override
  String get taskHistoryTitle => 'Source & activity log';

  @override
  String get taskHistoryManual => 'Created manually';

  @override
  String get auditCreate => 'Created';

  @override
  String get auditPatch => 'Edited';

  @override
  String get auditAccept => 'Accepted';

  @override
  String get auditDecline => 'Declined';

  @override
  String get auditRequestReschedule => 'Requested reschedule';

  @override
  String get auditComplete => 'Completed';

  @override
  String get auditUndoComplete => 'Reopened';

  @override
  String get auditHandoff => 'Handed off';

  @override
  String get auditCompleteAndRelay => 'Completed & relayed';

  @override
  String get auditToggleRigidity => 'Toggled lock';

  @override
  String get auditCancel => 'Cancelled';

  @override
  String get auditAckCancel => 'Acknowledged cancellation';

  @override
  String get auditUnassignRemoved => 'Unassigned (member removed)';

  @override
  String get auditFillSlot => 'Filled missing info';

  @override
  String get auditRequestSlotFill => 'Requested info';

  @override
  String get auditNegSubmitted => 'Proposal submitted';

  @override
  String get auditNegAccept => 'Proposal accepted';

  @override
  String get auditNegCounter => 'Counter-proposed';

  @override
  String get auditNegReject => 'Kept original';

  @override
  String get auditNegReassign => 'Reassigned';

  @override
  String get auditNegRelease => 'Moved to unassigned';

  @override
  String get auditNegCancel => 'Cancelled via negotiation';

  @override
  String get auditAttAdded => 'Uploaded attachment';

  @override
  String get auditAttRemoved => 'Deleted attachment';

  @override
  String get billingDisabledTitle => 'Billing disabled';

  @override
  String get billingDisabledSubtitle =>
      'This OnCue server does not enable billing. All standard features are available.';

  @override
  String get billingRefreshTooltip => 'Refresh status';

  @override
  String get billingLoadFailed => 'Failed to load billing details.';

  @override
  String get billingReadOnlyTitle => 'Plan & quota details';

  @override
  String get billingReadOnlyBody =>
      'This client shows your current plan and quotas only. Manage plans or invoices in your browser under Settings > Plans & billing.';

  @override
  String billingReadOnlyServer(String url) {
    return 'Server: $url';
  }

  @override
  String billingPendingNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pending orders. Complete or wait for expiry before starting a new one (max 5).',
      one: '1 pending order. Complete or wait for expiry before starting a new one (max 5).',
    );
    return '$_temp0';
  }

  @override
  String get billingCycleMonthly => 'Monthly';

  @override
  String get billingCycleYearly => 'Yearly';

  @override
  String get billingPerMonth => 'mo';

  @override
  String get billingPerYear => 'yr';

  @override
  String get billingSandboxTag => ' (Sandbox)';

  @override
  String get billingCurrencyUnavailable => 'Not available in this currency';

  @override
  String get billingCurrentPlanBadge => 'Current';

  @override
  String get billingCurrentActive => 'Active';

  @override
  String get billingDefaultPlan => 'Default plan';

  @override
  String get billingOrdering => 'Creating order...';

  @override
  String get billingNoChannelBtn => 'Online payment unavailable';

  @override
  String get billingDowngradeBlockedBtn => 'Higher tier active';

  @override
  String get billingDowngradeBlockedNote =>
      'Cannot downgrade directly while a higher-tier plan is active.';

  @override
  String get billingRenewBtn => 'Renew';

  @override
  String get billingSubscribeBtn => 'Upgrade';

  @override
  String get billingNoChannelToast =>
      'No payment channel supports this currency. Contact an admin.';

  @override
  String get billingUpdatedToast => 'Plan or payment status updated.';

  @override
  String get billingOrderPaidMsg => 'Payment confirmed. Plan is active.';

  @override
  String billingOrderStatusMsg(String status) {
    return 'Order status: $status';
  }

  @override
  String get billingOrderCheckFailed =>
      'Failed to check order status. Try again.';

  @override
  String billingCheckoutPaidTitle(String plan) {
    return 'Paid · $plan';
  }

  @override
  String billingCheckoutTitle(String status, String plan, String amount) {
    return '$status · $plan ($amount)';
  }

  @override
  String billingCheckoutOrderLine(String orderId, String status) {
    return 'Order $orderId · $status';
  }

  @override
  String get billingQrHint => 'Scan to pay. Status updates automatically.';

  @override
  String get billingChecking => 'Checking...';

  @override
  String get billingRefreshPayment => 'Refresh status';

  @override
  String get billingRefreshAfterPaid => 'Paid? Refresh status';

  @override
  String get billingOpenCheckout => 'Open checkout';

  @override
  String get billingCopyCode => 'Copy payment link';

  @override
  String get billingCopiedCode => 'Payment link copied.';

  @override
  String get billingQrExpiredOverlay => 'QR code expired\nStart a new order';

  @override
  String get billingQrExpired => 'Order QR code expired';

  @override
  String billingQrRemaining(String time) {
    return 'Expires in $time';
  }

  @override
  String get billingSubActive => 'Active';

  @override
  String get billingSubPastDue => 'Grace period';

  @override
  String get billingSubExpired => 'Expired (Free)';

  @override
  String get billingSubTrialing => 'Trial';

  @override
  String get billingSubCanceled => 'Canceled';

  @override
  String billingValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String billingContact(String email) {
    return 'Billing contact: $email';
  }

  @override
  String get billingQuotaAi => 'Daily AI calls';

  @override
  String get billingQuotaMembers => 'Max workspace members';

  @override
  String get billingQuotaFile => 'Max file size';

  @override
  String get billingQuotaStorage => 'Storage used';

  @override
  String billingQuotaMembersVal(int count) {
    return '$count';
  }

  @override
  String billingOrderHistory(int count) {
    return 'Orders ($count)';
  }

  @override
  String billingRefundedAmount(String amount) {
    return 'Refunded $amount';
  }

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusPaid => 'Paid';

  @override
  String get orderStatusFailed => 'Failed';

  @override
  String get orderStatusExpired => 'Expired';

  @override
  String get orderStatusRefunded => 'Refunded';

  @override
  String get orderStatusCanceled => 'Canceled';

  @override
  String get trayOpen => 'Open OnCue';

  @override
  String trayUnread(int count) {
    return 'Unread ($count)';
  }

  @override
  String get traySchedule => 'My Schedule';

  @override
  String get trayInbox => 'Inbox';

  @override
  String get traySettings => 'Settings';

  @override
  String get trayQuit => 'Quit OnCue';

  @override
  String trayTooltipUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'OnCue · $count unread notifications',
      one: 'OnCue · 1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String get trayTooltipConnected => 'OnCue · Live';

  @override
  String get trayTooltipConnecting => 'OnCue · Connecting';

  @override
  String get trayTooltipReconnecting => 'OnCue · Reconnecting';

  @override
  String get trayTooltipRateLimited => 'OnCue · Limit reached';

  @override
  String get trayTooltipOffline => 'OnCue · Offline';

  @override
  String reminderDueBody(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Starts at $time ($minutes min reminder)',
      one: 'Starts at $time (1 min reminder)',
    );
    return '$_temp0';
  }

  @override
  String get reminderDueChannelName => 'Schedule reminders';

  @override
  String get reminderDueChannelDesc =>
      'Local reminders before scheduled tasks start.';

  @override
  String get reminderLiveChannelName => 'Live notifications';

  @override
  String get reminderLiveChannelDesc =>
      'Task updates, billing, and system notifications.';

  @override
  String get reminderTestTitle => 'OnCue test notification';

  @override
  String get reminderTestBody =>
      'Notifications are working. Task and collaboration alerts arrive here.';

  @override
  String get androidSyncForegroundText => 'Syncing schedule reminders';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
