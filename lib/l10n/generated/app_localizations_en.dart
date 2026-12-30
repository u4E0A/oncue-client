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
    return 'Invite to \"$scopeName\" (from $inviter). Confirm joining after sign-in.';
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
      other: '$count pending tasks',
      one: '1 pending task',
    );
    return 'Invite to \"$scopeName\" (from $inviter, $_temp0). Confirm joining after sign-in.';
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
  String get dateBackToThisWeek => 'Back to this week';

  @override
  String get dateRelativeLastWeek => 'Last week';

  @override
  String get dateRelativeNextWeek => 'Next week';

  @override
  String dateWeeksAgo(int count) {
    return '$count weeks ago';
  }

  @override
  String dateWeeksAhead(int count) {
    return 'In $count weeks';
  }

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
  String get schedMoreMembers => 'More assignees';

  @override
  String get schedAwaitingPeer => 'Waiting for confirmation';

  @override
  String get schedUnclaimed => 'Unclaimed';

  @override
  String schedHandoffPending(String name) {
    return 'Handoff to $name pending';
  }

  @override
  String get schedSlotRequested => 'Requested';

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

  @override
  String get desktopPrefs => 'Schedule preferences';

  @override
  String get desktopAI => 'AI service';

  @override
  String get desktopDeveloper => 'Developer';

  @override
  String get desktopAccount => 'Account & security';

  @override
  String get desktopDevice => 'Device & sync';

  @override
  String desktopRound(Object count) {
    return 'Round $count';
  }

  @override
  String get desktopRebalancePrivacy =>
      'Only free/busy slots are shared; details stay private.';

  @override
  String desktopFeedback(Object reason) {
    return 'Feedback: $reason';
  }

  @override
  String get desktopRebalancePending =>
      'Proposal sent. Waiting for the requesting team...';

  @override
  String get desktopReason => 'Reason (optional)';

  @override
  String desktopAssignedBy(Object name) {
    return 'Assigned by $name';
  }

  @override
  String desktopHandoffFrom(Object name) {
    return 'Handed off by $name';
  }

  @override
  String get desktopCategoryRead => 'Mark tab read';

  @override
  String desktopUnread(Object count) {
    return '$count unread';
  }

  @override
  String get desktopSecurity => 'Security';

  @override
  String get desktopCategorySchedule => 'Schedule';

  @override
  String get desktopCategorySystem => 'System';

  @override
  String get desktopOpenTask => 'Open task';

  @override
  String get desktopOpenInbox => 'Open Inbox';

  @override
  String get desktopOpenFacts => 'View Project Facts';

  @override
  String get desktopOpenAccount => 'Account & security';

  @override
  String desktopLocked(Object fields) {
    return 'Manually locked: $fields';
  }

  @override
  String get desktopUnlock => 'Unlock';

  @override
  String get desktopQuickTime => 'Quick:';

  @override
  String get desktopPlusHour => 'Push +1h';

  @override
  String get desktopVerified => 'Email verified';

  @override
  String get desktopUnverified => 'Email unverified';

  @override
  String get desktopProfile => 'Profile & account';

  @override
  String desktopJoinLogin(Object scope) {
    return 'Sign in to review \"$scope\"';
  }

  @override
  String get desktopJoinRegister => 'Create account & bind invite';

  @override
  String get desktopVerifyNote =>
      'Email verification is required after signing up.';

  @override
  String get notifKindDueSoonWorker => 'Reminder';

  @override
  String get notifKindDueSoon => 'Starting soon';

  @override
  String get notifKindTaskDueSoon => 'Starting soon';

  @override
  String get notifKindTaskCreated => 'Task created';

  @override
  String get notifKindTaskAssigned => 'Task assigned';

  @override
  String get notifKindTaskAccepted => 'Task accepted';

  @override
  String get notifKindTaskDeclined => 'Task declined';

  @override
  String get notifKindTaskCompleted => 'Task completed';

  @override
  String get notifKindTaskCancelled => 'Task cancelled';

  @override
  String get notifKindTaskUnlocked => 'Task unlocked';

  @override
  String get notifKindTaskSlotRequested => 'Info requested';

  @override
  String get notifKindTaskNegotiationSubmitted => 'Change proposed';

  @override
  String get notifKindTaskNegotiationResolved => 'Proposal resolved';

  @override
  String get notifKindFactDefinitionChanged => 'Fact definition updated';

  @override
  String get notifKindRebalanceRequested => 'Schedule rebalance';

  @override
  String get notifKindRebalanceResolved => 'Rebalance resolved';

  @override
  String get notifKindPlatformNotice => 'System notice';

  @override
  String get notifKindTaskNegotiation => 'Negotiation update';

  @override
  String get notifKindRebalance => 'Schedule rebalance';

  @override
  String get notifKindFactUpdated => 'Project facts updated';

  @override
  String get notifKindSlotRequest => 'Info requested';

  @override
  String get notifKindAnnouncement => 'Announcement';

  @override
  String get wsActiveBadge => 'Active';

  @override
  String wsAliases(Object aliases) {
    return 'Aliases: $aliases';
  }

  @override
  String get wsJoinNew => 'Add as new member';

  @override
  String wsTakeOver(Object name) {
    return 'Replace unclaimed \"$name\"';
  }

  @override
  String get desktopOnce => 'Save this now. It will only be shown once.';

  @override
  String get desktopEmpty => 'No records yet';

  @override
  String get desktopLoadError => 'Could not load settings';

  @override
  String get desktopModel => 'Default model';

  @override
  String get desktopPlanningModel => 'Planning model';

  @override
  String get desktopNegotiationModel => 'Negotiation model';

  @override
  String get desktopKey => 'API key';

  @override
  String desktopConnected(Object latency, Object model) {
    return 'Connected to $model in $latency ms';
  }

  @override
  String get desktopResetConfirm =>
      'Remove the personal connection and restore the server default?';

  @override
  String get desktopInactive => 'Inactive';

  @override
  String get desktopActive => 'Active';

  @override
  String get desktopRevoke =>
      'Revoke this token? Clients using it will lose access.';

  @override
  String get desktopRemoveHook => 'Remove this webhook subscription?';

  @override
  String get desktopReplayConfirm =>
      'Resend this event to the subscribed endpoint?';

  @override
  String get desktopAIQuota => 'AI & quota';

  @override
  String get desktopPlan => 'Plans & billing';

  @override
  String get desktopGovHeading => 'Member permissions';

  @override
  String get desktopGovReadonlyHint => 'Only owners and admins can edit';

  @override
  String get desktopGovModeLabel => 'Collaboration structure';

  @override
  String get desktopGovModeFlat => 'Flat team';

  @override
  String get desktopGovModeHierarchical => 'Hierarchical';

  @override
  String get desktopGovDeclineLabel =>
      'Allow members to decline tasks assigned by leads';

  @override
  String get desktopGovDeclineHint =>
      'When off, members must use Propose Change instead of declining directly.';

  @override
  String get desktopGovAssignLabel =>
      'Allow members to assign or hand off tasks to others';

  @override
  String get desktopGovAssignHint =>
      'When off, only owners and admins can assign tasks to other members.';

  @override
  String get desktopGovCancelLabel =>
      'Allow members to cancel tasks created by leads';

  @override
  String get desktopGovCancelHint =>
      'When off, only the creator or admins can cancel; assignees can propose cancelling.';

  @override
  String get desktopMembersShadowNamePlaceholder => 'New member name';

  @override
  String get desktopMembersShadowAliasPlaceholder =>
      'Aliases (comma-separated, optional)';

  @override
  String get desktopMembersAddShadowBtn => 'Add unclaimed';

  @override
  String get desktopMembersShadowAdded => 'Unclaimed member added.';

  @override
  String get desktopLinksHeading => 'Cross-workspace visibility';

  @override
  String get desktopLinksTierShared => 'Full schedule details';

  @override
  String get desktopLinksTierScoped => 'Free/busy only (hidden details)';

  @override
  String get desktopLinksTierFederated => 'Key milestones only';

  @override
  String get desktopLinksTargetLabel => 'To workspace';

  @override
  String get desktopLinksTargetPlaceholder => 'Choose workspace...';

  @override
  String get desktopLinksVisibilityAria => 'Visibility tier';

  @override
  String get desktopLinksSaveRule => 'Save rule';

  @override
  String get desktopLinksSaved => 'Sharing rule updated.';

  @override
  String get desktopLinksBridgesHeading => 'External collaboration links';

  @override
  String get desktopLinksBridgePlaceholder =>
      'e.g. Design agency - final handoff';

  @override
  String get desktopLinksCreateBridge => 'Create token';

  @override
  String desktopLinksBridgeSecretFmt(Object id, Object token) {
    return 'Bridge ID: $id | Token: $token';
  }

  @override
  String get desktopAiBadgeByok => 'Ready · Custom';

  @override
  String get desktopAiBadgeManaged => 'Ready · Server';

  @override
  String get desktopAiBadgeNotConfiguredServer => 'Server not configured';

  @override
  String get desktopAiBadgeReady => 'Ready';

  @override
  String get desktopAiBadgeUnconfigured => 'Not configured';

  @override
  String get desktopAiBadgeCustom => 'Custom endpoint';

  @override
  String get desktopAiSubtitle =>
      'Model requests run through the server; keys stay encrypted on the backend.';

  @override
  String get desktopAiConnectionMode => 'Connection';

  @override
  String get desktopAiServerDefault => 'Server default';

  @override
  String get desktopAiByokTitle => 'Custom model endpoint';

  @override
  String get desktopAiByokDesc =>
      'Use your own provider key. Clearing it restores the server default.';

  @override
  String get desktopAiUrlLabel => 'AI API base URL';

  @override
  String get desktopAiApiKeyPlaceholderSaved =>
      'Saved (enter a new key to replace)';

  @override
  String get desktopAiTestBtn => 'Test connection';

  @override
  String get desktopAiSaveBtn => 'Save config';

  @override
  String get desktopAiSaved => 'Custom model config saved.';

  @override
  String get desktopAiTestFailed => 'Connection test failed.';

  @override
  String get desktopAiResetDefault => 'Use server default';

  @override
  String get desktopAiResetDone =>
      'Cleared custom config. Using server default.';

  @override
  String get desktopAiQuotaHeading => 'Today\'s AI usage';

  @override
  String desktopAiQuotaUsed(Object limit, Object used) {
    return '$used / $limit used';
  }

  @override
  String desktopAiQuotaRemaining(Object remaining) {
    return '$remaining left';
  }

  @override
  String get desktopAiCurrentPlan => 'Current plan';

  @override
  String get desktopAiQuickAddHint =>
      'Use Quick add for deterministic scheduling without AI.';

  @override
  String get desktopDevTokensHeading =>
      'Personal access & bot tokens (PAT / Bot)';

  @override
  String get desktopDevTokenTypePat => 'Personal PAT';

  @override
  String get desktopDevTokenTypeBot => 'Webhook / IM Bot';

  @override
  String get desktopDevTokenNamePlaceholder => 'Label, e.g. CLI or sync script';

  @override
  String get desktopDevExpiryNever => 'Never';

  @override
  String desktopDevExpiryDays(Object days) {
    return '$days days';
  }

  @override
  String get desktopDevIssueBtn => 'Create token';

  @override
  String get desktopDevBotScopeLabel =>
      'Workspaces (required for Bot; Personal Space excluded):';

  @override
  String get desktopDevPatScopeLabel =>
      'Limit workspaces (leave empty for all your workspaces):';

  @override
  String desktopDevShowPerms(Object count) {
    return 'Permissions ($count)';
  }

  @override
  String get desktopDevNoTeamScopes =>
      'No team workspaces yet. Create one first.';

  @override
  String get desktopDevTokenCopyLabel => 'access token';

  @override
  String desktopDevScopesPrefix(Object names) {
    return 'Workspaces: $names';
  }

  @override
  String desktopDevExpiresPrefix(Object date) {
    return 'Expires: $date';
  }

  @override
  String get desktopDevNeverExpires => 'No expiry';

  @override
  String desktopDevLastUsedPrefix(Object date) {
    return 'Last used: $date';
  }

  @override
  String get desktopDevRevoked => 'Revoked';

  @override
  String get desktopDevRevokeBtn => 'Revoke';

  @override
  String get desktopDevRevokeConfirm => 'Revoke';

  @override
  String get desktopDevWebhooksHeading => 'Outbound webhooks (HMAC-SHA256)';

  @override
  String get desktopDevWebhookUrlLabel => 'Webhook URL';

  @override
  String get desktopDevWebhookAdd => 'Add webhook';

  @override
  String get desktopDevWebhookSecretLabel => 'webhook signing secret';

  @override
  String get desktopDevShowLogs => 'Deliveries';

  @override
  String get desktopDevLogsEmpty => 'No deliveries yet.';

  @override
  String desktopDevAttemptCount(Object count) {
    return '$count attempts';
  }

  @override
  String get desktopDevReplay => 'Replay';

  @override
  String get desktopDevReplayed => 'Queued for replay.';

  @override
  String get desktopDevIcsHeading => 'Calendar feed (.ics)';

  @override
  String get desktopDevIcsDesc =>
      'Subscribe from Apple Calendar, Outlook, or Google Calendar using a dedicated feed token.';

  @override
  String get desktopDevIcsPrivacyFull => 'With titles';

  @override
  String get desktopDevIcsPrivacyBusy => 'Busy only';

  @override
  String get desktopDevIcsTokenName => 'Calendar feed (ICS)';

  @override
  String get desktopDevIcsLinkLabel => 'calendar feed link';

  @override
  String get desktopDevIcsGenerate => 'Generate feed link';

  @override
  String get desktopDevMcpHeading => 'MCP client setup';

  @override
  String get desktopDevMcpStdio => 'Local Stdio';

  @override
  String get desktopDevMcpHttp => 'Remote HTTP';

  @override
  String get desktopDevMcpDesc =>
      'Read and update tasks via MCP. Replace the placeholder with a PAT above.';

  @override
  String get desktopDevMcpTokenPlaceholder => '<paste your PAT here>';

  @override
  String get desktopDevMcpCopyStdio => 'Copy Stdio JSON';

  @override
  String get desktopDevMcpCopyHttp => 'Copy HTTP JSON';

  @override
  String get desktopOrderId => 'Order ID';

  @override
  String get desktopOrderPlan => 'Plan';

  @override
  String get desktopOrderAmount => 'Amount';

  @override
  String get desktopOrderStatus => 'Status';

  @override
  String get desktopOrderCreated => 'Created';

  @override
  String get devGrantScheduleRead => 'Read schedule';

  @override
  String get devGrantTasksRead => 'Read tasks';

  @override
  String get devGrantTasksWrite => 'Edit tasks';

  @override
  String get devGrantTasksAct => 'Task actions';

  @override
  String get devGrantFactsRead => 'Read facts';

  @override
  String get devGrantFactsWrite => 'Edit facts';

  @override
  String get devGrantIngestRun => 'Run AI parsing';

  @override
  String get devGrantRadarRead => 'Read availability';

  @override
  String get devGrantRebalanceAct => 'Rebalance';

  @override
  String get devGrantWebhooksManage => 'Manage webhooks';

  @override
  String get desktopFetchModels => 'Fetch models';

  @override
  String get desktopWebhookEvents => 'Subscribe to all events';

  @override
  String get desktopShowKey => 'Show key';

  @override
  String get desktopRevokeInvite => 'Create an invitation';

  @override
  String get ingestTitle => 'AI batch import';

  @override
  String get ingestTasks => 'Tasks';

  @override
  String get ingestFacts => 'Project facts';

  @override
  String get ingestDone => 'Import complete';

  @override
  String get ingestFailed =>
      'Could not finish. Check the input or try again later.';

  @override
  String get ingestInvalidFile => 'File is empty or exceeds the upload limit';

  @override
  String get ingestDeps => 'Prerequisites';

  @override
  String get ingestMissing => 'Missing details';

  @override
  String get ingestDiscard => 'Discard this import?';

  @override
  String get ingestDiscardHint =>
      'This cancels the run and discards uncommitted drafts.';

  @override
  String get ingestStage => 'Review batch import';

  @override
  String get ingestReview => 'Review drafts';

  @override
  String get ingestWorking => 'Preparing tasks and project facts...';

  @override
  String get ingestMode => 'Mode';

  @override
  String get ingestAuto => 'Automatic';

  @override
  String get ingestParse => 'Meeting notes';

  @override
  String get ingestPlan => 'Plan tasks';

  @override
  String get ingestSpeaker => 'Perspective';

  @override
  String get ingestSelf => 'My own notes';

  @override
  String get ingestToMe => 'Sent to me';

  @override
  String get ingestFromMe => 'Sent by me';

  @override
  String get ingestGroup => 'Group chat';

  @override
  String get ingestRecipient => 'Recipient';

  @override
  String get ingestHint =>
      'Paste a conversation, meeting notes or a task list. Review before importing.';

  @override
  String get ingestTooLong => 'Split the text into smaller batches.';

  @override
  String get ingestUpload => 'Add files';

  @override
  String get ingestPrivacy =>
      'Your server parses files. Generating drafts sends the text to the configured AI model.';

  @override
  String get ingestCheck => 'Check import status';

  @override
  String get ingestCommit => 'Confirm import';

  @override
  String get ingestGenerate => 'Generate drafts';

  @override
  String get ingestObsolete => 'Possibly outdated notes';

  @override
  String get ingestConflicts => 'Planning conflicts';

  @override
  String get ingestSource => 'Source excerpts';

  @override
  String get ingestAdd => 'Add a task';

  @override
  String get ingestTiming => 'Schedule';

  @override
  String get admConsole => 'Admin console';

  @override
  String get admExpired => 'Your admin session expired. Verify again.';

  @override
  String get admBack => 'Back to workspace';

  @override
  String get admFailed => 'Request failed. Refresh and try again.';

  @override
  String get admSaved => 'Saved';

  @override
  String get admProcessed => 'Processed';

  @override
  String get admRequired => 'Required';

  @override
  String get admInteger => 'Enter a whole number';

  @override
  String get admRefresh => 'Refresh';

  @override
  String get admAll => 'All';

  @override
  String get admName => 'Name';

  @override
  String get admEnabled => 'Enabled';

  @override
  String get admDisable => 'Disable';

  @override
  String get admStatus => 'Status';

  @override
  String get admPrev => 'Previous';

  @override
  String get admNext => 'Next';

  @override
  String get admRevoke => 'Revoke';

  @override
  String get admReset => 'Reset password';

  @override
  String get admVerified => 'Verified email';

  @override
  String get admDisabled => 'Disabled';

  @override
  String get admActive => 'Active';

  @override
  String get admUnverified => 'Unverified email';

  @override
  String get admAction => 'Action';

  @override
  String get admTime => 'Time';

  @override
  String get admTier => 'Plan tier';

  @override
  String get admUser => 'User';

  @override
  String get admActor => 'Actor';

  @override
  String get admSavedSecret =>
      'Configured. Leave empty to keep the current value.';

  @override
  String get admOverview => 'Overview';

  @override
  String get admSite => 'Site settings';

  @override
  String get admUsers => 'Users';

  @override
  String get admAuth => 'Registration & security';

  @override
  String get admAI => 'AI models';

  @override
  String get admPrompts => 'Prompts';

  @override
  String get admMail => 'Mail delivery';

  @override
  String get admAudit => 'Audit log';

  @override
  String get admVerifyHint =>
      'Enter your account password to verify administrator access.';

  @override
  String get admPassword => 'Current password';

  @override
  String get admVerify => 'Verify and continue';

  @override
  String get admLock => 'End admin session';

  @override
  String get admTest => 'Test';

  @override
  String get admEnvironment => 'Environment';

  @override
  String get admForget => 'Clear the stored credentials?';

  @override
  String get admBroadcastConfirm => 'Send this notification to all users?';

  @override
  String get admReady => 'Configured';

  @override
  String get admNotSet => 'Not configured';

  @override
  String get admChangeUser => 'Change permissions or status for this user?';

  @override
  String get admPasswordNew => 'New password (6 characters or more)';

  @override
  String get admSignOutAll => 'Sign out all devices for this user';

  @override
  String get admEmpty => 'No records';

  @override
  String get admBackup => 'Download database backup';

  @override
  String get admExternalBackup => 'Use your database backup tools.';

  @override
  String get admRollback => 'Restore this version';

  @override
  String get admVariables => 'Available variables';

  @override
  String get admDefault => 'Built-in default';

  @override
  String get admTotalUsers => 'Total users';

  @override
  String get admTotalScopes => 'Workspaces';

  @override
  String get admTotalTasks => 'Total tasks';

  @override
  String get admSessions => 'Active sessions';

  @override
  String get admActiveUsers => 'Active users';

  @override
  String get admAdminSessions => 'Admin sessions';

  @override
  String get admPending => 'Pending notifications';

  @override
  String get admAttachments => 'Attachments';

  @override
  String get admStorage => 'Attachment storage';

  @override
  String get admInstance => 'Instance status';

  @override
  String get admRecent => 'Recent activity';

  @override
  String get admOpen => 'Open registration';

  @override
  String get admInvite => 'Invite only';

  @override
  String get admClosed => 'Closed';

  @override
  String get admBackupHint =>
      'This backup contains every user\'s data. Save it in a secure location.';

  @override
  String get admBrand => 'Site name';

  @override
  String get admSubtitle => 'Subtitle';

  @override
  String get admUrl => 'Public base URL';

  @override
  String get admZone => 'Default timezone';

  @override
  String get admLocale => 'Default language';

  @override
  String get admIcp => 'ICP registration';

  @override
  String get admIcpLink => 'ICP URL';

  @override
  String get admFooter => 'Footer';

  @override
  String get admBanner => 'Announcement banner';

  @override
  String get admNotify => 'Notify all users as well';

  @override
  String get admRegistration => 'Registration mode';

  @override
  String get admVerifyMail => 'Require verified email';

  @override
  String get admSmtp => 'SMTP host';

  @override
  String get admPort => 'Port';

  @override
  String get admLogin => 'Username';

  @override
  String get admSmtpPassword => 'SMTP password';

  @override
  String get admSender => 'From address';

  @override
  String get admTls => 'Use TLS';

  @override
  String get admClearMail => 'Clear stored SMTP password';

  @override
  String get admKey => 'API key';

  @override
  String get admClearKey => 'Clear stored API key';

  @override
  String get admByok => 'Allow personal model connections';

  @override
  String get admDailyFree => 'Free daily AI quota';

  @override
  String get admDailyPro => 'Pro daily AI quota';

  @override
  String get admTestRecipient => 'Test recipient';

  @override
  String get admSendTest => 'Send test email';

  @override
  String get admBroadcast => 'Broadcast notification';

  @override
  String get admTitle => 'Title';

  @override
  String get admCategory => 'Category';

  @override
  String get admContent => 'Content';

  @override
  String get admChangeNote => 'Change note';

  @override
  String get admHistory => 'Version history';

  @override
  String get admCurrency => 'Currency';

  @override
  String get admClear => 'Clear';

  @override
  String get admStorageLimit => 'Storage limit (bytes)';

  @override
  String get admChannels => 'Payment channels';

  @override
  String get admPlans => 'Plans';

  @override
  String get admCurrencies => 'Currencies & rules';

  @override
  String get admOrders => 'Orders';

  @override
  String get admSubscriptions => 'Subscriptions';

  @override
  String get admPaid => 'Paid';

  @override
  String get admPendingOrder => 'Pending';

  @override
  String get admCallbacks => 'Recent payment events';

  @override
  String get admEnv => 'Environment';

  @override
  String get admSandbox => 'Sandbox';

  @override
  String get admLive => 'Production';

  @override
  String get admExpire => 'Order timeout (minutes)';

  @override
  String get admGrace => 'Grace period (days)';

  @override
  String get admContact => 'Contact email';

  @override
  String get admInvoice => 'Invoice note';

  @override
  String get admEnforce => 'Enforce quotas';

  @override
  String get admSymbol => 'Currency symbol';

  @override
  String get admPrecision => 'Decimal places';

  @override
  String get admPriceHint =>
      'Enter non-negative prices with the correct number of decimal places for each currency. Leave limits blank for unlimited.';

  @override
  String get admPlanId => 'Plan ID';

  @override
  String get admDescription => 'Description';

  @override
  String get admFeatures => 'Features (one per line)';

  @override
  String get admGateway => 'Gateway price IDs (one key=value per line)';

  @override
  String get admSort => 'Display order';

  @override
  String get admDefaultFree => 'Default free plan';

  @override
  String get admGrant => 'Adjust subscription';

  @override
  String get admIssue => 'Grant';

  @override
  String get admDays => 'Duration (days)';

  @override
  String get admExtensions => 'Extensions';

  @override
  String get admLocal => 'Local storage';

  @override
  String get admDatabase => 'Database size';

  @override
  String get admConfigure => 'Configure';

  @override
  String get admUpdate => 'Updates available';

  @override
  String get ingestReading => 'Reading context';

  @override
  String get ingestPlanning => 'Planning tasks';

  @override
  String get ingestChecking => 'Checking conflicts';

  @override
  String get ingestExtracting => 'Extracting tasks';

  @override
  String get ingestNoModel =>
      'No AI model is available. Configure one in Settings or use Quick create.';

  @override
  String get assignHelp => 'Assignment suggestions';

  @override
  String get draftSuggestions => 'AI suggestions';

  @override
  String get assignRetry => 'Could not load suggestions. Retry';

  @override
  String get assignLoad => 'Active tasks';

  @override
  String get assignSlots => 'Free slots';

  @override
  String get assignTemplates => 'Task drafts';

  @override
  String get draftEmpty => 'No suggestions available';

  @override
  String get negParse => 'Parse message';

  @override
  String get negParsed => 'Review the suggested changes before sending.';

  @override
  String get negStale => 'The draft changed. Parse the new message again.';

  @override
  String get negMoreFields => 'Deliverable, steps and assignee';

  @override
  String get weekMoveHint => 'Drag to move. Drag the bottom edge to resize.';

  @override
  String get weekTouchHint => 'Touch and hold a task to move it.';

  @override
  String get weekGrip => 'Resize task';

  @override
  String get batchNext => 'Next available slots';

  @override
  String get batchTomorrow => 'From tomorrow';

  @override
  String get batchUpdated => 'Updated';

  @override
  String get batchSkipped => 'Skipped';

  @override
  String get navFocusInput => 'Focus the schedule composer';

  @override
  String get navCycleTasks => 'Next / previous task';

  @override
  String get navOpenTask => 'Open focused task';

  @override
  String get navToggleLock => 'Lock or unlock the task time';

  @override
  String get keepSource => 'Save original text with task';

  @override
  String get rippleNegotiable => 'Other flexible tasks overlap this time.';

  @override
  String get taskAttReadError =>
      'Could not read the selected file. Choose it again.';

  @override
  String get upgradeTitle => 'Server upgrade required';

  @override
  String upgradeBody(Object version) {
    return 'This OnCue client requires server version 0.4.0 or newer. Connected server reports $version.';
  }

  @override
  String get upgradeRefreshBtn => 'Check again';

  @override
  String get upgradeSwitchServerBtn => 'Switch server';

  @override
  String get errBotSelfApprovalDenied =>
      'A Bot token cannot approve or resume its own draft. Confirm it from a signed-in user session.';

  @override
  String get errCoordinationUnavailable =>
      'Realtime coordination service is unavailable. Please retry shortly.';

  @override
  String get errPasswordConfirmationRequired =>
      'Enter your current password to confirm this action.';

  @override
  String get errPersonalScopeImmutable =>
      'Personal Space is private and cannot be modified or shared.';

  @override
  String get errQuoteExpired =>
      'This quote has expired. Request a fresh quote before paying.';

  @override
  String get errQuoteMismatch =>
      'Pricing changed since this quote. Review the updated quote before paying.';

  @override
  String get errQuotaDecreaseAckRequired =>
      'Confirm that you understand the quota reduction before proceeding.';

  @override
  String get errExternalSubscriptionActive =>
      'An active external recurring subscription exists. Cancel or wait until it expires before switching.';

  @override
  String get privacyHeading => 'Outside-organization privacy';

  @override
  String get privacyHint =>
      'Applies to directory search, independent workspaces, and joining organizations. Inside an organization, admins assign members from the roster.';

  @override
  String get privacySearchLabel => 'Search visibility';

  @override
  String get privacySearchPublic => 'Public directory';

  @override
  String get privacySearchExact => 'Exact username only';

  @override
  String get privacySearchShared => 'Shared workspace members only';

  @override
  String get privacySearchHidden => 'Hidden from search';

  @override
  String get privacyDirectAddLabel => 'Direct add policy';

  @override
  String get privacyDirectAddAnyone => 'Allow direct add';

  @override
  String get privacyDirectAddShared => 'Allow from shared workspaces';

  @override
  String get privacyDirectAddConfirm => 'Always require confirmation';

  @override
  String get privacyDirectAddSelfOnly => 'Invite link or self-join only';

  @override
  String get wsPendingInvitesTitle => 'Pending invitations';

  @override
  String wsInvitePendingToast(Object name) {
    return 'Invitation sent to $name. Waiting for confirmation.';
  }

  @override
  String get wsInviteRevokedToast => 'Invitation revoked.';

  @override
  String get wsInviteStatusPending => 'Pending';

  @override
  String get wsOrgManagedBadge => 'Organization workspace';

  @override
  String inboxSectionInvites(Object count) {
    return 'Invitations ($count)';
  }

  @override
  String inboxSectionPendingRuns(Object count) {
    return 'Pending drafts ($count)';
  }

  @override
  String get inboxAcceptBtn => 'Accept';

  @override
  String get inboxDeclineBtn => 'Decline';

  @override
  String inboxInviteScopeTitle(Object scope) {
    return 'Join workspace \"$scope\"';
  }

  @override
  String inboxInviteOrgTitle(Object org) {
    return 'Join organization \"$org\"';
  }

  @override
  String inboxInviteFrom(Object name) {
    return 'Invited by $name';
  }

  @override
  String get inboxRunBotBadge => 'Personal Bot draft';

  @override
  String get inboxRunAiBadge => 'AI draft';

  @override
  String get inboxRunReviewBtn => 'Review';

  @override
  String get inboxRunCancelBtn => 'Discard';

  @override
  String get navOrganizations => 'Organizations';

  @override
  String get orgTitle => 'Organizations';

  @override
  String get orgCreateBtn => 'New organization';

  @override
  String get orgNameLabel => 'Organization name';

  @override
  String get orgSlugLabel => 'Slug (optional)';

  @override
  String get orgEmptyTitle => 'No organizations yet';

  @override
  String get orgEmptySubtitle =>
      'Create an organization to manage members, workspaces, seats, and Bot grants together.';

  @override
  String get orgTabOverview => 'Overview';

  @override
  String get orgTabMembers => 'Members';

  @override
  String get orgTabScopes => 'Workspaces';

  @override
  String get orgTabBots => 'Org Bots';

  @override
  String get orgTabAudit => 'Audit log';

  @override
  String get orgArchivedBadge => 'Archived';

  @override
  String get orgRoleOwner => 'Owner';

  @override
  String get orgRoleAdmin => 'Admin';

  @override
  String get orgRoleMember => 'Member';

  @override
  String get orgSeatsLabel => 'Seats';

  @override
  String get orgWorkspacesCountLabel => 'Workspaces';

  @override
  String get orgStorageLabel => 'Storage';

  @override
  String get orgAiUsageLabel => 'AI usage today';

  @override
  String get orgRenameBtn => 'Rename';

  @override
  String get orgTransferOwnerBtn => 'Transfer ownership';

  @override
  String get orgArchiveBtn => 'Archive organization';

  @override
  String get orgArchiveConfirmMsg =>
      'Archiving stops new writes and detaches billing changes. Enter your password to confirm.';

  @override
  String get orgTransferOwnerMsg =>
      'Select a member to become the new Owner and confirm with your password.';

  @override
  String get orgPasswordDialogTitle => 'Confirm with password';

  @override
  String get orgPasswordLabel => 'Current password';

  @override
  String get orgInviteUsernameLabel => 'Username';

  @override
  String get orgInviteBtn => 'Invite';

  @override
  String get orgCreateScopeBtn => 'New workspace';

  @override
  String get orgExplicitJoinBtn => 'Join workspace';

  @override
  String get orgExplicitJoinHint =>
      'Org admins do not read workspace tasks by default. Joining records both organization and workspace audit logs.';

  @override
  String get orgAssignMemberBtn => 'Assign member';

  @override
  String get orgTransfersHeading => 'Adopt / Detach requests';

  @override
  String get orgAdoptBtn => 'Request adoption';

  @override
  String get orgDetachBtn => 'Request detach';

  @override
  String get orgAdoptScopeIdLabel => 'Workspace ID';

  @override
  String get orgAdoptSelectScopeLabel => 'Select workspace';

  @override
  String get orgNoAdoptableScopes =>
      'No independent workspaces you own are available to adopt.';

  @override
  String orgMemberSummary(String role, int scopes, int members) {
    return '$role · $scopes workspaces · $members members';
  }

  @override
  String get orgAdoptTransferFiles =>
      'Transfer existing attachments to organization';

  @override
  String get orgApproveBtn => 'Approve';

  @override
  String get orgRejectBtn => 'Reject';

  @override
  String get orgCancelBtn => 'Cancel';

  @override
  String get orgNoAudit => 'No audit events yet.';

  @override
  String get orgNoBots => 'No organization Bots yet.';

  @override
  String get orgLeaveBtn => 'Leave organization';

  @override
  String get attOwnerOrg => 'Organization';

  @override
  String get attOwnerUser => 'Personal';

  @override
  String get attTransferBtn => 'Transfer ownership';

  @override
  String get attTransferTitle => 'Transfer attachment ownership';

  @override
  String get attTransferDone => 'Attachment ownership transferred.';

  @override
  String get botKindLabel => 'Bot kind';

  @override
  String get botKindPersonal => 'Personal Bot';

  @override
  String get botKindWorkspace => 'Workspace Bot';

  @override
  String get botKindOrganization => 'Organization Bot';

  @override
  String get botAllowDirectWrite => 'Allow direct writes without confirmation';

  @override
  String get botAllowDirectWriteHint =>
      'When off, drafts from this Personal Bot wait in your Inbox for approval.';

  @override
  String get botSelectOrgLabel => 'Organization';

  @override
  String get botGrantsHeading => 'Workspace grants';

  @override
  String get botAddGrantBtn => 'Add grant';

  @override
  String get botPauseBtn => 'Pause';

  @override
  String get botResumeBtn => 'Resume';

  @override
  String get botAuditBtn => 'Audit log';

  @override
  String get botAuditTitle => 'Bot audit log';

  @override
  String get botAuditEmpty => 'No audit entries yet.';

  @override
  String get billingSubjectPersonal => 'Personal';

  @override
  String get billingSubjectLabel => 'Billing account';

  @override
  String get billingFreeHostedTitle => 'Hosted free mode';

  @override
  String get billingFreeHostedBody =>
      'This instance tracks usage quotas without paid subscription management.';

  @override
  String get billingCheckoutPausedTitle => 'New purchases paused';

  @override
  String get billingCheckoutPausedBody =>
      'You can review plans and order history, while checkout is temporarily disabled.';

  @override
  String get billingOrgSeatsLabel => 'Organization seats';

  @override
  String get billingQuoteTitle => 'Confirm subscription quote';

  @override
  String get billingQuoteStandard => 'Standard price';

  @override
  String get billingQuoteCredit => 'Unused credit applied';

  @override
  String get billingQuotePayable => 'Net payable';

  @override
  String get billingQuoteCurrentEnd => 'Current period end';

  @override
  String get billingQuoteProjectedEnd => 'Projected period end';

  @override
  String get billingQuoteNextRenewal => 'Next renewal price';

  @override
  String get billingQuoteCreditActiveProrated =>
      'Remaining current period credit';

  @override
  String get billingQuoteCreditScheduledFull => 'Prepaid future period credit';

  @override
  String get billingQuotaDailyAiLimit => 'Daily AI limit';

  @override
  String get billingQuotaMaxTeamMembers => 'Workspace member limit';

  @override
  String get billingQuotaMaxOrgSeats => 'Organization seat limit';

  @override
  String get billingQuotaMaxFreeOrgs => 'Free organizations limit';

  @override
  String get billingQuotaMaxAttachmentBytes => 'Max single attachment';

  @override
  String get billingQuotaMaxStorageBytes => 'Total storage limit';

  @override
  String get billingQuoteOrderKind => 'Order type';

  @override
  String get billingQuoteQuotaDecrease => 'Quota changes in this plan';

  @override
  String get billingQuoteAckCheckbox =>
      'I understand some quotas will decrease immediately.';

  @override
  String get billingQuoteConfirmBtn => 'Proceed to payment';

  @override
  String get billingQuoteUnavailable => 'This plan change is not eligible.';

  @override
  String get billingKindNew => 'New subscription';

  @override
  String get billingKindRenew => 'Renewal';

  @override
  String get billingKindUpgrade => 'Upgrade';

  @override
  String get billingKindMonthlyToYearly => 'Monthly to yearly';

  @override
  String get admRuntime => 'Runtime coordination';

  @override
  String get admRedisHealthy => 'Redis healthy';

  @override
  String get admRedisUnhealthy => 'Redis unhealthy';

  @override
  String get admAiQuotaManagedNote =>
      'Daily AI quotas are configured per billing plan under Plans.';

  @override
  String get admSubjectType => 'Subject type';

  @override
  String get admSubjectUser => 'User';

  @override
  String get admSubjectOrg => 'Organization';

  @override
  String get admMaxOrgSeats => 'Max organization seats';

  @override
  String get admMaxFreeOrgs => 'Max free organizations';

  @override
  String get admSubMgmtEnabled => 'Enable subscription management';

  @override
  String get admCheckoutEnabled => 'Enable new checkouts';

  @override
  String get admSubjectTarget => 'Username or org ID';

  @override
  String get orderStatusDeferredConflict => 'Needs reconciliation';

  @override
  String billingCheckoutDeferredTitle(String plan) {
    return 'Paid (reconciliation needed) · $plan';
  }

  @override
  String get billingOrderDeferredConflictMsg =>
      'Payment received, but this order conflicts with your current subscription and did not add entitlement. Contact support for reconciliation.';

  @override
  String get billingQuotaFreeOrgs => 'Free organizations';

  @override
  String get admDeferredConflict => 'Needs reconciliation';

  @override
  String attTransferTargetOrg(String name) {
    return 'Organization ($name)';
  }

  @override
  String get attTransferTargetLabel => 'New owner';

  @override
  String get botGrantApproveBtn => 'Approve';

  @override
  String get botGrantStatusPending => 'Pending';

  @override
  String get botGrantStatusActive => 'Active';

  @override
  String get botGrantStatusPaused => 'Paused';

  @override
  String get botGrantStatusRevoked => 'Revoked';

  @override
  String get botGrantsEmpty => 'No Bot grants yet.';

  @override
  String get botSelectScopeLabel => 'Workspace';

  @override
  String get botGrantUpdatedToast => 'Bot grant updated.';

  @override
  String get authAccountCreatedVerifyInviteBound =>
      'Account created and invite bound. Verify your email, sign in, and confirm joining the workspace.';

  @override
  String get inviteConfirmTitle => 'Confirm workspace invitation';

  @override
  String inviteConfirmBody(String inviter, String scope) {
    return '$inviter invited you to join \"$scope\". Join now?';
  }

  @override
  String inviteConfirmBodyWithTasks(String inviter, String scope, int count) {
    return '$inviter invited you to join \"$scope\" and claim $count pending tasks. Join now?';
  }

  @override
  String get inviteConfirmLaterBtn => 'Later';

  @override
  String get inviteConfirmAcceptBtn => 'Confirm & join';

  @override
  String get inviteAcceptedToast => 'Joined workspace.';

  @override
  String inboxInviteShadowSeat(String name) {
    return 'Reclaims placeholder seat: $name';
  }

  @override
  String inboxInviteShadowWithTasks(String name, int count) {
    return 'Reclaims placeholder seat: $name ($count pending tasks)';
  }

  @override
  String get billingSwitchToPersonal => 'Switch to personal billing';

  @override
  String get admActiveSubscriptions => 'Active subscriptions';

  @override
  String admNetRevenue(String currency) {
    return 'Net revenue ($currency)';
  }

  @override
  String admRefundedAmount(String amount) {
    return 'Refunded $amount';
  }

  @override
  String get composerPlaceholder =>
      'Type a task, or paste chat logs and meeting notes...';

  @override
  String get composerPlaceholderNoAi =>
      'Type a plan or paste notes (AI disabled; use New task)';

  @override
  String get composerSubmit => 'Add';

  @override
  String get composerClear => 'Clear';

  @override
  String get composerHintSlash => 'commands';

  @override
  String get composerHintAt => 'members';

  @override
  String get composerAcCommands => 'Commands';

  @override
  String get composerAcMembers => 'Members';

  @override
  String get composerMemberShadow => 'Unclaimed';

  @override
  String get composerMemberActive => 'Member';

  @override
  String get composerCmdAssignLabel => 'Assign task';

  @override
  String get composerCmdAssignDesc =>
      'Assign to a member and check schedule conflicts';

  @override
  String get composerCmdPrivateLabel => 'Personal task';

  @override
  String get composerCmdPrivateDesc =>
      'Visible only to you; others see busy time only';

  @override
  String get composerCmdNotesLabel => 'Import notes';

  @override
  String get composerCmdNotesDesc =>
      'Extract tasks from chat logs or meeting notes';

  @override
  String get composerCmdPlanLabel => 'Break down goal';

  @override
  String get composerCmdPlanDesc =>
      'Split goals into assigned steps without conflicts';

  @override
  String get composerCmdBatchLabel => 'Batch import';

  @override
  String get composerCmdBatchDesc => 'Parse long text and review tasks in bulk';

  @override
  String get dateNextDayShort => '+1d';

  @override
  String get weekContinuedFromPrev => 'Cont.';

  @override
  String get fieldEndTime => 'End time';

  @override
  String schedOvernightTag(String time) {
    return 'Overnight · +1d $time';
  }

  @override
  String get schedEndTimeRangeErr =>
      'End time must be after start time and within 24 hours';

  @override
  String get fieldFlexWindowEnd => 'Flexible deadline';

  @override
  String schedFlexWindowBefore(String date) {
    return 'Before $date';
  }

  @override
  String get schedFlexWindowClear => 'Clear deadline';

  @override
  String get schedOvernightContTag => '↳ Cont.';

  @override
  String get schedPendingChangesBadge => 'Pending changes';

  @override
  String composerChunkEstimate(int count) {
    return '~$count chunks';
  }

  @override
  String composerRadarBusy(String name, int count) {
    return '$name: $count busy';
  }

  @override
  String composerRadarFree(String name) {
    return '$name: free';
  }

  @override
  String composerRadarUseSlot(String slot) {
    return 'Use $slot';
  }

  @override
  String get composerPerspectivePrompt =>
      'Looks like a pasted message — pick who is speaking:';

  @override
  String get composerPerspectiveToMe => 'Sent to me';

  @override
  String get composerPerspectiveFromMe => 'Sent by me';

  @override
  String get composerPerspectiveGroup => 'Group chat';

  @override
  String get composerPerspectiveRecipient => 'Recipient';

  @override
  String get composerPerspectiveDismiss => 'Dismiss';

  @override
  String get negCounterOffer => 'Counter-offer';

  @override
  String get negCounterSend => 'Send counter-offer';

  @override
  String get negCounterNeedTime => 'Pick a start time for exact mode';

  @override
  String get desktopDevWebhookScopeAll => 'All workspaces';

  @override
  String get desktopDevWebhookScopeAria => 'Webhook workspace';

  @override
  String get desktopDevWebhookEventsAll => 'All events (*)';

  @override
  String get desktopLinksBridgeDeliverablePlaceholder =>
      'Deliverable (optional)';

  @override
  String get desktopLinksBridgePeerUrlPlaceholder =>
      'Peer webhook URL (optional)';

  @override
  String get desktopLinksBridgeDueLabel => 'Due date (optional)';

  @override
  String get desktopLinksBridgeTitleErr =>
      'Title must be at most 30 visual units (15 CJK chars)';

  @override
  String get desktopLinksBridgeUrlErr => 'Enter a valid http/https URL';

  @override
  String get ingestDurationInvalid =>
      'Duration must be between 1 and 1440 minutes';

  @override
  String get botNoScopesAvailable => 'No workspaces available to grant.';

  @override
  String get desktopDevWebhookPause => 'Pause';

  @override
  String get desktopDevWebhookResume => 'Resume';

  @override
  String desktopLinksRemoveConfirm(String name) {
    return 'Remove workspace link with \"$name\"?';
  }

  @override
  String get desktopLinksBridgeRevoke => 'Revoke';

  @override
  String desktopLinksBridgeRevokeConfirm(String id) {
    return 'Revoke federation bridge \"$id\"?';
  }

  @override
  String get schedJumpToday => 'Today';

  @override
  String schedAddOnDay(String day) {
    return 'Add task on $day';
  }

  @override
  String get admReconcileResolve => 'Mark resolved';

  @override
  String get admReconcileResolveConfirm =>
      'Mark this deferred order as reconciled without adding extra entitlement?';

  @override
  String get admReconcileRefund => 'Mark refunded';

  @override
  String get admReconcileRefundConfirm =>
      'Mark this deferred order as refunded?';

  @override
  String get factRefsBtn => 'References';

  @override
  String get factRefsEmpty => 'No active tasks reference this fact.';

  @override
  String get factRefsLoadFailed => 'Failed to load referenced tasks.';

  @override
  String factRefsDialogTitle(String label) {
    return 'Tasks referencing $label';
  }

  @override
  String get rebalanceTriggerBtn => 'Rebalance';

  @override
  String get rebalanceDialogTitle => 'Initiate cross-team rebalance';

  @override
  String rebalanceDialogDesc(String scope) {
    return 'Request a slot in $scope without revealing other workspace details.';
  }

  @override
  String get rebalanceMemberLabel => 'Member';

  @override
  String get rebalanceTitleLabel => 'Task title';

  @override
  String get rebalanceMissingFields =>
      'Select a member and enter a task title.';

  @override
  String get rebalanceSentToast => 'Rebalance request sent.';

  @override
  String get rebalanceSubmitBtn => 'Send request';

  @override
  String get wsWorkPresetLabel => 'Work hours preset';

  @override
  String get wsPresetStandard => 'Standard (09:00–18:00)';

  @override
  String get wsPresetDev => 'Dev (10:00–20:00)';

  @override
  String get wsPresetCustom => 'Custom';

  @override
  String get wsLiaisonLabel => 'Liaison';

  @override
  String get orgShowArchived => 'Show archived';

  @override
  String get orgAuditFilterHint => 'Filter by action...';

  @override
  String get orgAuditFilterBtn => 'Filter';

  @override
  String get orgAuditLoadMore => 'Load more';

  @override
  String get botGrantPermsLabel => 'Permissions';

  @override
  String get botGrantExpiryLabel => 'Grant expiry';

  @override
  String get botGrantEditPermsBtn => 'Edit perms';

  @override
  String get webhookEditEventsBtn => 'Edit events';

  @override
  String get negCounterChecklistErr =>
      'Up to 3 steps, each within 50 visual units (25 CJK chars)';

  @override
  String get negCounterChecklistHint => 'One step per line (max 3)';
}
