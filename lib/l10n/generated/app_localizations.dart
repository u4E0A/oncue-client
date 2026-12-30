import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'OnCue'**
  String get appTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get languageFollowSystem;

  /// No description provided for @languageSystemShort.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystemShort;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChineseSimplified.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageChineseSimplified;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get commonSaving;

  /// No description provided for @commonSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get commonSubmitting;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get commonReload;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get commonSearching;

  /// No description provided for @commonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// No description provided for @commonCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get commonCreating;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get commonDownload;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @commonEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get commonEmpty;

  /// No description provided for @commonMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get commonMe;

  /// No description provided for @commonMeSuffix.
  ///
  /// In en, this message translates to:
  /// **' (Me)'**
  String get commonMeSuffix;

  /// No description provided for @commonCollaborator.
  ///
  /// In en, this message translates to:
  /// **'Collaborator'**
  String get commonCollaborator;

  /// No description provided for @commonAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get commonAdminBadge;

  /// No description provided for @commonUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get commonUnassigned;

  /// No description provided for @commonPersonalSpace.
  ///
  /// In en, this message translates to:
  /// **'Personal Space'**
  String get commonPersonalSpace;

  /// No description provided for @commonPersonalSpaceSelf.
  ///
  /// In en, this message translates to:
  /// **'Personal Space (Private)'**
  String get commonPersonalSpaceSelf;

  /// No description provided for @commonAllWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'All Workspaces'**
  String get commonAllWorkspaces;

  /// No description provided for @commonWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get commonWorkspace;

  /// No description provided for @commonMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String commonMinutesShort(int count);

  /// No description provided for @commonDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String commonDurationMinutes(int count);

  /// No description provided for @commonCountItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String commonCountItems(int count);

  /// No description provided for @commonVersionTag.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String commonVersionTag(int version);

  /// No description provided for @commonLocalSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Local snapshot'**
  String get commonLocalSnapshot;

  /// No description provided for @commonOfflineCacheBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline cache ({stamp}) - read-only'**
  String commonOfflineCacheBanner(String stamp);

  /// No description provided for @commonOfflineReadOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline read-only'**
  String get commonOfflineReadOnlyBadge;

  /// No description provided for @commonOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed. Try again.'**
  String get commonOperationFailed;

  /// No description provided for @commonUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get commonUnlimited;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @commonListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get commonListSeparator;

  /// No description provided for @authDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Team scheduling and coordination'**
  String get authDefaultSubtitle;

  /// No description provided for @authCheckingSession.
  ///
  /// In en, this message translates to:
  /// **'Checking session...'**
  String get authCheckingSession;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again.'**
  String get authSessionExpired;

  /// No description provided for @authNoServer.
  ///
  /// In en, this message translates to:
  /// **'Select or connect an OnCue server first.'**
  String get authNoServer;

  /// No description provided for @authSwitchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get authSwitchServer;

  /// No description provided for @authFirstRunBanner.
  ///
  /// In en, this message translates to:
  /// **'First run: create the initial admin account.'**
  String get authFirstRunBanner;

  /// No description provided for @authTabSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTabSignIn;

  /// No description provided for @authTabRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authTabRegister;

  /// No description provided for @authSignInBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInBtn;

  /// No description provided for @authCreateAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccountBtn;

  /// No description provided for @authUsernameOrEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get authUsernameOrEmailLabel;

  /// No description provided for @authUsernameHandleLabel.
  ///
  /// In en, this message translates to:
  /// **'Username (@handle, optional)'**
  String get authUsernameHandleLabel;

  /// No description provided for @authDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get authDisplayNameLabel;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authInviteOptional.
  ///
  /// In en, this message translates to:
  /// **'Team invite code (optional)'**
  String get authInviteOptional;

  /// No description provided for @authInviteRequired.
  ///
  /// In en, this message translates to:
  /// **'Team invite code (required)'**
  String get authInviteRequired;

  /// No description provided for @authInvitePreview.
  ///
  /// In en, this message translates to:
  /// **'Invite to \"{scopeName}\" (from {inviter}). Confirm joining after sign-in.'**
  String authInvitePreview(String scopeName, String inviter);

  /// No description provided for @authInvitePreviewWithTasks.
  ///
  /// In en, this message translates to:
  /// **'Invite to \"{scopeName}\" (from {inviter}, {count, plural, =1{1 pending task} other{{count} pending tasks}}). Confirm joining after sign-in.'**
  String authInvitePreviewWithTasks(
    String scopeName,
    String inviter,
    int count,
  );

  /// No description provided for @authPasswordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength: {level}'**
  String authPasswordStrength(String level);

  /// No description provided for @authStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get authStrengthWeak;

  /// No description provided for @authStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get authStrengthMedium;

  /// No description provided for @authStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get authStrengthStrong;

  /// No description provided for @authErrCredentialsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter username/email and password.'**
  String get authErrCredentialsRequired;

  /// No description provided for @authErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrInvalidEmail;

  /// No description provided for @authErrPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authErrPasswordMin;

  /// No description provided for @authErrPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authErrPasswordMismatch;

  /// No description provided for @authErrForgotIdentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email.'**
  String get authErrForgotIdentRequired;

  /// No description provided for @authErrForgotFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send reset email.'**
  String get authErrForgotFailed;

  /// No description provided for @authErrResetTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the reset token.'**
  String get authErrResetTokenRequired;

  /// No description provided for @authErrResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed. Check the token and try again.'**
  String get authErrResetFailed;

  /// No description provided for @authErrRegClosed.
  ///
  /// In en, this message translates to:
  /// **'Registration is closed on this server. Contact an admin.'**
  String get authErrRegClosed;

  /// No description provided for @authErrRegInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Registration requires an invite code on this server.'**
  String get authErrRegInviteOnly;

  /// No description provided for @authAccountCreatedVerify.
  ///
  /// In en, this message translates to:
  /// **'Account created. Verify your email before signing in.'**
  String get authAccountCreatedVerify;

  /// No description provided for @authPendingVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Email verification required'**
  String get authPendingVerifyTitle;

  /// No description provided for @authResendVerifyBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get authResendVerifyBtn;

  /// No description provided for @authResendingVerify.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get authResendingVerify;

  /// No description provided for @authEnterVerifyTokenBtn.
  ///
  /// In en, this message translates to:
  /// **'Enter verification token'**
  String get authEnterVerifyTokenBtn;

  /// No description provided for @authVerifyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get authVerifyDialogTitle;

  /// No description provided for @authVerifyDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the token from the email'**
  String get authVerifyDialogHint;

  /// No description provided for @authVerifyDialogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification token.'**
  String get authVerifyDialogEmpty;

  /// No description provided for @authVerifyDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerifyDialogConfirm;

  /// No description provided for @authVerifyDialogSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get authVerifyDialogSubmitting;

  /// No description provided for @authEmailVerifiedBanner.
  ///
  /// In en, this message translates to:
  /// **'Email verified for @{username}. Sign in with your password.'**
  String authEmailVerifiedBanner(String username);

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotTitle;

  /// No description provided for @authForgotDescNoSmtp.
  ///
  /// In en, this message translates to:
  /// **'Mail delivery is not configured on this server. Contact an admin to reset your password.'**
  String get authForgotDescNoSmtp;

  /// No description provided for @authForgotDescSmtp.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email. A one-time reset token will be sent (valid for 1 hour).'**
  String get authForgotDescSmtp;

  /// No description provided for @authSendResetBtn.
  ///
  /// In en, this message translates to:
  /// **'Send reset email'**
  String get authSendResetBtn;

  /// No description provided for @authSendingReset.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get authSendingReset;

  /// No description provided for @authEnterResetToken.
  ///
  /// In en, this message translates to:
  /// **'Enter reset token'**
  String get authEnterResetToken;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get authResetTitle;

  /// No description provided for @authResetDesc.
  ///
  /// In en, this message translates to:
  /// **'Paste the reset token from your email and choose a new password. Other sessions will be signed out.'**
  String get authResetDesc;

  /// No description provided for @authResetTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset token'**
  String get authResetTokenLabel;

  /// No description provided for @authNewPasswordMinLabel.
  ///
  /// In en, this message translates to:
  /// **'New password (6+ chars)'**
  String get authNewPasswordMinLabel;

  /// No description provided for @authConfirmResetBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authConfirmResetBtn;

  /// No description provided for @authPasswordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password reset for @{username}. Sign in with your new password.'**
  String authPasswordResetDone(String username);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal and team scheduling workspace'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeFeatViewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline, week grid, and board'**
  String get welcomeFeatViewsTitle;

  /// No description provided for @welcomeFeatViewsDesc.
  ///
  /// In en, this message translates to:
  /// **'Track daily schedules and flexible weekly work, with offline read-only access.'**
  String get welcomeFeatViewsDesc;

  /// No description provided for @welcomeFeatNegTitle.
  ///
  /// In en, this message translates to:
  /// **'Negotiation and ripple previews'**
  String get welcomeFeatNegTitle;

  /// No description provided for @welcomeFeatNegDesc.
  ///
  /// In en, this message translates to:
  /// **'Accept, reschedule, or reassign clearly with conflict checks before saving.'**
  String get welcomeFeatNegDesc;

  /// No description provided for @welcomeFeatSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Live sync and timely reminders'**
  String get welcomeFeatSyncTitle;

  /// No description provided for @welcomeFeatSyncDesc.
  ///
  /// In en, this message translates to:
  /// **'Desktop tray status and compliant mobile scheduling reminders.'**
  String get welcomeFeatSyncDesc;

  /// No description provided for @welcomeActionTitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeActionTitleDefault;

  /// No description provided for @welcomeActionTitleSelfHost.
  ///
  /// In en, this message translates to:
  /// **'Connect your OnCue server'**
  String get welcomeActionTitleSelfHost;

  /// No description provided for @welcomeActionDescDefault.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the default service or connect a self-hosted instance.'**
  String get welcomeActionDescDefault;

  /// No description provided for @welcomeActionDescSelfHost.
  ///
  /// In en, this message translates to:
  /// **'Connect to a self-hosted or team OnCue server to sync schedules.'**
  String get welcomeActionDescSelfHost;

  /// No description provided for @welcomeConnectErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not reach default server ({name})'**
  String welcomeConnectErrorTitle(String name);

  /// No description provided for @welcomeFallbackSelfHosted.
  ///
  /// In en, this message translates to:
  /// **'Use a self-hosted server'**
  String get welcomeFallbackSelfHosted;

  /// No description provided for @welcomeSignInDefault.
  ///
  /// In en, this message translates to:
  /// **'Sign in / Register'**
  String get welcomeSignInDefault;

  /// No description provided for @welcomeConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get welcomeConnecting;

  /// No description provided for @welcomeConnectSelfHosted.
  ///
  /// In en, this message translates to:
  /// **'Connect self-hosted server'**
  String get welcomeConnectSelfHosted;

  /// No description provided for @welcomeDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'Default: {name}. Switch servers anytime.'**
  String welcomeDefaultNote(String name);

  /// No description provided for @welcomeConnectServerBtn.
  ///
  /// In en, this message translates to:
  /// **'Connect OnCue server'**
  String get welcomeConnectServerBtn;

  /// No description provided for @welcomeSelfHostNote.
  ///
  /// In en, this message translates to:
  /// **'Works with self-hosted or team OnCue servers.'**
  String get welcomeSelfHostNote;

  /// No description provided for @welcomeManageSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Manage saved server (1)} other{Manage saved servers ({count})}}'**
  String welcomeManageSaved(int count);

  /// No description provided for @welcomeConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Check the network or try a self-hosted server.'**
  String get welcomeConnectFailed;

  /// No description provided for @defaultServerFallbackName.
  ///
  /// In en, this message translates to:
  /// **'OnCue Cloud'**
  String get defaultServerFallbackName;

  /// No description provided for @instTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect OnCue server'**
  String get instTitle;

  /// No description provided for @instSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your server URL to continue'**
  String get instSubtitle;

  /// No description provided for @instBackToWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Back to app'**
  String get instBackToWorkspace;

  /// No description provided for @instUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get instUrlLabel;

  /// No description provided for @instUseDefaultBtn.
  ///
  /// In en, this message translates to:
  /// **'Use default ({name})'**
  String instUseDefaultBtn(String name);

  /// No description provided for @instUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://oncue.example.com or http://127.0.0.1:8000'**
  String get instUrlHint;

  /// No description provided for @instUrlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a server URL.'**
  String get instUrlEmpty;

  /// No description provided for @instUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http:// or https:// URL with a hostname.'**
  String get instUrlInvalid;

  /// No description provided for @instNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display label (optional)'**
  String get instNameLabel;

  /// No description provided for @instNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Team workspace, Personal server'**
  String get instNameHint;

  /// No description provided for @instProbeBtn.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get instProbeBtn;

  /// No description provided for @instProbing.
  ///
  /// In en, this message translates to:
  /// **'Testing...'**
  String get instProbing;

  /// No description provided for @instSaveConnectBtn.
  ///
  /// In en, this message translates to:
  /// **'Connect and continue'**
  String get instSaveConnectBtn;

  /// No description provided for @instProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach server. Check the URL.'**
  String get instProbeFailed;

  /// No description provided for @instSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save or connect to server. Try again.'**
  String get instSaveFailed;

  /// No description provided for @instSavedHeading.
  ///
  /// In en, this message translates to:
  /// **'Saved servers ({count})'**
  String instSavedHeading(int count);

  /// No description provided for @instActiveBtn.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get instActiveBtn;

  /// No description provided for @instSwitchBtn.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get instSwitchBtn;

  /// No description provided for @instRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove server'**
  String get instRemoveTooltip;

  /// No description provided for @instRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove server?'**
  String get instRemoveTitle;

  /// No description provided for @instRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" and clear local credentials and cached data?'**
  String instRemoveMessage(String name);

  /// No description provided for @instRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get instRemoveConfirm;

  /// No description provided for @instCapInitialized.
  ///
  /// In en, this message translates to:
  /// **'Initialized'**
  String get instCapInitialized;

  /// No description provided for @instCapNeedsSetup.
  ///
  /// In en, this message translates to:
  /// **'Admin setup pending'**
  String get instCapNeedsSetup;

  /// No description provided for @instRegOpen.
  ///
  /// In en, this message translates to:
  /// **'Open registration'**
  String get instRegOpen;

  /// No description provided for @instRegInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get instRegInviteOnly;

  /// No description provided for @instRegClosed.
  ///
  /// In en, this message translates to:
  /// **'Registration closed'**
  String get instRegClosed;

  /// No description provided for @instCapAttachmentLimit.
  ///
  /// In en, this message translates to:
  /// **'Max file {size}'**
  String instCapAttachmentLimit(String size);

  /// No description provided for @instCapStorageS3.
  ///
  /// In en, this message translates to:
  /// **'Object storage'**
  String get instCapStorageS3;

  /// No description provided for @instCapStorageLocal.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get instCapStorageLocal;

  /// No description provided for @instCapLlmReady.
  ///
  /// In en, this message translates to:
  /// **'AI configured'**
  String get instCapLlmReady;

  /// No description provided for @instCapLlmOff.
  ///
  /// In en, this message translates to:
  /// **'Standard mode (no AI)'**
  String get instCapLlmOff;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navScheduleDesktop.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get navScheduleDesktop;

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @navFacts.
  ///
  /// In en, this message translates to:
  /// **'Facts'**
  String get navFacts;

  /// No description provided for @navFactsDesktop.
  ///
  /// In en, this message translates to:
  /// **'Project Facts'**
  String get navFactsDesktop;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navNotificationsDesktop.
  ///
  /// In en, this message translates to:
  /// **'Notification Center'**
  String get navNotificationsDesktop;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get navWorkspaces;

  /// No description provided for @navNewWorkspaceTooltip.
  ///
  /// In en, this message translates to:
  /// **'New workspace'**
  String get navNewWorkspaceTooltip;

  /// No description provided for @navTierScoped.
  ///
  /// In en, this message translates to:
  /// **'Busy only'**
  String get navTierScoped;

  /// No description provided for @navTierFederated.
  ///
  /// In en, this message translates to:
  /// **'External'**
  String get navTierFederated;

  /// No description provided for @navTierShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get navTierShared;

  /// No description provided for @navAccountMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Account menu'**
  String get navAccountMenuTooltip;

  /// No description provided for @navAccountAndPrefs.
  ///
  /// In en, this message translates to:
  /// **'Account & preferences'**
  String get navAccountAndPrefs;

  /// No description provided for @navWorkspacesAndMembers.
  ///
  /// In en, this message translates to:
  /// **'Workspaces & members'**
  String get navWorkspacesAndMembers;

  /// No description provided for @navPlansAndBilling.
  ///
  /// In en, this message translates to:
  /// **'Plans & billing'**
  String get navPlansAndBilling;

  /// No description provided for @navPlansAndQuota.
  ///
  /// In en, this message translates to:
  /// **'Plans & quota'**
  String get navPlansAndQuota;

  /// No description provided for @navThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Theme: System'**
  String get navThemeSystem;

  /// No description provided for @navThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Theme: Light'**
  String get navThemeLight;

  /// No description provided for @navThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Theme: Dark'**
  String get navThemeDark;

  /// No description provided for @navSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get navSignOut;

  /// No description provided for @navSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get navSignOutTitle;

  /// No description provided for @navSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'This clears credentials and cached data on this device.'**
  String get navSignOutMessage;

  /// No description provided for @navHeaderTodaySummary.
  ///
  /// In en, this message translates to:
  /// **'{todayCount} today · {readyCount} ready'**
  String navHeaderTodaySummary(int todayCount, int readyCount);

  /// No description provided for @navHeaderInboxSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String navHeaderInboxSummary(int count);

  /// No description provided for @navHeaderFactsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 fact} other{{count} facts}}'**
  String navHeaderFactsSummary(int count);

  /// No description provided for @navSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search tasks, facts, or commands...'**
  String get navSearchPlaceholder;

  /// No description provided for @navDismissAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Dismiss announcement'**
  String get navDismissAnnouncement;

  /// No description provided for @navShortcutsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Walkthroughs and shortcuts (?)'**
  String get navShortcutsTooltip;

  /// No description provided for @navShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Walkthroughs and shortcuts'**
  String get navShortcutsTitle;

  /// No description provided for @navShortcutSearch.
  ///
  /// In en, this message translates to:
  /// **'Command palette & search'**
  String get navShortcutSearch;

  /// No description provided for @navShortcutNew.
  ///
  /// In en, this message translates to:
  /// **'Quick-create a task'**
  String get navShortcutNew;

  /// No description provided for @navShortcutRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh workspace'**
  String get navShortcutRefresh;

  /// No description provided for @navShortcutViews.
  ///
  /// In en, this message translates to:
  /// **'Timeline / Week / Board'**
  String get navShortcutViews;

  /// No description provided for @navHelpTabDemos.
  ///
  /// In en, this message translates to:
  /// **'Walkthroughs'**
  String get navHelpTabDemos;

  /// No description provided for @navHelpTabKeys.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get navHelpTabKeys;

  /// No description provided for @navShortcutGroupGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global & navigation'**
  String get navShortcutGroupGlobal;

  /// No description provided for @navShortcutGroupSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule & actions'**
  String get navShortcutGroupSchedule;

  /// No description provided for @navShortcutHelp.
  ///
  /// In en, this message translates to:
  /// **'Open help'**
  String get navShortcutHelp;

  /// No description provided for @navShortcutClose.
  ///
  /// In en, this message translates to:
  /// **'Close overlay'**
  String get navShortcutClose;

  /// No description provided for @navShortcutShiftWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous / next / this week'**
  String get navShortcutShiftWeek;

  /// No description provided for @navShortcutReadyOnly.
  ///
  /// In en, this message translates to:
  /// **'Ready tasks only'**
  String get navShortcutReadyOnly;

  /// No description provided for @navShortcutSave.
  ///
  /// In en, this message translates to:
  /// **'Save task changes'**
  String get navShortcutSave;

  /// No description provided for @navDemoSlotCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Click an empty slot to quick-create'**
  String get navDemoSlotCreateTitle;

  /// No description provided for @navDemoSlotCreateBadge.
  ///
  /// In en, this message translates to:
  /// **'+ New task'**
  String get navDemoSlotCreateBadge;

  /// No description provided for @navDemoLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock important time blocks'**
  String get navDemoLockTitle;

  /// No description provided for @navDemoLockTask.
  ///
  /// In en, this message translates to:
  /// **'Clinic visit'**
  String get navDemoLockTask;

  /// No description provided for @navDemoLockBadge.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get navDemoLockBadge;

  /// No description provided for @navDemoNegotiateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reschedule & preview ripple impact'**
  String get navDemoNegotiateTitle;

  /// No description provided for @navDemoNegotiateTask.
  ///
  /// In en, this message translates to:
  /// **'API sync'**
  String get navDemoNegotiateTask;

  /// No description provided for @navDemoNegotiateFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Release prep'**
  String get navDemoNegotiateFollowUp;

  /// No description provided for @navDemoNegotiateShift.
  ///
  /// In en, this message translates to:
  /// **'-> Shifted'**
  String get navDemoNegotiateShift;

  /// No description provided for @navDemoSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump anywhere with Command Search'**
  String get navDemoSearchTitle;

  /// No description provided for @navDemoSearchResult.
  ///
  /// In en, this message translates to:
  /// **'Jump to task / fact / workspace'**
  String get navDemoSearchResult;

  /// No description provided for @navThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get navThemeLabel;

  /// No description provided for @settingsThemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch light, dark, or follow system'**
  String get settingsThemeDesc;

  /// No description provided for @sseLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get sseLive;

  /// No description provided for @sseLiveTip.
  ///
  /// In en, this message translates to:
  /// **'Live sync connected'**
  String get sseLiveTip;

  /// No description provided for @sseConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get sseConnecting;

  /// No description provided for @sseConnectingTip.
  ///
  /// In en, this message translates to:
  /// **'Establishing live sync connection'**
  String get sseConnectingTip;

  /// No description provided for @sseReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get sseReconnecting;

  /// No description provided for @sseReconnectingTap.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting - retry'**
  String get sseReconnectingTap;

  /// No description provided for @sseReconnectingTip.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting live sync. Tap to retry now.'**
  String get sseReconnectingTip;

  /// No description provided for @sseRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get sseRateLimited;

  /// No description provided for @sseRateLimitedTip.
  ///
  /// In en, this message translates to:
  /// **'Live connection limit reached. Close extra tabs or devices and retry.'**
  String get sseRateLimitedTip;

  /// No description provided for @sseOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get sseOffline;

  /// No description provided for @sseOfflineTap.
  ///
  /// In en, this message translates to:
  /// **'Offline - retry'**
  String get sseOfflineTap;

  /// No description provided for @sseOfflineTip.
  ///
  /// In en, this message translates to:
  /// **'Offline. Tap to reconnect.'**
  String get sseOfflineTip;

  /// No description provided for @errVersionConflict.
  ///
  /// In en, this message translates to:
  /// **'Updated by someone else. Refresh and try again.'**
  String get errVersionConflict;

  /// No description provided for @errHardLockConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflicts with a locked schedule item. Choose another time.'**
  String get errHardLockConflict;

  /// No description provided for @errIdempotencyConflict.
  ///
  /// In en, this message translates to:
  /// **'Duplicate-protection parameters changed. Refresh and try again.'**
  String get errIdempotencyConflict;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later.'**
  String get errRateLimited;

  /// No description provided for @errRateLimitedWait.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. {wait}'**
  String errRateLimitedWait(String wait);

  /// No description provided for @errRetryAfterSec.
  ///
  /// In en, this message translates to:
  /// **'Try again in {count}s'**
  String errRetryAfterSec(int count);

  /// No description provided for @errRetryAfterMin.
  ///
  /// In en, this message translates to:
  /// **'Try again in {count}m'**
  String errRetryAfterMin(int count);

  /// No description provided for @errRetryAfterMinSec.
  ///
  /// In en, this message translates to:
  /// **'Try again in {mins}m {secs}s'**
  String errRetryAfterMinSec(int mins, int secs);

  /// No description provided for @errInputTooLargeChunks.
  ///
  /// In en, this message translates to:
  /// **'Too many segments (max {count}). Split the input and try again.'**
  String errInputTooLargeChunks(int count);

  /// No description provided for @errInputTooLargeChars.
  ///
  /// In en, this message translates to:
  /// **'Input exceeds the limit (max {count} chars). Shorten or split it.'**
  String errInputTooLargeChars(int count);

  /// No description provided for @errInputTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Input exceeds the single-request limit. Shorten or split it.'**
  String get errInputTooLarge;

  /// No description provided for @errRequestTooLargeBytes.
  ///
  /// In en, this message translates to:
  /// **'Request exceeds size limit (max {size}). Reduce and retry.'**
  String errRequestTooLargeBytes(String size);

  /// No description provided for @errRequestTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Request exceeds server size limit. Reduce and retry.'**
  String get errRequestTooLarge;

  /// No description provided for @errParserFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Uploaded file exceeds the parser size limit. Shorten or split it.'**
  String get errParserFileTooLarge;

  /// No description provided for @errAttachmentTooLargeBytes.
  ///
  /// In en, this message translates to:
  /// **'File exceeds server limit (max {size}). Compress and retry.'**
  String errAttachmentTooLargeBytes(String size);

  /// No description provided for @errAttachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File exceeds the server attachment limit.'**
  String get errAttachmentTooLarge;

  /// No description provided for @errLlmNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'AI service is not configured on this server. Create manually or contact an admin.'**
  String get errLlmNotConfigured;

  /// No description provided for @errEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email is not verified yet. Check your inbox and try again.'**
  String get errEmailNotVerified;

  /// No description provided for @errPlanLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Current plan limit reached.'**
  String get errPlanLimitExceeded;

  /// No description provided for @errAiQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Daily AI quota reached. Try again tomorrow or upgrade.'**
  String get errAiQuotaExceeded;

  /// No description provided for @errBillingConfigError.
  ///
  /// In en, this message translates to:
  /// **'Billing or payment configuration error. Contact an admin.'**
  String get errBillingConfigError;

  /// No description provided for @errPaymentChannelDisabled.
  ///
  /// In en, this message translates to:
  /// **'This payment channel is unavailable. Choose another method.'**
  String get errPaymentChannelDisabled;

  /// No description provided for @errPaymentGatewayError.
  ///
  /// In en, this message translates to:
  /// **'Payment service request failed. Try again later.'**
  String get errPaymentGatewayError;

  /// No description provided for @errCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Selected currency is not supported by this plan or channel.'**
  String get errCurrencyMismatch;

  /// No description provided for @errBillingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Plan or order not found.'**
  String get errBillingNotFound;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'Permission denied.'**
  String get errForbidden;

  /// No description provided for @errServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Service temporarily unavailable. Try again later.'**
  String get errServiceUnavailable;

  /// No description provided for @errNetworkTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Check your network and server URL.'**
  String get errNetworkTimeout;

  /// No description provided for @errNetworkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach OnCue server. Check the service status and URL.'**
  String get errNetworkUnreachable;

  /// No description provided for @errTlsCertificate.
  ///
  /// In en, this message translates to:
  /// **'HTTPS certificate verification failed.'**
  String get errTlsCertificate;

  /// No description provided for @errRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get errRequestCancelled;

  /// No description provided for @errNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error occurred.'**
  String get errNetworkError;

  /// No description provided for @errInvalidRedirectLocation.
  ///
  /// In en, this message translates to:
  /// **'Attachment download redirect is missing a Location header.'**
  String get errInvalidRedirectLocation;

  /// No description provided for @errInvalidRedirectScheme.
  ///
  /// In en, this message translates to:
  /// **'Attachment download redirect uses an unsupported scheme.'**
  String get errInvalidRedirectScheme;

  /// No description provided for @errHttpStatus.
  ///
  /// In en, this message translates to:
  /// **'Request failed ({status})'**
  String errHttpStatus(int status);

  /// No description provided for @errDialogPendingOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending order limit reached'**
  String get errDialogPendingOrdersTitle;

  /// No description provided for @errDialogPendingOrdersNote.
  ///
  /// In en, this message translates to:
  /// **'Complete or wait for existing pending orders to expire before creating a new one.'**
  String get errDialogPendingOrdersNote;

  /// No description provided for @errDialogRateLimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get errDialogRateLimitedTitle;

  /// No description provided for @errDialogAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment too large'**
  String get errDialogAttachmentTitle;

  /// No description provided for @errDialogParserFileTitle.
  ///
  /// In en, this message translates to:
  /// **'File too large to parse'**
  String get errDialogParserFileTitle;

  /// No description provided for @errDialogInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Input too large'**
  String get errDialogInputTitle;

  /// No description provided for @errDialogRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request too large'**
  String get errDialogRequestTitle;

  /// No description provided for @errDialogAiQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily AI quota reached'**
  String get errDialogAiQuotaTitle;

  /// No description provided for @errDialogPlanAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment exceeds plan limit'**
  String get errDialogPlanAttachmentTitle;

  /// No description provided for @errDialogServerAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment exceeds server limit'**
  String get errDialogServerAttachmentTitle;

  /// No description provided for @errDialogPlanStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage quota reached'**
  String get errDialogPlanStorageTitle;

  /// No description provided for @errDialogServerStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Server storage limit reached'**
  String get errDialogServerStorageTitle;

  /// No description provided for @errDialogMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace member limit reached'**
  String get errDialogMembersTitle;

  /// No description provided for @errDialogPlanGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan limit reached'**
  String get errDialogPlanGenericTitle;

  /// No description provided for @errDialogServerGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Server limit reached'**
  String get errDialogServerGenericTitle;

  /// No description provided for @errDialogWebBillingNote.
  ///
  /// In en, this message translates to:
  /// **'Manage plans and quotas in the OnCue web app.'**
  String get errDialogWebBillingNote;

  /// No description provided for @errUsageAi.
  ///
  /// In en, this message translates to:
  /// **'Used today: {used} / {limit}'**
  String errUsageAi(int used, int limit);

  /// No description provided for @errUsageAiWithReq.
  ///
  /// In en, this message translates to:
  /// **'Used today: {used} / {limit} · Est. {required} units'**
  String errUsageAiWithReq(int used, int limit, int required);

  /// No description provided for @errUsageStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage: {used} / {limit}'**
  String errUsageStorage(String used, String limit);

  /// No description provided for @errUsageAttachment.
  ///
  /// In en, this message translates to:
  /// **'File: {actual} · Limit: {limit}'**
  String errUsageAttachment(String actual, String limit);

  /// No description provided for @errUsageMembers.
  ///
  /// In en, this message translates to:
  /// **'Members: {current} / {limit}'**
  String errUsageMembers(int current, int limit);

  /// No description provided for @errPayloadChunks.
  ///
  /// In en, this message translates to:
  /// **'Segments: {actual} · Limit: {max}'**
  String errPayloadChunks(int actual, int max);

  /// No description provided for @errPayloadChars.
  ///
  /// In en, this message translates to:
  /// **'Length: {actual} chars · Limit: {max}'**
  String errPayloadChars(int actual, int max);

  /// No description provided for @errPayloadBytes.
  ///
  /// In en, this message translates to:
  /// **'Size: {actual} · Limit: {max}'**
  String errPayloadBytes(String actual, String max);

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @dateTbd.
  ///
  /// In en, this message translates to:
  /// **'TBD'**
  String get dateTbd;

  /// No description provided for @dateTbdFull.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get dateTbdFull;

  /// No description provided for @dateFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible This Week'**
  String get dateFlexible;

  /// No description provided for @dateThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get dateThisWeek;

  /// No description provided for @dateBackToThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get dateBackToThisWeek;

  /// No description provided for @dateRelativeLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get dateRelativeLastWeek;

  /// No description provided for @dateRelativeNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateRelativeNextWeek;

  /// No description provided for @dateWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks ago'**
  String dateWeeksAgo(int count);

  /// No description provided for @dateWeeksAhead.
  ///
  /// In en, this message translates to:
  /// **'In {count} weeks'**
  String dateWeeksAhead(int count);

  /// No description provided for @datePrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get datePrevWeek;

  /// No description provided for @dateNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateNextWeek;

  /// No description provided for @dateTimeCol.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get dateTimeCol;

  /// No description provided for @dateSpan1Day.
  ///
  /// In en, this message translates to:
  /// **'1d'**
  String get dateSpan1Day;

  /// No description provided for @dateSpan3Day.
  ///
  /// In en, this message translates to:
  /// **'3d'**
  String get dateSpan3Day;

  /// No description provided for @dateSpan7Day.
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get dateSpan7Day;

  /// No description provided for @dateNowStamp.
  ///
  /// In en, this message translates to:
  /// **'Now {time}'**
  String dateNowStamp(String time);

  /// No description provided for @dateTodayChip.
  ///
  /// In en, this message translates to:
  /// **'Today 18:00'**
  String get dateTodayChip;

  /// No description provided for @dateTomorrowChip.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow 10:00'**
  String get dateTomorrowChip;

  /// No description provided for @statePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statePending;

  /// No description provided for @stateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get stateWaiting;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stateReady;

  /// No description provided for @stateConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get stateConflict;

  /// No description provided for @stateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stateDone;

  /// No description provided for @stateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stateCancelled;

  /// No description provided for @timingOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get timingOverdue;

  /// No description provided for @timingInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get timingInProgress;

  /// No description provided for @timingDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get timingDueSoon;

  /// No description provided for @rigidityLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get rigidityLocked;

  /// No description provided for @rigidityNegotiable.
  ///
  /// In en, this message translates to:
  /// **'Negotiable'**
  String get rigidityNegotiable;

  /// No description provided for @timeModeExact.
  ///
  /// In en, this message translates to:
  /// **'Exact time'**
  String get timeModeExact;

  /// No description provided for @timeModeFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get timeModeFlexible;

  /// No description provided for @timeModeTbd.
  ///
  /// In en, this message translates to:
  /// **'TBD'**
  String get timeModeTbd;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get fieldDueAt;

  /// No description provided for @fieldDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get fieldDurationMinutes;

  /// No description provided for @fieldDeliverable.
  ///
  /// In en, this message translates to:
  /// **'Deliverable'**
  String get fieldDeliverable;

  /// No description provided for @fieldChecklist.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get fieldChecklist;

  /// No description provided for @fieldAssigneeId.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get fieldAssigneeId;

  /// No description provided for @fieldTimeMode.
  ///
  /// In en, this message translates to:
  /// **'Time mode'**
  String get fieldTimeMode;

  /// No description provided for @fieldRigidity.
  ///
  /// In en, this message translates to:
  /// **'Lock status'**
  String get fieldRigidity;

  /// No description provided for @fieldDependsOn.
  ///
  /// In en, this message translates to:
  /// **'Dependencies'**
  String get fieldDependsOn;

  /// No description provided for @fieldFactRefs.
  ///
  /// In en, this message translates to:
  /// **'Linked facts'**
  String get fieldFactRefs;

  /// No description provided for @schedChooseStart.
  ///
  /// In en, this message translates to:
  /// **'Select start time'**
  String get schedChooseStart;

  /// No description provided for @schedAllMembers.
  ///
  /// In en, this message translates to:
  /// **'All assignees'**
  String get schedAllMembers;

  /// No description provided for @schedTeam.
  ///
  /// In en, this message translates to:
  /// **'Team schedule'**
  String get schedTeam;

  /// No description provided for @schedMoreScopes.
  ///
  /// In en, this message translates to:
  /// **'More workspaces'**
  String get schedMoreScopes;

  /// No description provided for @schedMoreMembers.
  ///
  /// In en, this message translates to:
  /// **'More assignees'**
  String get schedMoreMembers;

  /// No description provided for @schedAwaitingPeer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get schedAwaitingPeer;

  /// No description provided for @schedUnclaimed.
  ///
  /// In en, this message translates to:
  /// **'Unclaimed'**
  String get schedUnclaimed;

  /// No description provided for @schedHandoffPending.
  ///
  /// In en, this message translates to:
  /// **'Handoff to {name} pending'**
  String schedHandoffPending(String name);

  /// No description provided for @schedSlotRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get schedSlotRequested;

  /// No description provided for @schedDraftHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title, then press Enter to schedule'**
  String get schedDraftHint;

  /// No description provided for @schedNextHour.
  ///
  /// In en, this message translates to:
  /// **'Next hour'**
  String get schedNextHour;

  /// No description provided for @schedReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get schedReschedule;

  /// No description provided for @schedMoveFlex.
  ///
  /// In en, this message translates to:
  /// **'Move to flexible'**
  String get schedMoveFlex;

  /// No description provided for @schedMoved.
  ///
  /// In en, this message translates to:
  /// **'Schedule updated'**
  String get schedMoved;

  /// No description provided for @schedBack.
  ///
  /// In en, this message translates to:
  /// **'Back to my schedule'**
  String get schedBack;

  /// No description provided for @schedQuickCreate.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get schedQuickCreate;

  /// No description provided for @schedQuickCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick create task'**
  String get schedQuickCreateTitle;

  /// No description provided for @schedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load schedule.'**
  String get schedLoadFailed;

  /// No description provided for @schedModeTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get schedModeTimeline;

  /// No description provided for @schedModeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get schedModeWeek;

  /// No description provided for @schedModeBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get schedModeBoard;

  /// No description provided for @schedHideWaiting.
  ///
  /// In en, this message translates to:
  /// **'Ready only'**
  String get schedHideWaiting;

  /// No description provided for @schedShowCompleted.
  ///
  /// In en, this message translates to:
  /// **'Show completed'**
  String get schedShowCompleted;

  /// No description provided for @schedFlexDockTitle.
  ///
  /// In en, this message translates to:
  /// **'Flexible This Week'**
  String get schedFlexDockTitle;

  /// No description provided for @schedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No scheduled tasks'**
  String get schedEmptyTitle;

  /// No description provided for @schedEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a task to populate your timeline.'**
  String get schedEmptySubtitle;

  /// No description provided for @schedLockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lock time'**
  String get schedLockTooltip;

  /// No description provided for @schedUnlockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Locked (tap to unlock)'**
  String get schedUnlockTooltip;

  /// No description provided for @schedDeliverablePrefix.
  ///
  /// In en, this message translates to:
  /// **'Deliverable: {text}'**
  String schedDeliverablePrefix(String text);

  /// No description provided for @schedUpstreamCancelled.
  ///
  /// In en, this message translates to:
  /// **'Dependency cancelled'**
  String get schedUpstreamCancelled;

  /// No description provided for @schedWaitingDepsNamed.
  ///
  /// In en, this message translates to:
  /// **'Waiting on {names} ({done}/{total})'**
  String schedWaitingDepsNamed(String names, int done, int total);

  /// No description provided for @schedWaitingDepsCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({done}/{total})'**
  String schedWaitingDepsCount(int done, int total);

  /// No description provided for @schedDepsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dep} other{{count} deps}}'**
  String schedDepsBadge(int count);

  /// No description provided for @schedFactSemanticChanged.
  ///
  /// In en, this message translates to:
  /// **'{label} - definition changed'**
  String schedFactSemanticChanged(String label);

  /// No description provided for @schedFactUpdated.
  ///
  /// In en, this message translates to:
  /// **'{label} - updated'**
  String schedFactUpdated(String label);

  /// No description provided for @schedMissingSlotsBadge.
  ///
  /// In en, this message translates to:
  /// **'Missing: {labels}'**
  String schedMissingSlotsBadge(String labels);

  /// No description provided for @schedAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get schedAccept;

  /// No description provided for @schedComplete.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get schedComplete;

  /// No description provided for @schedAckCancel.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get schedAckCancel;

  /// No description provided for @qcTargetWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get qcTargetWorkspace;

  /// No description provided for @qcAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get qcAssignee;

  /// No description provided for @qcTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get qcTitleLabel;

  /// No description provided for @qcTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Check projector / Review API logs'**
  String get qcTitleHint;

  /// No description provided for @qcTitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title.'**
  String get qcTitleEmpty;

  /// No description provided for @qcTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title limit: up to {max} characters.'**
  String qcTitleTooLong(int max);

  /// No description provided for @qcStepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps (up to 3 lines, optional)'**
  String get qcStepsLabel;

  /// No description provided for @qcStepsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 steps, max 25 characters each.'**
  String get qcStepsTooLong;

  /// No description provided for @qcDeliverableLabel.
  ///
  /// In en, this message translates to:
  /// **'Deliverable (optional)'**
  String get qcDeliverableLabel;

  /// No description provided for @qcDeliverableTooLong.
  ///
  /// In en, this message translates to:
  /// **'Deliverable must be 500 characters or fewer.'**
  String get qcDeliverableTooLong;

  /// No description provided for @qcLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock time'**
  String get qcLockTitle;

  /// No description provided for @qcLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevents automatic shifts during rescheduling.'**
  String get qcLockSubtitle;

  /// No description provided for @qcCreateBtn.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get qcCreateBtn;

  /// No description provided for @inboxLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load inbox.'**
  String get inboxLoadFailed;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox is clear'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All confirmations and collaboration requests are handled.'**
  String get inboxEmptySubtitle;

  /// No description provided for @inboxSectionNeg.
  ///
  /// In en, this message translates to:
  /// **'Negotiations & declines ({count})'**
  String inboxSectionNeg(int count);

  /// No description provided for @inboxSectionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancellations ({count})'**
  String inboxSectionCancelled(int count);

  /// No description provided for @inboxSectionConflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts & rebalancing ({count})'**
  String inboxSectionConflicts(int count);

  /// No description provided for @inboxSectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Pending confirmation ({count})'**
  String inboxSectionConfirm(int count);

  /// No description provided for @inboxSectionSlots.
  ///
  /// In en, this message translates to:
  /// **'Missing info requests ({count})'**
  String inboxSectionSlots(int count);

  /// No description provided for @inboxUpstreamCancelledHint.
  ///
  /// In en, this message translates to:
  /// **'An upstream dependency was cancelled. Acknowledge to clear or inspect details.'**
  String get inboxUpstreamCancelledHint;

  /// No description provided for @inboxTaskCancelledHint.
  ///
  /// In en, this message translates to:
  /// **'This task was cancelled. Acknowledge to remove it.'**
  String get inboxTaskCancelledHint;

  /// No description provided for @inboxConflictReview.
  ///
  /// In en, this message translates to:
  /// **'Review & reschedule'**
  String get inboxConflictReview;

  /// No description provided for @inboxDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get inboxDecline;

  /// No description provided for @inboxDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get inboxDetails;

  /// No description provided for @inboxAcceptHandoff.
  ///
  /// In en, this message translates to:
  /// **'Accept handoff'**
  String get inboxAcceptHandoff;

  /// No description provided for @inboxConfirmChanges.
  ///
  /// In en, this message translates to:
  /// **'Confirm changes'**
  String get inboxConfirmChanges;

  /// No description provided for @inboxAssigneeLine.
  ///
  /// In en, this message translates to:
  /// **'{scope} · Assignee: {name}'**
  String inboxAssigneeLine(String scope, String name);

  /// No description provided for @inboxRebalanceFallbackTask.
  ///
  /// In en, this message translates to:
  /// **'Linked task'**
  String get inboxRebalanceFallbackTask;

  /// No description provided for @inboxRebalanceOriginalTask.
  ///
  /// In en, this message translates to:
  /// **'Original task'**
  String get inboxRebalanceOriginalTask;

  /// No description provided for @inboxRebalanceCrossTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-team request'**
  String get inboxRebalanceCrossTeamTitle;

  /// No description provided for @inboxRebalanceApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'{task} -> move to {time}'**
  String inboxRebalanceApprovalTitle(String task, String time);

  /// No description provided for @inboxRebalanceApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve new time'**
  String get inboxRebalanceApprove;

  /// No description provided for @inboxRebalanceReject.
  ///
  /// In en, this message translates to:
  /// **'Reject defer'**
  String get inboxRebalanceReject;

  /// No description provided for @inboxRebalanceRequestDesc.
  ///
  /// In en, this message translates to:
  /// **'Suggest deferring \"{task}\" to {time} ({slack})'**
  String inboxRebalanceRequestDesc(String task, String time, String slack);

  /// No description provided for @inboxRebalanceWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw proposal'**
  String get inboxRebalanceWithdraw;

  /// No description provided for @inboxRebalanceDefer.
  ///
  /// In en, this message translates to:
  /// **'Defer task'**
  String get inboxRebalanceDefer;

  /// No description provided for @inboxRebalanceHandoff.
  ///
  /// In en, this message translates to:
  /// **'Handoff'**
  String get inboxRebalanceHandoff;

  /// No description provided for @inboxRebalanceDecline.
  ///
  /// In en, this message translates to:
  /// **'Cannot adjust'**
  String get inboxRebalanceDecline;

  /// No description provided for @inboxSlotOpenDetail.
  ///
  /// In en, this message translates to:
  /// **'Open task'**
  String get inboxSlotOpenDetail;

  /// No description provided for @inboxSlotHint.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String inboxSlotHint(String label);

  /// No description provided for @inboxDeclinePendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Declined - reassign'**
  String get inboxDeclinePendingBadge;

  /// No description provided for @inboxProposalBadge.
  ///
  /// In en, this message translates to:
  /// **'Proposal'**
  String get inboxProposalBadge;

  /// No description provided for @inboxFromLine.
  ///
  /// In en, this message translates to:
  /// **'{scope} · from {name}'**
  String inboxFromLine(String scope, String name);

  /// No description provided for @inboxNegUpdated.
  ///
  /// In en, this message translates to:
  /// **'Negotiation updated.'**
  String get inboxNegUpdated;

  /// No description provided for @negChipAssignee.
  ///
  /// In en, this message translates to:
  /// **'Suggested assignee: {name}'**
  String negChipAssignee(String name);

  /// No description provided for @negChipLeaderAssignee.
  ///
  /// In en, this message translates to:
  /// **'Proposed owner: {name}'**
  String negChipLeaderAssignee(String name);

  /// No description provided for @negChipTime.
  ///
  /// In en, this message translates to:
  /// **'Proposed time: {time}'**
  String negChipTime(String time);

  /// No description provided for @negChipDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {count} min'**
  String negChipDuration(int count);

  /// No description provided for @negChipDeliverable.
  ///
  /// In en, this message translates to:
  /// **'Deliverable: {text}'**
  String negChipDeliverable(String text);

  /// No description provided for @negChipStep.
  ///
  /// In en, this message translates to:
  /// **'Step {index}: {text}'**
  String negChipStep(int index, String text);

  /// No description provided for @negSetUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Move to unassigned'**
  String get negSetUnassigned;

  /// No description provided for @negImpactHardConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflicts with a locked item'**
  String get negImpactHardConflict;

  /// No description provided for @negImpactCascade.
  ///
  /// In en, this message translates to:
  /// **'Shifts downstream ({titles})'**
  String negImpactCascade(String titles);

  /// No description provided for @negImpactCascadeGeneric.
  ///
  /// In en, this message translates to:
  /// **'dependent schedule'**
  String get negImpactCascadeGeneric;

  /// No description provided for @negReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Reply note (optional)'**
  String get negReplyHint;

  /// No description provided for @negAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept proposal'**
  String get negAccept;

  /// No description provided for @negKeepOriginal.
  ///
  /// In en, this message translates to:
  /// **'Keep original'**
  String get negKeepOriginal;

  /// No description provided for @negConfirmReassign.
  ///
  /// In en, this message translates to:
  /// **'Reassign'**
  String get negConfirmReassign;

  /// No description provided for @negCancelTask.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get negCancelTask;

  /// No description provided for @negStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get negStatusOpen;

  /// No description provided for @negStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get negStatusAccepted;

  /// No description provided for @negStatusCountered.
  ///
  /// In en, this message translates to:
  /// **'Countered'**
  String get negStatusCountered;

  /// No description provided for @negStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get negStatusRejected;

  /// No description provided for @negStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get negStatusWithdrawn;

  /// No description provided for @rippleProposalHardConflict.
  ///
  /// In en, this message translates to:
  /// **'Proposed time conflicts with a locked item.'**
  String get rippleProposalHardConflict;

  /// No description provided for @rippleHardConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflicts with a locked item. Cannot save.'**
  String get rippleHardConflict;

  /// No description provided for @rippleProposalCascade.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Proposed time shifts 1 downstream task.} other{Proposed time shifts {count} downstream tasks.}}'**
  String rippleProposalCascade(int count);

  /// No description provided for @rippleCascade.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Shifts 1 downstream task.} other{Shifts {count} downstream tasks.}}'**
  String rippleCascade(int count);

  /// No description provided for @rippleProposalClear.
  ///
  /// In en, this message translates to:
  /// **'Proposed time has room and shifts no downstream tasks.'**
  String get rippleProposalClear;

  /// No description provided for @rippleClear.
  ///
  /// In en, this message translates to:
  /// **'No downstream tasks affected.'**
  String get rippleClear;

  /// No description provided for @declineQuickReason1.
  ///
  /// In en, this message translates to:
  /// **'High-priority schedule conflict this week'**
  String get declineQuickReason1;

  /// No description provided for @declineQuickReason2.
  ///
  /// In en, this message translates to:
  /// **'Need to confirm upstream dependencies first'**
  String get declineQuickReason2;

  /// No description provided for @declineQuickReason3.
  ///
  /// In en, this message translates to:
  /// **'Too many concurrent tasks; suggest defer or reassign'**
  String get declineQuickReason3;

  /// No description provided for @factAddBtn.
  ///
  /// In en, this message translates to:
  /// **'New fact'**
  String get factAddBtn;

  /// No description provided for @factLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load project facts.'**
  String get factLoadFailed;

  /// No description provided for @factSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search label, value, or description...'**
  String get factSearchHint;

  /// No description provided for @factEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No project facts yet'**
  String get factEmptyTitle;

  /// No description provided for @factEmptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching facts'**
  String get factEmptySearchTitle;

  /// No description provided for @factEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Store changing venues, quotas, or budgets here so linked tasks stay aligned.'**
  String get factEmptySubtitle;

  /// No description provided for @factEmptySearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another search term.'**
  String get factEmptySearchSubtitle;

  /// No description provided for @factRefCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ref} other{{count} refs}}'**
  String factRefCount(int count);

  /// No description provided for @factUpdateBtn.
  ///
  /// In en, this message translates to:
  /// **'Update value / definition'**
  String get factUpdateBtn;

  /// No description provided for @factCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New project fact'**
  String get factCreateTitle;

  /// No description provided for @factUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update \"{label}\"'**
  String factUpdateTitle(String label);

  /// No description provided for @factScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get factScopeLabel;

  /// No description provided for @factLabelField.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get factLabelField;

  /// No description provided for @factLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Venue / Budget cap'**
  String get factLabelHint;

  /// No description provided for @factValueField.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get factValueField;

  /// No description provided for @factValueHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Room 3F Auditorium'**
  String get factValueHint;

  /// No description provided for @factDefField.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get factDefField;

  /// No description provided for @factDefHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Includes projector and 60 seats'**
  String get factDefHint;

  /// No description provided for @factSaveEntryBtn.
  ///
  /// In en, this message translates to:
  /// **'Save fact'**
  String get factSaveEntryBtn;

  /// No description provided for @factSaveUpdateBtn.
  ///
  /// In en, this message translates to:
  /// **'Save update'**
  String get factSaveUpdateBtn;

  /// No description provided for @factModeValueOnly.
  ///
  /// In en, this message translates to:
  /// **'Value only'**
  String get factModeValueOnly;

  /// No description provided for @factModeSemantic.
  ///
  /// In en, this message translates to:
  /// **'Definition (flag review)'**
  String get factModeSemantic;

  /// No description provided for @factSemanticWarn.
  ///
  /// In en, this message translates to:
  /// **'Updating the definition flags linked tasks for review.'**
  String get factSemanticWarn;

  /// No description provided for @factErrLabel.
  ///
  /// In en, this message translates to:
  /// **'Label is required (max 40 chars).'**
  String get factErrLabel;

  /// No description provided for @factErrValue.
  ///
  /// In en, this message translates to:
  /// **'Value is required (max 4000 chars).'**
  String get factErrValue;

  /// No description provided for @factErrDef.
  ///
  /// In en, this message translates to:
  /// **'Definition must be 240 chars or fewer.'**
  String get factErrDef;

  /// No description provided for @factErrDefRequired.
  ///
  /// In en, this message translates to:
  /// **'Definition is required (max 240 chars).'**
  String get factErrDefRequired;

  /// No description provided for @notifLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications.'**
  String get notifLoadFailed;

  /// No description provided for @notifFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notifFilterAll;

  /// No description provided for @notifFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifFilterUnread;

  /// No description provided for @notifFilterSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get notifFilterSchedule;

  /// No description provided for @notifFilterSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notifFilterSystem;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAllRead;

  /// No description provided for @notifMarking.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get notifMarking;

  /// No description provided for @notifEmptyUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications'**
  String get notifEmptyUnread;

  /// No description provided for @notifEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No notifications in this category'**
  String get notifEmptyCategory;

  /// No description provided for @notifEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Task updates, negotiations, and system notices appear here.'**
  String get notifEmptySubtitle;

  /// No description provided for @notifLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more ({shown}/{total})'**
  String notifLoadMore(int shown, int total);

  /// No description provided for @notifKeySender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get notifKeySender;

  /// No description provided for @notifKeyActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get notifKeyActor;

  /// No description provided for @notifKeySource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get notifKeySource;

  /// No description provided for @notifKeyTriggerKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get notifKeyTriggerKind;

  /// No description provided for @notifKeyScopeId.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get notifKeyScopeId;

  /// No description provided for @notifKeyDueAt.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get notifKeyDueAt;

  /// No description provided for @notifKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Fact'**
  String get notifKeyLabel;

  /// No description provided for @notifKeyTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get notifKeyTaskTitle;

  /// No description provided for @notifKeyReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get notifKeyReason;

  /// No description provided for @notifSourceDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Scheduled reminder'**
  String get notifSourceDueSoon;

  /// No description provided for @notifSourceScheduler.
  ///
  /// In en, this message translates to:
  /// **'Scheduler'**
  String get notifSourceScheduler;

  /// No description provided for @notifSourceAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get notifSourceAdmin;

  /// No description provided for @notifSourceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notifSourceSystem;

  /// No description provided for @notifTriggerDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get notifTriggerDueSoon;

  /// No description provided for @notifTriggerBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get notifTriggerBeforeStart;

  /// No description provided for @notifDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'OnCue reminder'**
  String get notifDefaultTitle;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Try again.'**
  String get searchFailed;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks, facts, members, or commands...'**
  String get searchHint;

  /// No description provided for @searchIncludeArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get searchIncludeArchive;

  /// No description provided for @searchSectionTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get searchSectionTasks;

  /// No description provided for @searchSectionFacts.
  ///
  /// In en, this message translates to:
  /// **'Project facts'**
  String get searchSectionFacts;

  /// No description provided for @searchSectionMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get searchSectionMembers;

  /// No description provided for @searchSectionCommands.
  ///
  /// In en, this message translates to:
  /// **'Quick commands'**
  String get searchSectionCommands;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching tasks, facts, or commands.'**
  String get searchNoResults;

  /// No description provided for @searchGroupQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get searchGroupQuick;

  /// No description provided for @searchGroupViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get searchGroupViews;

  /// No description provided for @searchGroupNav.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get searchGroupNav;

  /// No description provided for @searchGroupWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get searchGroupWorkspaces;

  /// No description provided for @searchCmdCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get searchCmdCreateTitle;

  /// No description provided for @searchCmdCreateSub.
  ///
  /// In en, this message translates to:
  /// **'New schedule card'**
  String get searchCmdCreateSub;

  /// No description provided for @searchCmdTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to Timeline'**
  String get searchCmdTimelineTitle;

  /// No description provided for @searchCmdTimelineSub.
  ///
  /// In en, this message translates to:
  /// **'Daily schedule with current-time indicator'**
  String get searchCmdTimelineSub;

  /// No description provided for @searchCmdWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to 7-day Week view'**
  String get searchCmdWeekTitle;

  /// No description provided for @searchCmdWeekSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly time grid'**
  String get searchCmdWeekSub;

  /// No description provided for @searchCmdBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to Status Board'**
  String get searchCmdBoardTitle;

  /// No description provided for @searchCmdBoardSub.
  ///
  /// In en, this message translates to:
  /// **'Group by Pending, Waiting, and Ready'**
  String get searchCmdBoardSub;

  /// No description provided for @searchCmdInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Inbox'**
  String get searchCmdInboxTitle;

  /// No description provided for @searchCmdInboxSub.
  ///
  /// In en, this message translates to:
  /// **'Negotiations, conflicts, and confirmations'**
  String get searchCmdInboxSub;

  /// No description provided for @searchCmdFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Project Facts'**
  String get searchCmdFactsTitle;

  /// No description provided for @searchCmdFactsSub.
  ///
  /// In en, this message translates to:
  /// **'Manage shared facts and definitions'**
  String get searchCmdFactsSub;

  /// No description provided for @searchCmdNotifsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Notification Center'**
  String get searchCmdNotifsTitle;

  /// No description provided for @searchCmdNotifsSub.
  ///
  /// In en, this message translates to:
  /// **'History and system notices'**
  String get searchCmdNotifsSub;

  /// No description provided for @searchCmdWorkspacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspaces & members'**
  String get searchCmdWorkspacesTitle;

  /// No description provided for @searchCmdWorkspacesSub.
  ///
  /// In en, this message translates to:
  /// **'Create workspaces, invite or manage members'**
  String get searchCmdWorkspacesSub;

  /// No description provided for @searchCmdSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get searchCmdSettingsTitle;

  /// No description provided for @searchCmdSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Account, working hours, theme, and sync'**
  String get searchCmdSettingsSub;

  /// No description provided for @searchCmdEnterWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace: {name}'**
  String searchCmdEnterWorkspace(String name);

  /// No description provided for @searchCmdEnterWorkspaceSub.
  ///
  /// In en, this message translates to:
  /// **'Filter schedule by this workspace'**
  String get searchCmdEnterWorkspaceSub;

  /// No description provided for @settingsBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans & billing'**
  String get settingsBillingTitle;

  /// No description provided for @settingsBillingReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans & quota'**
  String get settingsBillingReadOnlyTitle;

  /// No description provided for @settingsBillingSubCheckout.
  ///
  /// In en, this message translates to:
  /// **'Current plan: {tier} · Quotas, upgrades, and orders'**
  String settingsBillingSubCheckout(String tier);

  /// No description provided for @settingsBillingSubReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Current plan: {tier} · View quotas and plan details'**
  String settingsBillingSubReadOnly(String tier);

  /// No description provided for @planTierFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planTierFree;

  /// No description provided for @planTierPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planTierPro;

  /// No description provided for @planTierUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get planTierUnlimited;

  /// No description provided for @settingsWorkspacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspaces & members'**
  String get settingsWorkspacesTitle;

  /// No description provided for @settingsWorkspacesSub.
  ///
  /// In en, this message translates to:
  /// **'Manage personal and team workspaces, invites, and roles'**
  String get settingsWorkspacesSub;

  /// No description provided for @settingsCurrentServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected server'**
  String get settingsCurrentServerTitle;

  /// No description provided for @settingsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get settingsNotConfigured;

  /// No description provided for @settingsManageServersBtn.
  ///
  /// In en, this message translates to:
  /// **'Manage / switch servers'**
  String get settingsManageServersBtn;

  /// No description provided for @settingsSignOutThis.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOutThis;

  /// No description provided for @settingsSignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out all'**
  String get settingsSignOutAll;

  /// No description provided for @settingsSignOutAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices?'**
  String get settingsSignOutAllTitle;

  /// No description provided for @settingsSignOutAllMessage.
  ///
  /// In en, this message translates to:
  /// **'This signs out your account on every device. Each device will need to sign in again.'**
  String get settingsSignOutAllMessage;

  /// No description provided for @settingsSignOutAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out all'**
  String get settingsSignOutAllConfirm;

  /// No description provided for @settingsAccountCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & schedule preferences'**
  String get settingsAccountCardTitle;

  /// No description provided for @settingsProfileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get settingsProfileDisplayName;

  /// No description provided for @settingsProfileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get settingsProfileUsername;

  /// No description provided for @settingsProfileEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get settingsProfileEmailOptional;

  /// No description provided for @settingsProfileEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to unlink'**
  String get settingsProfileEmailHint;

  /// No description provided for @settingsProfileSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get settingsProfileSaveBtn;

  /// No description provided for @settingsProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get settingsProfileSaved;

  /// No description provided for @settingsProfileNameErr.
  ///
  /// In en, this message translates to:
  /// **'Display name must be 1-40 characters.'**
  String get settingsProfileNameErr;

  /// No description provided for @settingsProfileUsernameErr.
  ///
  /// In en, this message translates to:
  /// **'Username must be 1-32 characters.'**
  String get settingsProfileUsernameErr;

  /// No description provided for @settingsPwHeader.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsPwHeader;

  /// No description provided for @settingsPwCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsPwCurrent;

  /// No description provided for @settingsPwNew.
  ///
  /// In en, this message translates to:
  /// **'New password (6+ chars)'**
  String get settingsPwNew;

  /// No description provided for @settingsPwConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get settingsPwConfirm;

  /// No description provided for @settingsPwRevokeOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out other devices after change'**
  String get settingsPwRevokeOthers;

  /// No description provided for @settingsPwSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get settingsPwSubmitBtn;

  /// No description provided for @settingsPwCurrentReq.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get settingsPwCurrentReq;

  /// No description provided for @settingsPwNewMin.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 6 characters.'**
  String get settingsPwNewMin;

  /// No description provided for @settingsPwMismatch.
  ///
  /// In en, this message translates to:
  /// **'New passwords do not match.'**
  String get settingsPwMismatch;

  /// No description provided for @settingsPwUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get settingsPwUpdated;

  /// No description provided for @settingsPwUpdatedRevoked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Password updated and 1 other session signed out.} other{Password updated and {count} other sessions signed out.}}'**
  String settingsPwUpdatedRevoked(int count);

  /// No description provided for @settingsWorkHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Working hours & quiet time'**
  String get settingsWorkHoursTitle;

  /// No description provided for @settingsPresetStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (09:00-18:00)'**
  String get settingsPresetStandard;

  /// No description provided for @settingsPresetDev.
  ///
  /// In en, this message translates to:
  /// **'Dev (10:00-20:00)'**
  String get settingsPresetDev;

  /// No description provided for @settingsPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsPresetCustom;

  /// No description provided for @settingsWorkStart.
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String settingsWorkStart(String time);

  /// No description provided for @settingsWorkEnd.
  ///
  /// In en, this message translates to:
  /// **'End {time}'**
  String settingsWorkEnd(String time);

  /// No description provided for @settingsQuietTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get settingsQuietTitle;

  /// No description provided for @settingsQuietSubOn.
  ///
  /// In en, this message translates to:
  /// **'Suppress alerts during quiet hours.'**
  String get settingsQuietSubOn;

  /// No description provided for @settingsQuietSubOff.
  ///
  /// In en, this message translates to:
  /// **'Alerts follow working hours and default rules.'**
  String get settingsQuietSubOff;

  /// No description provided for @settingsQuietStart.
  ///
  /// In en, this message translates to:
  /// **'Quiet from {time}'**
  String settingsQuietStart(String time);

  /// No description provided for @settingsQuietEnd.
  ///
  /// In en, this message translates to:
  /// **'Quiet to {time}'**
  String settingsQuietEnd(String time);

  /// No description provided for @settingsCooldownLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule change cooldown'**
  String get settingsCooldownLabel;

  /// No description provided for @settingsCooldownNone.
  ///
  /// In en, this message translates to:
  /// **'None (0 min)'**
  String get settingsCooldownNone;

  /// No description provided for @settingsCooldown60.
  ///
  /// In en, this message translates to:
  /// **'60 min (1 hour)'**
  String get settingsCooldown60;

  /// No description provided for @settingsCooldown120.
  ///
  /// In en, this message translates to:
  /// **'120 min (2 hours)'**
  String get settingsCooldown120;

  /// No description provided for @settingsCooldown240.
  ///
  /// In en, this message translates to:
  /// **'240 min (4 hours)'**
  String get settingsCooldown240;

  /// No description provided for @settingsCooldown480.
  ///
  /// In en, this message translates to:
  /// **'480 min (8 hours)'**
  String get settingsCooldown480;

  /// No description provided for @settingsCooldownOther.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String settingsCooldownOther(int count);

  /// No description provided for @settingsTimezoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Default timezone'**
  String get settingsTimezoneLabel;

  /// No description provided for @settingsPrefsSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save preferences'**
  String get settingsPrefsSaveBtn;

  /// No description provided for @settingsPrefsSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved.'**
  String get settingsPrefsSaved;

  /// No description provided for @settingsWorkEndErr.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time.'**
  String get settingsWorkEndErr;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance & reminders'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsDueSoonSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder lead time saved and synced.'**
  String get settingsDueSoonSaved;

  /// No description provided for @settingsDueSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Due-soon reminder'**
  String get settingsDueSoonLabel;

  /// No description provided for @settingsDueSoonOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsDueSoonOff;

  /// No description provided for @settingsDueSoon15.
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get settingsDueSoon15;

  /// No description provided for @settingsDueSoon30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get settingsDueSoon30;

  /// No description provided for @settingsDueSoon60.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get settingsDueSoon60;

  /// No description provided for @settingsDueSoon120.
  ///
  /// In en, this message translates to:
  /// **'2 hours before'**
  String get settingsDueSoon120;

  /// No description provided for @settingsDueSoon240.
  ///
  /// In en, this message translates to:
  /// **'4 hours before'**
  String get settingsDueSoon240;

  /// No description provided for @settingsSuppressFgTitle.
  ///
  /// In en, this message translates to:
  /// **'Silence popups in foreground'**
  String get settingsSuppressFgTitle;

  /// No description provided for @settingsSuppressFgSub.
  ///
  /// In en, this message translates to:
  /// **'Show badge updates only while the window is active.'**
  String get settingsSuppressFgSub;

  /// No description provided for @settingsSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Push & background sync'**
  String get settingsSyncTitle;

  /// No description provided for @settingsSyncRateLimitedFallback.
  ///
  /// In en, this message translates to:
  /// **'Live connection limit reached. Close extra tabs or devices and retry.'**
  String get settingsSyncRateLimitedFallback;

  /// No description provided for @settingsSyncReconnectNow.
  ///
  /// In en, this message translates to:
  /// **'Reconnect now'**
  String get settingsSyncReconnectNow;

  /// No description provided for @settingsSyncLastCatchup.
  ///
  /// In en, this message translates to:
  /// **'Last unread sync: {time}'**
  String settingsSyncLastCatchup(String time);

  /// No description provided for @settingsSyncAutoCatchup.
  ///
  /// In en, this message translates to:
  /// **'Unread notifications sync automatically when returning online.'**
  String get settingsSyncAutoCatchup;

  /// No description provided for @settingsSyncNowBtn.
  ///
  /// In en, this message translates to:
  /// **'Sync unread now'**
  String get settingsSyncNowBtn;

  /// No description provided for @settingsSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get settingsSyncing;

  /// No description provided for @settingsSyncCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Synced 1 unread notification.} other{Synced {count} unread notifications.}}'**
  String settingsSyncCaughtUp(int count);

  /// No description provided for @settingsSyncNoNew.
  ///
  /// In en, this message translates to:
  /// **'All unread notifications are already synced.'**
  String get settingsSyncNoNew;

  /// No description provided for @settingsTestNotifBtn.
  ///
  /// In en, this message translates to:
  /// **'Send test notification'**
  String get settingsTestNotifBtn;

  /// No description provided for @settingsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get settingsSending;

  /// No description provided for @settingsTestNotifSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent. Check OS permissions or Focus mode if hidden.'**
  String get settingsTestNotifSent;

  /// No description provided for @settingsTestNotifFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send notification. Check system notification permissions.'**
  String get settingsTestNotifFailed;

  /// No description provided for @settingsIosBgNote.
  ///
  /// In en, this message translates to:
  /// **'Background mode: uses scheduled reminders and periodic refresh without persistent sockets.'**
  String get settingsIosBgNote;

  /// No description provided for @settingsPushEnabled.
  ///
  /// In en, this message translates to:
  /// **'Remote push notifications are enabled on this server.'**
  String get settingsPushEnabled;

  /// No description provided for @settingsPushLocal.
  ///
  /// In en, this message translates to:
  /// **'Delivery: live sync and scheduled local reminders.'**
  String get settingsPushLocal;

  /// No description provided for @settingsTrayMinimizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimize to tray on close'**
  String get settingsTrayMinimizeTitle;

  /// No description provided for @settingsTrayMinimizeSub.
  ///
  /// In en, this message translates to:
  /// **'Keep live sync and reminders running in the system tray.'**
  String get settingsTrayMinimizeSub;

  /// No description provided for @settingsTrayAutostartTitle.
  ///
  /// In en, this message translates to:
  /// **'Launch at startup'**
  String get settingsTrayAutostartTitle;

  /// No description provided for @settingsAndroidFgTitle.
  ///
  /// In en, this message translates to:
  /// **'Live sync service'**
  String get settingsAndroidFgTitle;

  /// No description provided for @settingsAndroidFgSub.
  ///
  /// In en, this message translates to:
  /// **'Keep a persistent status notification for real-time reminders.'**
  String get settingsAndroidFgSub;

  /// No description provided for @settingsAndroidPeriodicTitle.
  ///
  /// In en, this message translates to:
  /// **'Periodic unread sync'**
  String get settingsAndroidPeriodicTitle;

  /// No description provided for @settingsAndroidPeriodicSub.
  ///
  /// In en, this message translates to:
  /// **'Check missed notifications periodically in the background.'**
  String get settingsAndroidPeriodicSub;

  /// No description provided for @settingsAndroidBatteryOn.
  ///
  /// In en, this message translates to:
  /// **'Battery exemption on'**
  String get settingsAndroidBatteryOn;

  /// No description provided for @settingsAndroidBatteryOff.
  ///
  /// In en, this message translates to:
  /// **'Ignore battery opt.'**
  String get settingsAndroidBatteryOff;

  /// No description provided for @settingsAndroidAutostart.
  ///
  /// In en, this message translates to:
  /// **'Autostart'**
  String get settingsAndroidAutostart;

  /// No description provided for @settingsAndroidExactOn.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms allowed'**
  String get settingsAndroidExactOn;

  /// No description provided for @settingsAndroidExactOff.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get settingsAndroidExactOff;

  /// No description provided for @settingsAndroidNotifSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get settingsAndroidNotifSettings;

  /// No description provided for @settingsSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get settingsSessionsTitle;

  /// No description provided for @settingsSessionsSignOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out others'**
  String get settingsSessionsSignOutOthers;

  /// No description provided for @settingsSessionsSignOutOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out other devices?'**
  String get settingsSessionsSignOutOthersTitle;

  /// No description provided for @settingsSessionsSignOutOthersMsg.
  ///
  /// In en, this message translates to:
  /// **'Sign out all sessions except this device? Other devices will need to sign in again.'**
  String get settingsSessionsSignOutOthersMsg;

  /// No description provided for @settingsSessionsSignOutOthersConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out others'**
  String get settingsSessionsSignOutOthersConfirm;

  /// No description provided for @settingsSessionsRevokedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Signed out 1 other session.} other{Signed out {count} other sessions.}}'**
  String settingsSessionsRevokedCount(int count);

  /// No description provided for @settingsSessionsOffline.
  ///
  /// In en, this message translates to:
  /// **'Sessions unavailable offline.'**
  String get settingsSessionsOffline;

  /// No description provided for @settingsSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active sessions.'**
  String get settingsSessionsEmpty;

  /// No description provided for @settingsSessionCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsSessionCurrentTitle;

  /// No description provided for @settingsSessionOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get settingsSessionOtherTitle;

  /// No description provided for @settingsSessionCurrentBadge.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get settingsSessionCurrentBadge;

  /// No description provided for @settingsSessionMeta.
  ///
  /// In en, this message translates to:
  /// **'Signed in {created} · Expires {expires}'**
  String settingsSessionMeta(String created, String expires);

  /// No description provided for @settingsSessionIdLine.
  ///
  /// In en, this message translates to:
  /// **'Session ID: {id}'**
  String settingsSessionIdLine(String id);

  /// No description provided for @settingsSessionRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out device?'**
  String get settingsSessionRevokeTitle;

  /// No description provided for @settingsSessionRevokeMsg.
  ///
  /// In en, this message translates to:
  /// **'Force sign-out for this session?'**
  String get settingsSessionRevokeMsg;

  /// No description provided for @settingsSessionRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSessionRevokeConfirm;

  /// No description provided for @settingsSessionRevokeBtn.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get settingsSessionRevokeBtn;

  /// No description provided for @wsRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get wsRoleOwner;

  /// No description provided for @wsRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get wsRoleAdmin;

  /// No description provided for @wsRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get wsRoleMember;

  /// No description provided for @wsShadowBadge.
  ///
  /// In en, this message translates to:
  /// **'Placeholder'**
  String get wsShadowBadge;

  /// No description provided for @wsCreateTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'New team workspace'**
  String get wsCreateTeamTitle;

  /// No description provided for @wsCreateNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Product engineering'**
  String get wsCreateNameHint;

  /// No description provided for @wsCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Created workspace \"{name}\".'**
  String wsCreatedToast(String name);

  /// No description provided for @wsJoinBtn.
  ///
  /// In en, this message translates to:
  /// **'Join with invite'**
  String get wsJoinBtn;

  /// No description provided for @wsCreateBtn.
  ///
  /// In en, this message translates to:
  /// **'New workspace'**
  String get wsCreateBtn;

  /// No description provided for @wsJoinedToast.
  ///
  /// In en, this message translates to:
  /// **'Joined workspace.'**
  String get wsJoinedToast;

  /// No description provided for @wsJoinedClaimedToast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Joined workspace and claimed 1 task.} other{Joined workspace and claimed {count} tasks.}}'**
  String wsJoinedClaimedToast(int count);

  /// No description provided for @wsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit workspace'**
  String get wsEditTitle;

  /// No description provided for @wsUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Workspace updated.'**
  String get wsUpdatedToast;

  /// No description provided for @wsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace name'**
  String get wsNameLabel;

  /// No description provided for @wsNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a workspace name.'**
  String get wsNameEmpty;

  /// No description provided for @wsAccentLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get wsAccentLabel;

  /// No description provided for @wsJoinDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Join workspace with invite'**
  String get wsJoinDialogTitle;

  /// No description provided for @wsInviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get wsInviteCodeLabel;

  /// No description provided for @wsInviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a code shared by a teammate'**
  String get wsInviteCodeHint;

  /// No description provided for @wsLookupBtn.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get wsLookupBtn;

  /// No description provided for @wsLookingUp.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get wsLookingUp;

  /// No description provided for @wsInviterLine.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String wsInviterLine(String name);

  /// No description provided for @wsShadowTakeover.
  ///
  /// In en, this message translates to:
  /// **'Claims placeholder \"{name}\" ({count, plural, =1{1 task} other{{count} tasks}})'**
  String wsShadowTakeover(String name, int count);

  /// No description provided for @wsConfirmJoinBtn.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get wsConfirmJoinBtn;

  /// No description provided for @wsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load workspaces.'**
  String get wsLoadFailed;

  /// No description provided for @wsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No workspaces'**
  String get wsEmptyTitle;

  /// No description provided for @wsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a team workspace or join one with an invite code.'**
  String get wsEmptySubtitle;

  /// No description provided for @wsPersonalOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get wsPersonalOnlyMe;

  /// No description provided for @wsPersonalDesc.
  ///
  /// In en, this message translates to:
  /// **'Your private space for personal schedules. Create or join a team workspace to collaborate.'**
  String get wsPersonalDesc;

  /// No description provided for @wsGovernanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Role: {role} · {count, plural, =1{1 member} other{{count} members}}'**
  String wsGovernanceSummary(String role, int count);

  /// No description provided for @wsInvitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invites & members'**
  String get wsInvitesTitle;

  /// No description provided for @wsCreateInviteBtn.
  ///
  /// In en, this message translates to:
  /// **'Create invite'**
  String get wsCreateInviteBtn;

  /// No description provided for @wsInviteExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {time}'**
  String wsInviteExpires(String time);

  /// No description provided for @wsInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied.'**
  String get wsInviteCopied;

  /// No description provided for @wsUserSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search registered users'**
  String get wsUserSearchLabel;

  /// No description provided for @wsAddedMember.
  ///
  /// In en, this message translates to:
  /// **'Added \"{name}\".'**
  String wsAddedMember(String name);

  /// No description provided for @wsAddedMemberClaimed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added \"{name}\" and linked 1 task.} other{Added \"{name}\" and linked {count} tasks.}}'**
  String wsAddedMemberClaimed(String name, int count);

  /// No description provided for @wsAlreadyInScope.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get wsAlreadyInScope;

  /// No description provided for @wsMembersListTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get wsMembersListTitle;

  /// No description provided for @wsMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get wsMembersEmpty;

  /// No description provided for @wsRoleMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get wsRoleMenuTooltip;

  /// No description provided for @wsSetAdmin.
  ///
  /// In en, this message translates to:
  /// **'Set as Admin'**
  String get wsSetAdmin;

  /// No description provided for @wsSetMember.
  ///
  /// In en, this message translates to:
  /// **'Set as Member'**
  String get wsSetMember;

  /// No description provided for @wsRoleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Set \"{name}\" to {role}.'**
  String wsRoleUpdated(String name, String role);

  /// No description provided for @wsRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get wsRemoveMemberTitle;

  /// No description provided for @wsRemoveMemberMsg.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from \"{scope}\"? Their open tasks become unassigned.'**
  String wsRemoveMemberMsg(String name, String scope);

  /// No description provided for @wsRemoveMemberConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get wsRemoveMemberConfirm;

  /// No description provided for @wsRemovedMember.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{name}\".'**
  String wsRemovedMember(String name);

  /// No description provided for @wsRemovedMemberUnassigned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed \"{name}\"; 1 task unassigned.} other{Removed \"{name}\"; {count} tasks unassigned.}}'**
  String wsRemovedMemberUnassigned(String name, int count);

  /// No description provided for @wsLeaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Leave workspace'**
  String get wsLeaveBtn;

  /// No description provided for @wsLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave workspace'**
  String get wsLeaveTitle;

  /// No description provided for @wsLeaveMsg.
  ///
  /// In en, this message translates to:
  /// **'Leave \"{name}\"? You will stop receiving its tasks and notifications.'**
  String wsLeaveMsg(String name);

  /// No description provided for @wsLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get wsLeaveConfirm;

  /// No description provided for @wsLeftToast.
  ///
  /// In en, this message translates to:
  /// **'Left workspace \"{name}\".'**
  String wsLeftToast(String name);

  /// No description provided for @taskDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetailTitle;

  /// No description provided for @taskCopyLinkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy task link'**
  String get taskCopyLinkTooltip;

  /// No description provided for @taskLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Task link copied.'**
  String get taskLinkCopied;

  /// No description provided for @taskSaveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get taskSaveChangesBtn;

  /// No description provided for @taskSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Task saved.'**
  String get taskSavedToast;

  /// No description provided for @taskLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load task details.'**
  String get taskLoadFailed;

  /// No description provided for @taskDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get taskDiscardTitle;

  /// No description provided for @taskDiscardMsg.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes will be lost.'**
  String get taskDiscardMsg;

  /// No description provided for @taskDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get taskDiscardConfirm;

  /// No description provided for @taskDiscardCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get taskDiscardCancel;

  /// No description provided for @taskExternalUpdateBanner.
  ///
  /// In en, this message translates to:
  /// **'Task updated remotely (v{version}). Reload to see the latest version.'**
  String taskExternalUpdateBanner(int version);

  /// No description provided for @taskCompletedToast.
  ///
  /// In en, this message translates to:
  /// **'Completed \"{title}\"'**
  String taskCompletedToast(String title);

  /// No description provided for @taskUndoBtn.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taskUndoBtn;

  /// No description provided for @taskLockedToast.
  ///
  /// In en, this message translates to:
  /// **'Locked \"{title}\".'**
  String taskLockedToast(String title);

  /// No description provided for @taskUnlockedToast.
  ///
  /// In en, this message translates to:
  /// **'Set \"{title}\" to negotiable.'**
  String taskUnlockedToast(String title);

  /// No description provided for @taskAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Accepted \"{title}\".'**
  String taskAcceptedToast(String title);

  /// No description provided for @taskDeclinedToast.
  ///
  /// In en, this message translates to:
  /// **'Declined \"{title}\" and notified sender.'**
  String taskDeclinedToast(String title);

  /// No description provided for @taskAckCancelToast.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged cancellation for \"{title}\".'**
  String taskAckCancelToast(String title);

  /// No description provided for @taskActionComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get taskActionComplete;

  /// No description provided for @taskActionUndoComplete.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get taskActionUndoComplete;

  /// No description provided for @taskActionNegotiate.
  ///
  /// In en, this message translates to:
  /// **'Propose Change'**
  String get taskActionNegotiate;

  /// No description provided for @taskActionCannotDecline.
  ///
  /// In en, this message translates to:
  /// **'Cannot decline'**
  String get taskActionCannotDecline;

  /// No description provided for @taskDeclineBlockedDefault.
  ///
  /// In en, this message translates to:
  /// **'Direct decline is disabled by workspace permissions.'**
  String get taskDeclineBlockedDefault;

  /// No description provided for @taskActionReschedule.
  ///
  /// In en, this message translates to:
  /// **'Request reschedule'**
  String get taskActionReschedule;

  /// No description provided for @taskRescheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Explain the conflict or requested delay...'**
  String get taskRescheduleHint;

  /// No description provided for @taskActionRelay.
  ///
  /// In en, this message translates to:
  /// **'Complete & relay'**
  String get taskActionRelay;

  /// No description provided for @taskActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskActionCancel;

  /// No description provided for @taskCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this task?'**
  String get taskCancelTitle;

  /// No description provided for @taskCancelMsg.
  ///
  /// In en, this message translates to:
  /// **'The assignee will be notified and the task will leave active schedules.'**
  String get taskCancelMsg;

  /// No description provided for @taskCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskCancelConfirm;

  /// No description provided for @taskCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep task'**
  String get taskCancelKeep;

  /// No description provided for @taskDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline \"{title}\"'**
  String taskDeclineTitle(String title);

  /// No description provided for @taskDeclineReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional; returns task to sender)'**
  String get taskDeclineReasonLabel;

  /// No description provided for @taskDeclineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get taskDeclineConfirm;

  /// No description provided for @taskRelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete & relay next step'**
  String get taskRelayTitle;

  /// No description provided for @taskRelayAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Relay to'**
  String get taskRelayAssigneeLabel;

  /// No description provided for @taskRelayNextTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Follow-up task title'**
  String get taskRelayNextTitleLabel;

  /// No description provided for @taskRelayTitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a follow-up task title.'**
  String get taskRelayTitleEmpty;

  /// No description provided for @taskRelayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Complete & relay'**
  String get taskRelayConfirm;

  /// No description provided for @taskStepsSection.
  ///
  /// In en, this message translates to:
  /// **'Steps (up to 3)'**
  String get taskStepsSection;

  /// No description provided for @taskStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {index}'**
  String taskStepLabel(int index);

  /// No description provided for @taskStepHint.
  ///
  /// In en, this message translates to:
  /// **'Add a step...'**
  String get taskStepHint;

  /// No description provided for @taskStepAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get taskStepAddTooltip;

  /// No description provided for @taskStepTooLong.
  ///
  /// In en, this message translates to:
  /// **'Each step must be 25 characters or fewer.'**
  String get taskStepTooLong;

  /// No description provided for @taskTitleInvalid.
  ///
  /// In en, this message translates to:
  /// **'Title is required and must be up to {max} characters.'**
  String taskTitleInvalid(int max);

  /// No description provided for @taskPendingDiffTitle.
  ///
  /// In en, this message translates to:
  /// **'Substantive changes - review before confirming'**
  String get taskPendingDiffTitle;

  /// No description provided for @taskScheduleSection.
  ///
  /// In en, this message translates to:
  /// **'Schedule & ripple preview'**
  String get taskScheduleSection;

  /// No description provided for @taskDepsSection.
  ///
  /// In en, this message translates to:
  /// **'Dependencies ({count})'**
  String taskDepsSection(int count);

  /// No description provided for @taskDepsAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add dependency'**
  String get taskDepsAddBtn;

  /// No description provided for @taskDepsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No dependencies.'**
  String get taskDepsEmpty;

  /// No description provided for @taskDepsFallback.
  ///
  /// In en, this message translates to:
  /// **'Dependency ({id})'**
  String taskDepsFallback(String id);

  /// No description provided for @taskDepsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add dependency'**
  String get taskDepsDialogTitle;

  /// No description provided for @taskDepsDialogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other tasks in this workspace.'**
  String get taskDepsDialogEmpty;

  /// No description provided for @taskHandoffSection.
  ///
  /// In en, this message translates to:
  /// **'Assignee & handoff'**
  String get taskHandoffSection;

  /// No description provided for @taskHandoffSelect.
  ///
  /// In en, this message translates to:
  /// **'Select member'**
  String get taskHandoffSelect;

  /// No description provided for @taskHandoffRadar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active task} other{{count} active tasks}}'**
  String taskHandoffRadar(int count);

  /// No description provided for @taskHandoffRadarSlot.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active task} other{{count} active tasks}} · Next slot {time}'**
  String taskHandoffRadarSlot(int count, String time);

  /// No description provided for @taskHandoffSelected.
  ///
  /// In en, this message translates to:
  /// **'Target member selected.'**
  String get taskHandoffSelected;

  /// No description provided for @taskHandoffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Handoff'**
  String get taskHandoffConfirm;

  /// No description provided for @taskMissingSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing info'**
  String get taskMissingSlotsTitle;

  /// No description provided for @taskSlotRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested from sender'**
  String get taskSlotRequested;

  /// No description provided for @taskSlotMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get taskSlotMissing;

  /// No description provided for @taskSlotRequestBtn.
  ///
  /// In en, this message translates to:
  /// **'Request info'**
  String get taskSlotRequestBtn;

  /// No description provided for @taskSlotFillBtn.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get taskSlotFillBtn;

  /// No description provided for @taskSlotFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill: {label}'**
  String taskSlotFillTitle(String label);

  /// No description provided for @taskSlotFillHint.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}...'**
  String taskSlotFillHint(String label);

  /// No description provided for @taskSlotSaveAsFact.
  ///
  /// In en, this message translates to:
  /// **'Also save as a project fact'**
  String get taskSlotSaveAsFact;

  /// No description provided for @taskLinkedFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked project facts'**
  String get taskLinkedFactsTitle;

  /// No description provided for @taskFactAckBtn.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get taskFactAckBtn;

  /// No description provided for @taskNegSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Negotiations & declines ({count})'**
  String taskNegSectionTitle(int count);

  /// No description provided for @taskNegCancelMsg.
  ///
  /// In en, this message translates to:
  /// **'The task will be marked cancelled and removed from active schedules.'**
  String get taskNegCancelMsg;

  /// No description provided for @taskNegKindDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get taskNegKindDecline;

  /// No description provided for @taskNegKindProposal.
  ///
  /// In en, this message translates to:
  /// **'Proposal'**
  String get taskNegKindProposal;

  /// No description provided for @taskNegRawMessage.
  ///
  /// In en, this message translates to:
  /// **'Original note: {text}'**
  String taskNegRawMessage(String text);

  /// No description provided for @taskNegLeaderReply.
  ///
  /// In en, this message translates to:
  /// **'Reply: {text}'**
  String taskNegLeaderReply(String text);

  /// No description provided for @taskNegDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Propose Change'**
  String get taskNegDialogTitle;

  /// No description provided for @taskNegPresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get taskNegPresetsLabel;

  /// No description provided for @taskNegStanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Request type'**
  String get taskNegStanceLabel;

  /// No description provided for @taskNegStanceTime.
  ///
  /// In en, this message translates to:
  /// **'Time / duration'**
  String get taskNegStanceTime;

  /// No description provided for @taskNegStanceDeliverable.
  ///
  /// In en, this message translates to:
  /// **'Deliverable'**
  String get taskNegStanceDeliverable;

  /// No description provided for @taskNegStanceReassign.
  ///
  /// In en, this message translates to:
  /// **'Reassign'**
  String get taskNegStanceReassign;

  /// No description provided for @taskNegStanceCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskNegStanceCancel;

  /// No description provided for @taskNegRawLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get taskNegRawLabel;

  /// No description provided for @taskNegRawHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the conflict, preferred time, or requested change...'**
  String get taskNegRawHint;

  /// No description provided for @taskNegSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary for sender (optional)'**
  String get taskNegSummaryLabel;

  /// No description provided for @taskNegPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick proposed time'**
  String get taskNegPickTime;

  /// No description provided for @taskNegDeliverableLabel.
  ///
  /// In en, this message translates to:
  /// **'Proposed deliverable'**
  String get taskNegDeliverableLabel;

  /// No description provided for @taskNegAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggest reassign to (optional)'**
  String get taskNegAssigneeLabel;

  /// No description provided for @taskNegErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter negotiation details or a summary.'**
  String get taskNegErrEmpty;

  /// No description provided for @taskNegErrRawLen.
  ///
  /// In en, this message translates to:
  /// **'Details must be 800 characters or fewer.'**
  String get taskNegErrRawLen;

  /// No description provided for @taskNegErrSummaryLen.
  ///
  /// In en, this message translates to:
  /// **'Summary must be 240 characters or fewer.'**
  String get taskNegErrSummaryLen;

  /// No description provided for @taskNegSentToast.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent.'**
  String get taskNegSentToast;

  /// No description provided for @taskNegSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Propose Change'**
  String get taskNegSubmitBtn;

  /// No description provided for @taskAttSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachments ({count}/{max})'**
  String taskAttSectionTitle(int count, int max);

  /// No description provided for @taskAttLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Max {size} per file'**
  String taskAttLimitHint(String size);

  /// No description provided for @taskAttLimitHintWithStorage.
  ///
  /// In en, this message translates to:
  /// **'Max {size} per file · Used {used} / {total}'**
  String taskAttLimitHintWithStorage(String size, String used, String total);

  /// No description provided for @taskAttUploadBtn.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get taskAttUploadBtn;

  /// No description provided for @taskAttUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get taskAttUploading;

  /// No description provided for @taskAttLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get taskAttLimitReached;

  /// No description provided for @taskAttLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load attachments. Retry.'**
  String get taskAttLoadFailed;

  /// No description provided for @taskAttEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attachments.'**
  String get taskAttEmpty;

  /// No description provided for @taskAttDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete attachment?'**
  String get taskAttDeleteTitle;

  /// No description provided for @taskAttDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" cannot be recovered after deletion.'**
  String taskAttDeleteMsg(String name);

  /// No description provided for @taskAttMaxCountToast.
  ///
  /// In en, this message translates to:
  /// **'Max {max} attachments per task. Remove one first.'**
  String taskAttMaxCountToast(int max);

  /// No description provided for @taskAttEmptyFileToast.
  ///
  /// In en, this message translates to:
  /// **'Selected file is empty.'**
  String get taskAttEmptyFileToast;

  /// No description provided for @taskAttUploadedToast.
  ///
  /// In en, this message translates to:
  /// **'Uploaded \"{name}\".'**
  String taskAttUploadedToast(String name);

  /// No description provided for @taskAttSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{name}\".'**
  String taskAttSavedToast(String name);

  /// No description provided for @taskAttSaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get taskAttSaveTooltip;

  /// No description provided for @taskAttPreviewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get taskAttPreviewTooltip;

  /// No description provided for @taskAttPlanFileLimitDetail.
  ///
  /// In en, this message translates to:
  /// **'File exceeds your plan limit (max {size}). Compress the file or upgrade.'**
  String taskAttPlanFileLimitDetail(String size);

  /// No description provided for @taskAttPlanStorageLimitDetail.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage ({size} limit). Remove old attachments or upgrade.'**
  String taskAttPlanStorageLimitDetail(String size);

  /// No description provided for @taskHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Source & activity log'**
  String get taskHistoryTitle;

  /// No description provided for @taskHistoryManual.
  ///
  /// In en, this message translates to:
  /// **'Created manually'**
  String get taskHistoryManual;

  /// No description provided for @auditCreate.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get auditCreate;

  /// No description provided for @auditPatch.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get auditPatch;

  /// No description provided for @auditAccept.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get auditAccept;

  /// No description provided for @auditDecline.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get auditDecline;

  /// No description provided for @auditRequestReschedule.
  ///
  /// In en, this message translates to:
  /// **'Requested reschedule'**
  String get auditRequestReschedule;

  /// No description provided for @auditComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get auditComplete;

  /// No description provided for @auditUndoComplete.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get auditUndoComplete;

  /// No description provided for @auditHandoff.
  ///
  /// In en, this message translates to:
  /// **'Handed off'**
  String get auditHandoff;

  /// No description provided for @auditCompleteAndRelay.
  ///
  /// In en, this message translates to:
  /// **'Completed & relayed'**
  String get auditCompleteAndRelay;

  /// No description provided for @auditToggleRigidity.
  ///
  /// In en, this message translates to:
  /// **'Toggled lock'**
  String get auditToggleRigidity;

  /// No description provided for @auditCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get auditCancel;

  /// No description provided for @auditAckCancel.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged cancellation'**
  String get auditAckCancel;

  /// No description provided for @auditUnassignRemoved.
  ///
  /// In en, this message translates to:
  /// **'Unassigned (member removed)'**
  String get auditUnassignRemoved;

  /// No description provided for @auditFillSlot.
  ///
  /// In en, this message translates to:
  /// **'Filled missing info'**
  String get auditFillSlot;

  /// No description provided for @auditRequestSlotFill.
  ///
  /// In en, this message translates to:
  /// **'Requested info'**
  String get auditRequestSlotFill;

  /// No description provided for @auditNegSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Proposal submitted'**
  String get auditNegSubmitted;

  /// No description provided for @auditNegAccept.
  ///
  /// In en, this message translates to:
  /// **'Proposal accepted'**
  String get auditNegAccept;

  /// No description provided for @auditNegCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter-proposed'**
  String get auditNegCounter;

  /// No description provided for @auditNegReject.
  ///
  /// In en, this message translates to:
  /// **'Kept original'**
  String get auditNegReject;

  /// No description provided for @auditNegReassign.
  ///
  /// In en, this message translates to:
  /// **'Reassigned'**
  String get auditNegReassign;

  /// No description provided for @auditNegRelease.
  ///
  /// In en, this message translates to:
  /// **'Moved to unassigned'**
  String get auditNegRelease;

  /// No description provided for @auditNegCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancelled via negotiation'**
  String get auditNegCancel;

  /// No description provided for @auditAttAdded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded attachment'**
  String get auditAttAdded;

  /// No description provided for @auditAttRemoved.
  ///
  /// In en, this message translates to:
  /// **'Deleted attachment'**
  String get auditAttRemoved;

  /// No description provided for @billingDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing disabled'**
  String get billingDisabledTitle;

  /// No description provided for @billingDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This OnCue server does not enable billing. All standard features are available.'**
  String get billingDisabledSubtitle;

  /// No description provided for @billingRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get billingRefreshTooltip;

  /// No description provided for @billingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load billing details.'**
  String get billingLoadFailed;

  /// No description provided for @billingReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan & quota details'**
  String get billingReadOnlyTitle;

  /// No description provided for @billingReadOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'This client shows your current plan and quotas only. Manage plans or invoices in your browser under Settings > Plans & billing.'**
  String get billingReadOnlyBody;

  /// No description provided for @billingReadOnlyServer.
  ///
  /// In en, this message translates to:
  /// **'Server: {url}'**
  String billingReadOnlyServer(String url);

  /// No description provided for @billingPendingNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending order. Complete or wait for expiry before starting a new one (max 5).} other{{count} pending orders. Complete or wait for expiry before starting a new one (max 5).}}'**
  String billingPendingNotice(int count);

  /// No description provided for @billingCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billingCycleMonthly;

  /// No description provided for @billingCycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get billingCycleYearly;

  /// No description provided for @billingPerMonth.
  ///
  /// In en, this message translates to:
  /// **'mo'**
  String get billingPerMonth;

  /// No description provided for @billingPerYear.
  ///
  /// In en, this message translates to:
  /// **'yr'**
  String get billingPerYear;

  /// No description provided for @billingSandboxTag.
  ///
  /// In en, this message translates to:
  /// **' (Sandbox)'**
  String get billingSandboxTag;

  /// No description provided for @billingCurrencyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this currency'**
  String get billingCurrencyUnavailable;

  /// No description provided for @billingCurrentPlanBadge.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get billingCurrentPlanBadge;

  /// No description provided for @billingCurrentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get billingCurrentActive;

  /// No description provided for @billingDefaultPlan.
  ///
  /// In en, this message translates to:
  /// **'Default plan'**
  String get billingDefaultPlan;

  /// No description provided for @billingOrdering.
  ///
  /// In en, this message translates to:
  /// **'Creating order...'**
  String get billingOrdering;

  /// No description provided for @billingNoChannelBtn.
  ///
  /// In en, this message translates to:
  /// **'Online payment unavailable'**
  String get billingNoChannelBtn;

  /// No description provided for @billingDowngradeBlockedBtn.
  ///
  /// In en, this message translates to:
  /// **'Higher tier active'**
  String get billingDowngradeBlockedBtn;

  /// No description provided for @billingDowngradeBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'Cannot downgrade directly while a higher-tier plan is active.'**
  String get billingDowngradeBlockedNote;

  /// No description provided for @billingRenewBtn.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get billingRenewBtn;

  /// No description provided for @billingSubscribeBtn.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get billingSubscribeBtn;

  /// No description provided for @billingNoChannelToast.
  ///
  /// In en, this message translates to:
  /// **'No payment channel supports this currency. Contact an admin.'**
  String get billingNoChannelToast;

  /// No description provided for @billingUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Plan or payment status updated.'**
  String get billingUpdatedToast;

  /// No description provided for @billingOrderPaidMsg.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Plan is active.'**
  String get billingOrderPaidMsg;

  /// No description provided for @billingOrderStatusMsg.
  ///
  /// In en, this message translates to:
  /// **'Order status: {status}'**
  String billingOrderStatusMsg(String status);

  /// No description provided for @billingOrderCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to check order status. Try again.'**
  String get billingOrderCheckFailed;

  /// No description provided for @billingCheckoutPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid · {plan}'**
  String billingCheckoutPaidTitle(String plan);

  /// No description provided for @billingCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'{status} · {plan} ({amount})'**
  String billingCheckoutTitle(String status, String plan, String amount);

  /// No description provided for @billingCheckoutOrderLine.
  ///
  /// In en, this message translates to:
  /// **'Order {orderId} · {status}'**
  String billingCheckoutOrderLine(String orderId, String status);

  /// No description provided for @billingQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan to pay. Status updates automatically.'**
  String get billingQrHint;

  /// No description provided for @billingChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get billingChecking;

  /// No description provided for @billingRefreshPayment.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get billingRefreshPayment;

  /// No description provided for @billingRefreshAfterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid? Refresh status'**
  String get billingRefreshAfterPaid;

  /// No description provided for @billingOpenCheckout.
  ///
  /// In en, this message translates to:
  /// **'Open checkout'**
  String get billingOpenCheckout;

  /// No description provided for @billingCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy payment link'**
  String get billingCopyCode;

  /// No description provided for @billingCopiedCode.
  ///
  /// In en, this message translates to:
  /// **'Payment link copied.'**
  String get billingCopiedCode;

  /// No description provided for @billingQrExpiredOverlay.
  ///
  /// In en, this message translates to:
  /// **'QR code expired\nStart a new order'**
  String get billingQrExpiredOverlay;

  /// No description provided for @billingQrExpired.
  ///
  /// In en, this message translates to:
  /// **'Order QR code expired'**
  String get billingQrExpired;

  /// No description provided for @billingQrRemaining.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String billingQrRemaining(String time);

  /// No description provided for @billingSubActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get billingSubActive;

  /// No description provided for @billingSubPastDue.
  ///
  /// In en, this message translates to:
  /// **'Grace period'**
  String get billingSubPastDue;

  /// No description provided for @billingSubExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired (Free)'**
  String get billingSubExpired;

  /// No description provided for @billingSubTrialing.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get billingSubTrialing;

  /// No description provided for @billingSubCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get billingSubCanceled;

  /// No description provided for @billingValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String billingValidUntil(String date);

  /// No description provided for @billingContact.
  ///
  /// In en, this message translates to:
  /// **'Billing contact: {email}'**
  String billingContact(String email);

  /// No description provided for @billingQuotaAi.
  ///
  /// In en, this message translates to:
  /// **'Daily AI calls'**
  String get billingQuotaAi;

  /// No description provided for @billingQuotaMembers.
  ///
  /// In en, this message translates to:
  /// **'Max workspace members'**
  String get billingQuotaMembers;

  /// No description provided for @billingQuotaFile.
  ///
  /// In en, this message translates to:
  /// **'Max file size'**
  String get billingQuotaFile;

  /// No description provided for @billingQuotaStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage used'**
  String get billingQuotaStorage;

  /// No description provided for @billingQuotaMembersVal.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String billingQuotaMembersVal(int count);

  /// No description provided for @billingOrderHistory.
  ///
  /// In en, this message translates to:
  /// **'Orders ({count})'**
  String billingOrderHistory(int count);

  /// No description provided for @billingRefundedAmount.
  ///
  /// In en, this message translates to:
  /// **'Refunded {amount}'**
  String billingRefundedAmount(String amount);

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get orderStatusPaid;

  /// No description provided for @orderStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get orderStatusFailed;

  /// No description provided for @orderStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get orderStatusExpired;

  /// No description provided for @orderStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderStatusRefunded;

  /// No description provided for @orderStatusCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get orderStatusCanceled;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open OnCue'**
  String get trayOpen;

  /// No description provided for @trayUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread ({count})'**
  String trayUnread(int count);

  /// No description provided for @traySchedule.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get traySchedule;

  /// No description provided for @trayInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get trayInbox;

  /// No description provided for @traySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get traySettings;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit OnCue'**
  String get trayQuit;

  /// No description provided for @trayTooltipUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{OnCue · 1 unread notification} other{OnCue · {count} unread notifications}}'**
  String trayTooltipUnread(int count);

  /// No description provided for @trayTooltipConnected.
  ///
  /// In en, this message translates to:
  /// **'OnCue · Live'**
  String get trayTooltipConnected;

  /// No description provided for @trayTooltipConnecting.
  ///
  /// In en, this message translates to:
  /// **'OnCue · Connecting'**
  String get trayTooltipConnecting;

  /// No description provided for @trayTooltipReconnecting.
  ///
  /// In en, this message translates to:
  /// **'OnCue · Reconnecting'**
  String get trayTooltipReconnecting;

  /// No description provided for @trayTooltipRateLimited.
  ///
  /// In en, this message translates to:
  /// **'OnCue · Limit reached'**
  String get trayTooltipRateLimited;

  /// No description provided for @trayTooltipOffline.
  ///
  /// In en, this message translates to:
  /// **'OnCue · Offline'**
  String get trayTooltipOffline;

  /// No description provided for @reminderDueBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Starts at {time} (1 min reminder)} other{Starts at {time} ({minutes} min reminder)}}'**
  String reminderDueBody(String time, int minutes);

  /// No description provided for @reminderDueChannelName.
  ///
  /// In en, this message translates to:
  /// **'Schedule reminders'**
  String get reminderDueChannelName;

  /// No description provided for @reminderDueChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Local reminders before scheduled tasks start.'**
  String get reminderDueChannelDesc;

  /// No description provided for @reminderLiveChannelName.
  ///
  /// In en, this message translates to:
  /// **'Live notifications'**
  String get reminderLiveChannelName;

  /// No description provided for @reminderLiveChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Task updates, billing, and system notifications.'**
  String get reminderLiveChannelDesc;

  /// No description provided for @reminderTestTitle.
  ///
  /// In en, this message translates to:
  /// **'OnCue test notification'**
  String get reminderTestTitle;

  /// No description provided for @reminderTestBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are working. Task and collaboration alerts arrive here.'**
  String get reminderTestBody;

  /// No description provided for @androidSyncForegroundText.
  ///
  /// In en, this message translates to:
  /// **'Syncing schedule reminders'**
  String get androidSyncForegroundText;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @desktopPrefs.
  ///
  /// In en, this message translates to:
  /// **'Schedule preferences'**
  String get desktopPrefs;

  /// No description provided for @desktopAI.
  ///
  /// In en, this message translates to:
  /// **'AI service'**
  String get desktopAI;

  /// No description provided for @desktopDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get desktopDeveloper;

  /// No description provided for @desktopAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & security'**
  String get desktopAccount;

  /// No description provided for @desktopDevice.
  ///
  /// In en, this message translates to:
  /// **'Device & sync'**
  String get desktopDevice;

  /// No description provided for @desktopRound.
  ///
  /// In en, this message translates to:
  /// **'Round {count}'**
  String desktopRound(Object count);

  /// No description provided for @desktopRebalancePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only free/busy slots are shared; details stay private.'**
  String get desktopRebalancePrivacy;

  /// No description provided for @desktopFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback: {reason}'**
  String desktopFeedback(Object reason);

  /// No description provided for @desktopRebalancePending.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent. Waiting for the requesting team...'**
  String get desktopRebalancePending;

  /// No description provided for @desktopReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get desktopReason;

  /// No description provided for @desktopAssignedBy.
  ///
  /// In en, this message translates to:
  /// **'Assigned by {name}'**
  String desktopAssignedBy(Object name);

  /// No description provided for @desktopHandoffFrom.
  ///
  /// In en, this message translates to:
  /// **'Handed off by {name}'**
  String desktopHandoffFrom(Object name);

  /// No description provided for @desktopCategoryRead.
  ///
  /// In en, this message translates to:
  /// **'Mark tab read'**
  String get desktopCategoryRead;

  /// No description provided for @desktopUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String desktopUnread(Object count);

  /// No description provided for @desktopSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get desktopSecurity;

  /// No description provided for @desktopCategorySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get desktopCategorySchedule;

  /// No description provided for @desktopCategorySystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get desktopCategorySystem;

  /// No description provided for @desktopOpenTask.
  ///
  /// In en, this message translates to:
  /// **'Open task'**
  String get desktopOpenTask;

  /// No description provided for @desktopOpenInbox.
  ///
  /// In en, this message translates to:
  /// **'Open Inbox'**
  String get desktopOpenInbox;

  /// No description provided for @desktopOpenFacts.
  ///
  /// In en, this message translates to:
  /// **'View Project Facts'**
  String get desktopOpenFacts;

  /// No description provided for @desktopOpenAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & security'**
  String get desktopOpenAccount;

  /// No description provided for @desktopLocked.
  ///
  /// In en, this message translates to:
  /// **'Manually locked: {fields}'**
  String desktopLocked(Object fields);

  /// No description provided for @desktopUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get desktopUnlock;

  /// No description provided for @desktopQuickTime.
  ///
  /// In en, this message translates to:
  /// **'Quick:'**
  String get desktopQuickTime;

  /// No description provided for @desktopPlusHour.
  ///
  /// In en, this message translates to:
  /// **'Push +1h'**
  String get desktopPlusHour;

  /// No description provided for @desktopVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get desktopVerified;

  /// No description provided for @desktopUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email unverified'**
  String get desktopUnverified;

  /// No description provided for @desktopProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile & account'**
  String get desktopProfile;

  /// No description provided for @desktopJoinLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to review \"{scope}\"'**
  String desktopJoinLogin(Object scope);

  /// No description provided for @desktopJoinRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account & bind invite'**
  String get desktopJoinRegister;

  /// No description provided for @desktopVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'Email verification is required after signing up.'**
  String get desktopVerifyNote;

  /// No description provided for @notifKindDueSoonWorker.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get notifKindDueSoonWorker;

  /// No description provided for @notifKindDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get notifKindDueSoon;

  /// No description provided for @notifKindTaskDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get notifKindTaskDueSoon;

  /// No description provided for @notifKindTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get notifKindTaskCreated;

  /// No description provided for @notifKindTaskAssigned.
  ///
  /// In en, this message translates to:
  /// **'Task assigned'**
  String get notifKindTaskAssigned;

  /// No description provided for @notifKindTaskAccepted.
  ///
  /// In en, this message translates to:
  /// **'Task accepted'**
  String get notifKindTaskAccepted;

  /// No description provided for @notifKindTaskDeclined.
  ///
  /// In en, this message translates to:
  /// **'Task declined'**
  String get notifKindTaskDeclined;

  /// No description provided for @notifKindTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get notifKindTaskCompleted;

  /// No description provided for @notifKindTaskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Task cancelled'**
  String get notifKindTaskCancelled;

  /// No description provided for @notifKindTaskUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Task unlocked'**
  String get notifKindTaskUnlocked;

  /// No description provided for @notifKindTaskSlotRequested.
  ///
  /// In en, this message translates to:
  /// **'Info requested'**
  String get notifKindTaskSlotRequested;

  /// No description provided for @notifKindTaskNegotiationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Change proposed'**
  String get notifKindTaskNegotiationSubmitted;

  /// No description provided for @notifKindTaskNegotiationResolved.
  ///
  /// In en, this message translates to:
  /// **'Proposal resolved'**
  String get notifKindTaskNegotiationResolved;

  /// No description provided for @notifKindFactDefinitionChanged.
  ///
  /// In en, this message translates to:
  /// **'Fact definition updated'**
  String get notifKindFactDefinitionChanged;

  /// No description provided for @notifKindRebalanceRequested.
  ///
  /// In en, this message translates to:
  /// **'Schedule rebalance'**
  String get notifKindRebalanceRequested;

  /// No description provided for @notifKindRebalanceResolved.
  ///
  /// In en, this message translates to:
  /// **'Rebalance resolved'**
  String get notifKindRebalanceResolved;

  /// No description provided for @notifKindPlatformNotice.
  ///
  /// In en, this message translates to:
  /// **'System notice'**
  String get notifKindPlatformNotice;

  /// No description provided for @notifKindTaskNegotiation.
  ///
  /// In en, this message translates to:
  /// **'Negotiation update'**
  String get notifKindTaskNegotiation;

  /// No description provided for @notifKindRebalance.
  ///
  /// In en, this message translates to:
  /// **'Schedule rebalance'**
  String get notifKindRebalance;

  /// No description provided for @notifKindFactUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project facts updated'**
  String get notifKindFactUpdated;

  /// No description provided for @notifKindSlotRequest.
  ///
  /// In en, this message translates to:
  /// **'Info requested'**
  String get notifKindSlotRequest;

  /// No description provided for @notifKindAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get notifKindAnnouncement;

  /// No description provided for @wsActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get wsActiveBadge;

  /// No description provided for @wsAliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases: {aliases}'**
  String wsAliases(Object aliases);

  /// No description provided for @wsJoinNew.
  ///
  /// In en, this message translates to:
  /// **'Add as new member'**
  String get wsJoinNew;

  /// No description provided for @wsTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Replace unclaimed \"{name}\"'**
  String wsTakeOver(Object name);

  /// No description provided for @desktopOnce.
  ///
  /// In en, this message translates to:
  /// **'Save this now. It will only be shown once.'**
  String get desktopOnce;

  /// No description provided for @desktopEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get desktopEmpty;

  /// No description provided for @desktopLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings'**
  String get desktopLoadError;

  /// No description provided for @desktopModel.
  ///
  /// In en, this message translates to:
  /// **'Default model'**
  String get desktopModel;

  /// No description provided for @desktopPlanningModel.
  ///
  /// In en, this message translates to:
  /// **'Planning model'**
  String get desktopPlanningModel;

  /// No description provided for @desktopNegotiationModel.
  ///
  /// In en, this message translates to:
  /// **'Negotiation model'**
  String get desktopNegotiationModel;

  /// No description provided for @desktopKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get desktopKey;

  /// No description provided for @desktopConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to {model} in {latency} ms'**
  String desktopConnected(Object latency, Object model);

  /// No description provided for @desktopResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the personal connection and restore the server default?'**
  String get desktopResetConfirm;

  /// No description provided for @desktopInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get desktopInactive;

  /// No description provided for @desktopActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get desktopActive;

  /// No description provided for @desktopRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke this token? Clients using it will lose access.'**
  String get desktopRevoke;

  /// No description provided for @desktopRemoveHook.
  ///
  /// In en, this message translates to:
  /// **'Remove this webhook subscription?'**
  String get desktopRemoveHook;

  /// No description provided for @desktopReplayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Resend this event to the subscribed endpoint?'**
  String get desktopReplayConfirm;

  /// No description provided for @desktopAIQuota.
  ///
  /// In en, this message translates to:
  /// **'AI & quota'**
  String get desktopAIQuota;

  /// No description provided for @desktopPlan.
  ///
  /// In en, this message translates to:
  /// **'Plans & billing'**
  String get desktopPlan;

  /// No description provided for @desktopGovHeading.
  ///
  /// In en, this message translates to:
  /// **'Member permissions'**
  String get desktopGovHeading;

  /// No description provided for @desktopGovReadonlyHint.
  ///
  /// In en, this message translates to:
  /// **'Only owners and admins can edit'**
  String get desktopGovReadonlyHint;

  /// No description provided for @desktopGovModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Collaboration structure'**
  String get desktopGovModeLabel;

  /// No description provided for @desktopGovModeFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat team'**
  String get desktopGovModeFlat;

  /// No description provided for @desktopGovModeHierarchical.
  ///
  /// In en, this message translates to:
  /// **'Hierarchical'**
  String get desktopGovModeHierarchical;

  /// No description provided for @desktopGovDeclineLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow members to decline tasks assigned by leads'**
  String get desktopGovDeclineLabel;

  /// No description provided for @desktopGovDeclineHint.
  ///
  /// In en, this message translates to:
  /// **'When off, members must use Propose Change instead of declining directly.'**
  String get desktopGovDeclineHint;

  /// No description provided for @desktopGovAssignLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow members to assign or hand off tasks to others'**
  String get desktopGovAssignLabel;

  /// No description provided for @desktopGovAssignHint.
  ///
  /// In en, this message translates to:
  /// **'When off, only owners and admins can assign tasks to other members.'**
  String get desktopGovAssignHint;

  /// No description provided for @desktopGovCancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow members to cancel tasks created by leads'**
  String get desktopGovCancelLabel;

  /// No description provided for @desktopGovCancelHint.
  ///
  /// In en, this message translates to:
  /// **'When off, only the creator or admins can cancel; assignees can propose cancelling.'**
  String get desktopGovCancelHint;

  /// No description provided for @desktopMembersShadowNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'New member name'**
  String get desktopMembersShadowNamePlaceholder;

  /// No description provided for @desktopMembersShadowAliasPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Aliases (comma-separated, optional)'**
  String get desktopMembersShadowAliasPlaceholder;

  /// No description provided for @desktopMembersAddShadowBtn.
  ///
  /// In en, this message translates to:
  /// **'Add unclaimed'**
  String get desktopMembersAddShadowBtn;

  /// No description provided for @desktopMembersShadowAdded.
  ///
  /// In en, this message translates to:
  /// **'Unclaimed member added.'**
  String get desktopMembersShadowAdded;

  /// No description provided for @desktopLinksHeading.
  ///
  /// In en, this message translates to:
  /// **'Cross-workspace visibility'**
  String get desktopLinksHeading;

  /// No description provided for @desktopLinksTierShared.
  ///
  /// In en, this message translates to:
  /// **'Full schedule details'**
  String get desktopLinksTierShared;

  /// No description provided for @desktopLinksTierScoped.
  ///
  /// In en, this message translates to:
  /// **'Free/busy only (hidden details)'**
  String get desktopLinksTierScoped;

  /// No description provided for @desktopLinksTierFederated.
  ///
  /// In en, this message translates to:
  /// **'Key milestones only'**
  String get desktopLinksTierFederated;

  /// No description provided for @desktopLinksTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'To workspace'**
  String get desktopLinksTargetLabel;

  /// No description provided for @desktopLinksTargetPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose workspace...'**
  String get desktopLinksTargetPlaceholder;

  /// No description provided for @desktopLinksVisibilityAria.
  ///
  /// In en, this message translates to:
  /// **'Visibility tier'**
  String get desktopLinksVisibilityAria;

  /// No description provided for @desktopLinksSaveRule.
  ///
  /// In en, this message translates to:
  /// **'Save rule'**
  String get desktopLinksSaveRule;

  /// No description provided for @desktopLinksSaved.
  ///
  /// In en, this message translates to:
  /// **'Sharing rule updated.'**
  String get desktopLinksSaved;

  /// No description provided for @desktopLinksBridgesHeading.
  ///
  /// In en, this message translates to:
  /// **'External collaboration links'**
  String get desktopLinksBridgesHeading;

  /// No description provided for @desktopLinksBridgePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Design agency - final handoff'**
  String get desktopLinksBridgePlaceholder;

  /// No description provided for @desktopLinksCreateBridge.
  ///
  /// In en, this message translates to:
  /// **'Create token'**
  String get desktopLinksCreateBridge;

  /// No description provided for @desktopLinksBridgeSecretFmt.
  ///
  /// In en, this message translates to:
  /// **'Bridge ID: {id} | Token: {token}'**
  String desktopLinksBridgeSecretFmt(Object id, Object token);

  /// No description provided for @desktopAiBadgeByok.
  ///
  /// In en, this message translates to:
  /// **'Ready · Custom'**
  String get desktopAiBadgeByok;

  /// No description provided for @desktopAiBadgeManaged.
  ///
  /// In en, this message translates to:
  /// **'Ready · Server'**
  String get desktopAiBadgeManaged;

  /// No description provided for @desktopAiBadgeNotConfiguredServer.
  ///
  /// In en, this message translates to:
  /// **'Server not configured'**
  String get desktopAiBadgeNotConfiguredServer;

  /// No description provided for @desktopAiBadgeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get desktopAiBadgeReady;

  /// No description provided for @desktopAiBadgeUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get desktopAiBadgeUnconfigured;

  /// No description provided for @desktopAiBadgeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom endpoint'**
  String get desktopAiBadgeCustom;

  /// No description provided for @desktopAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Model requests run through the server; keys stay encrypted on the backend.'**
  String get desktopAiSubtitle;

  /// No description provided for @desktopAiConnectionMode.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get desktopAiConnectionMode;

  /// No description provided for @desktopAiServerDefault.
  ///
  /// In en, this message translates to:
  /// **'Server default'**
  String get desktopAiServerDefault;

  /// No description provided for @desktopAiByokTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom model endpoint'**
  String get desktopAiByokTitle;

  /// No description provided for @desktopAiByokDesc.
  ///
  /// In en, this message translates to:
  /// **'Use your own provider key. Clearing it restores the server default.'**
  String get desktopAiByokDesc;

  /// No description provided for @desktopAiUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'AI API base URL'**
  String get desktopAiUrlLabel;

  /// No description provided for @desktopAiApiKeyPlaceholderSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved (enter a new key to replace)'**
  String get desktopAiApiKeyPlaceholderSaved;

  /// No description provided for @desktopAiTestBtn.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get desktopAiTestBtn;

  /// No description provided for @desktopAiSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save config'**
  String get desktopAiSaveBtn;

  /// No description provided for @desktopAiSaved.
  ///
  /// In en, this message translates to:
  /// **'Custom model config saved.'**
  String get desktopAiSaved;

  /// No description provided for @desktopAiTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection test failed.'**
  String get desktopAiTestFailed;

  /// No description provided for @desktopAiResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Use server default'**
  String get desktopAiResetDefault;

  /// No description provided for @desktopAiResetDone.
  ///
  /// In en, this message translates to:
  /// **'Cleared custom config. Using server default.'**
  String get desktopAiResetDone;

  /// No description provided for @desktopAiQuotaHeading.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI usage'**
  String get desktopAiQuotaHeading;

  /// No description provided for @desktopAiQuotaUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} / {limit} used'**
  String desktopAiQuotaUsed(Object limit, Object used);

  /// No description provided for @desktopAiQuotaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} left'**
  String desktopAiQuotaRemaining(Object remaining);

  /// No description provided for @desktopAiCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get desktopAiCurrentPlan;

  /// No description provided for @desktopAiQuickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Use Quick add for deterministic scheduling without AI.'**
  String get desktopAiQuickAddHint;

  /// No description provided for @desktopDevTokensHeading.
  ///
  /// In en, this message translates to:
  /// **'Personal access & bot tokens (PAT / Bot)'**
  String get desktopDevTokensHeading;

  /// No description provided for @desktopDevTokenTypePat.
  ///
  /// In en, this message translates to:
  /// **'Personal PAT'**
  String get desktopDevTokenTypePat;

  /// No description provided for @desktopDevTokenTypeBot.
  ///
  /// In en, this message translates to:
  /// **'Webhook / IM Bot'**
  String get desktopDevTokenTypeBot;

  /// No description provided for @desktopDevTokenNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Label, e.g. CLI or sync script'**
  String get desktopDevTokenNamePlaceholder;

  /// No description provided for @desktopDevExpiryNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get desktopDevExpiryNever;

  /// No description provided for @desktopDevExpiryDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String desktopDevExpiryDays(Object days);

  /// No description provided for @desktopDevIssueBtn.
  ///
  /// In en, this message translates to:
  /// **'Create token'**
  String get desktopDevIssueBtn;

  /// No description provided for @desktopDevBotScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspaces (required for Bot; Personal Space excluded):'**
  String get desktopDevBotScopeLabel;

  /// No description provided for @desktopDevPatScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Limit workspaces (leave empty for all your workspaces):'**
  String get desktopDevPatScopeLabel;

  /// No description provided for @desktopDevShowPerms.
  ///
  /// In en, this message translates to:
  /// **'Permissions ({count})'**
  String desktopDevShowPerms(Object count);

  /// No description provided for @desktopDevNoTeamScopes.
  ///
  /// In en, this message translates to:
  /// **'No team workspaces yet. Create one first.'**
  String get desktopDevNoTeamScopes;

  /// No description provided for @desktopDevTokenCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'access token'**
  String get desktopDevTokenCopyLabel;

  /// No description provided for @desktopDevScopesPrefix.
  ///
  /// In en, this message translates to:
  /// **'Workspaces: {names}'**
  String desktopDevScopesPrefix(Object names);

  /// No description provided for @desktopDevExpiresPrefix.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String desktopDevExpiresPrefix(Object date);

  /// No description provided for @desktopDevNeverExpires.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get desktopDevNeverExpires;

  /// No description provided for @desktopDevLastUsedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Last used: {date}'**
  String desktopDevLastUsedPrefix(Object date);

  /// No description provided for @desktopDevRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get desktopDevRevoked;

  /// No description provided for @desktopDevRevokeBtn.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get desktopDevRevokeBtn;

  /// No description provided for @desktopDevRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get desktopDevRevokeConfirm;

  /// No description provided for @desktopDevWebhooksHeading.
  ///
  /// In en, this message translates to:
  /// **'Outbound webhooks (HMAC-SHA256)'**
  String get desktopDevWebhooksHeading;

  /// No description provided for @desktopDevWebhookUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Webhook URL'**
  String get desktopDevWebhookUrlLabel;

  /// No description provided for @desktopDevWebhookAdd.
  ///
  /// In en, this message translates to:
  /// **'Add webhook'**
  String get desktopDevWebhookAdd;

  /// No description provided for @desktopDevWebhookSecretLabel.
  ///
  /// In en, this message translates to:
  /// **'webhook signing secret'**
  String get desktopDevWebhookSecretLabel;

  /// No description provided for @desktopDevShowLogs.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get desktopDevShowLogs;

  /// No description provided for @desktopDevLogsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deliveries yet.'**
  String get desktopDevLogsEmpty;

  /// No description provided for @desktopDevAttemptCount.
  ///
  /// In en, this message translates to:
  /// **'{count} attempts'**
  String desktopDevAttemptCount(Object count);

  /// No description provided for @desktopDevReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get desktopDevReplay;

  /// No description provided for @desktopDevReplayed.
  ///
  /// In en, this message translates to:
  /// **'Queued for replay.'**
  String get desktopDevReplayed;

  /// No description provided for @desktopDevIcsHeading.
  ///
  /// In en, this message translates to:
  /// **'Calendar feed (.ics)'**
  String get desktopDevIcsHeading;

  /// No description provided for @desktopDevIcsDesc.
  ///
  /// In en, this message translates to:
  /// **'Subscribe from Apple Calendar, Outlook, or Google Calendar using a dedicated feed token.'**
  String get desktopDevIcsDesc;

  /// No description provided for @desktopDevIcsPrivacyFull.
  ///
  /// In en, this message translates to:
  /// **'With titles'**
  String get desktopDevIcsPrivacyFull;

  /// No description provided for @desktopDevIcsPrivacyBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy only'**
  String get desktopDevIcsPrivacyBusy;

  /// No description provided for @desktopDevIcsTokenName.
  ///
  /// In en, this message translates to:
  /// **'Calendar feed (ICS)'**
  String get desktopDevIcsTokenName;

  /// No description provided for @desktopDevIcsLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'calendar feed link'**
  String get desktopDevIcsLinkLabel;

  /// No description provided for @desktopDevIcsGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate feed link'**
  String get desktopDevIcsGenerate;

  /// No description provided for @desktopDevMcpHeading.
  ///
  /// In en, this message translates to:
  /// **'MCP client setup'**
  String get desktopDevMcpHeading;

  /// No description provided for @desktopDevMcpStdio.
  ///
  /// In en, this message translates to:
  /// **'Local Stdio'**
  String get desktopDevMcpStdio;

  /// No description provided for @desktopDevMcpHttp.
  ///
  /// In en, this message translates to:
  /// **'Remote HTTP'**
  String get desktopDevMcpHttp;

  /// No description provided for @desktopDevMcpDesc.
  ///
  /// In en, this message translates to:
  /// **'Read and update tasks via MCP. Replace the placeholder with a PAT above.'**
  String get desktopDevMcpDesc;

  /// No description provided for @desktopDevMcpTokenPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'<paste your PAT here>'**
  String get desktopDevMcpTokenPlaceholder;

  /// No description provided for @desktopDevMcpCopyStdio.
  ///
  /// In en, this message translates to:
  /// **'Copy Stdio JSON'**
  String get desktopDevMcpCopyStdio;

  /// No description provided for @desktopDevMcpCopyHttp.
  ///
  /// In en, this message translates to:
  /// **'Copy HTTP JSON'**
  String get desktopDevMcpCopyHttp;

  /// No description provided for @desktopOrderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get desktopOrderId;

  /// No description provided for @desktopOrderPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get desktopOrderPlan;

  /// No description provided for @desktopOrderAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get desktopOrderAmount;

  /// No description provided for @desktopOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get desktopOrderStatus;

  /// No description provided for @desktopOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get desktopOrderCreated;

  /// No description provided for @devGrantScheduleRead.
  ///
  /// In en, this message translates to:
  /// **'Read schedule'**
  String get devGrantScheduleRead;

  /// No description provided for @devGrantTasksRead.
  ///
  /// In en, this message translates to:
  /// **'Read tasks'**
  String get devGrantTasksRead;

  /// No description provided for @devGrantTasksWrite.
  ///
  /// In en, this message translates to:
  /// **'Edit tasks'**
  String get devGrantTasksWrite;

  /// No description provided for @devGrantTasksAct.
  ///
  /// In en, this message translates to:
  /// **'Task actions'**
  String get devGrantTasksAct;

  /// No description provided for @devGrantFactsRead.
  ///
  /// In en, this message translates to:
  /// **'Read facts'**
  String get devGrantFactsRead;

  /// No description provided for @devGrantFactsWrite.
  ///
  /// In en, this message translates to:
  /// **'Edit facts'**
  String get devGrantFactsWrite;

  /// No description provided for @devGrantIngestRun.
  ///
  /// In en, this message translates to:
  /// **'Run AI parsing'**
  String get devGrantIngestRun;

  /// No description provided for @devGrantRadarRead.
  ///
  /// In en, this message translates to:
  /// **'Read availability'**
  String get devGrantRadarRead;

  /// No description provided for @devGrantRebalanceAct.
  ///
  /// In en, this message translates to:
  /// **'Rebalance'**
  String get devGrantRebalanceAct;

  /// No description provided for @devGrantWebhooksManage.
  ///
  /// In en, this message translates to:
  /// **'Manage webhooks'**
  String get devGrantWebhooksManage;

  /// No description provided for @desktopFetchModels.
  ///
  /// In en, this message translates to:
  /// **'Fetch models'**
  String get desktopFetchModels;

  /// No description provided for @desktopWebhookEvents.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to all events'**
  String get desktopWebhookEvents;

  /// No description provided for @desktopShowKey.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get desktopShowKey;

  /// No description provided for @desktopRevokeInvite.
  ///
  /// In en, this message translates to:
  /// **'Create an invitation'**
  String get desktopRevokeInvite;

  /// No description provided for @ingestTitle.
  ///
  /// In en, this message translates to:
  /// **'AI batch import'**
  String get ingestTitle;

  /// No description provided for @ingestTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get ingestTasks;

  /// No description provided for @ingestFacts.
  ///
  /// In en, this message translates to:
  /// **'Project facts'**
  String get ingestFacts;

  /// No description provided for @ingestDone.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get ingestDone;

  /// No description provided for @ingestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not finish. Check the input or try again later.'**
  String get ingestFailed;

  /// No description provided for @ingestInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'File is empty or exceeds the upload limit'**
  String get ingestInvalidFile;

  /// No description provided for @ingestDeps.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get ingestDeps;

  /// No description provided for @ingestMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing details'**
  String get ingestMissing;

  /// No description provided for @ingestDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard this import?'**
  String get ingestDiscard;

  /// No description provided for @ingestDiscardHint.
  ///
  /// In en, this message translates to:
  /// **'This cancels the run and discards uncommitted drafts.'**
  String get ingestDiscardHint;

  /// No description provided for @ingestStage.
  ///
  /// In en, this message translates to:
  /// **'Review batch import'**
  String get ingestStage;

  /// No description provided for @ingestReview.
  ///
  /// In en, this message translates to:
  /// **'Review drafts'**
  String get ingestReview;

  /// No description provided for @ingestWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing tasks and project facts...'**
  String get ingestWorking;

  /// No description provided for @ingestMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get ingestMode;

  /// No description provided for @ingestAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get ingestAuto;

  /// No description provided for @ingestParse.
  ///
  /// In en, this message translates to:
  /// **'Meeting notes'**
  String get ingestParse;

  /// No description provided for @ingestPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan tasks'**
  String get ingestPlan;

  /// No description provided for @ingestSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Perspective'**
  String get ingestSpeaker;

  /// No description provided for @ingestSelf.
  ///
  /// In en, this message translates to:
  /// **'My own notes'**
  String get ingestSelf;

  /// No description provided for @ingestToMe.
  ///
  /// In en, this message translates to:
  /// **'Sent to me'**
  String get ingestToMe;

  /// No description provided for @ingestFromMe.
  ///
  /// In en, this message translates to:
  /// **'Sent by me'**
  String get ingestFromMe;

  /// No description provided for @ingestGroup.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get ingestGroup;

  /// No description provided for @ingestRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get ingestRecipient;

  /// No description provided for @ingestHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a conversation, meeting notes or a task list. Review before importing.'**
  String get ingestHint;

  /// No description provided for @ingestTooLong.
  ///
  /// In en, this message translates to:
  /// **'Split the text into smaller batches.'**
  String get ingestTooLong;

  /// No description provided for @ingestUpload.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get ingestUpload;

  /// No description provided for @ingestPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your server parses files. Generating drafts sends the text to the configured AI model.'**
  String get ingestPrivacy;

  /// No description provided for @ingestCheck.
  ///
  /// In en, this message translates to:
  /// **'Check import status'**
  String get ingestCheck;

  /// No description provided for @ingestCommit.
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get ingestCommit;

  /// No description provided for @ingestGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate drafts'**
  String get ingestGenerate;

  /// No description provided for @ingestObsolete.
  ///
  /// In en, this message translates to:
  /// **'Possibly outdated notes'**
  String get ingestObsolete;

  /// No description provided for @ingestConflicts.
  ///
  /// In en, this message translates to:
  /// **'Planning conflicts'**
  String get ingestConflicts;

  /// No description provided for @ingestSource.
  ///
  /// In en, this message translates to:
  /// **'Source excerpts'**
  String get ingestSource;

  /// No description provided for @ingestAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get ingestAdd;

  /// No description provided for @ingestTiming.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get ingestTiming;

  /// No description provided for @admConsole.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get admConsole;

  /// No description provided for @admExpired.
  ///
  /// In en, this message translates to:
  /// **'Your admin session expired. Verify again.'**
  String get admExpired;

  /// No description provided for @admBack.
  ///
  /// In en, this message translates to:
  /// **'Back to workspace'**
  String get admBack;

  /// No description provided for @admFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed. Refresh and try again.'**
  String get admFailed;

  /// No description provided for @admSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get admSaved;

  /// No description provided for @admProcessed.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get admProcessed;

  /// No description provided for @admRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get admRequired;

  /// No description provided for @admInteger.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get admInteger;

  /// No description provided for @admRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get admRefresh;

  /// No description provided for @admAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get admAll;

  /// No description provided for @admName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get admName;

  /// No description provided for @admEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get admEnabled;

  /// No description provided for @admDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get admDisable;

  /// No description provided for @admStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get admStatus;

  /// No description provided for @admPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get admPrev;

  /// No description provided for @admNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get admNext;

  /// No description provided for @admRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get admRevoke;

  /// No description provided for @admReset.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get admReset;

  /// No description provided for @admVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified email'**
  String get admVerified;

  /// No description provided for @admDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get admDisabled;

  /// No description provided for @admActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get admActive;

  /// No description provided for @admUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified email'**
  String get admUnverified;

  /// No description provided for @admAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get admAction;

  /// No description provided for @admTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get admTime;

  /// No description provided for @admTier.
  ///
  /// In en, this message translates to:
  /// **'Plan tier'**
  String get admTier;

  /// No description provided for @admUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get admUser;

  /// No description provided for @admActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get admActor;

  /// No description provided for @admSavedSecret.
  ///
  /// In en, this message translates to:
  /// **'Configured. Leave empty to keep the current value.'**
  String get admSavedSecret;

  /// No description provided for @admOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get admOverview;

  /// No description provided for @admSite.
  ///
  /// In en, this message translates to:
  /// **'Site settings'**
  String get admSite;

  /// No description provided for @admUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get admUsers;

  /// No description provided for @admAuth.
  ///
  /// In en, this message translates to:
  /// **'Registration & security'**
  String get admAuth;

  /// No description provided for @admAI.
  ///
  /// In en, this message translates to:
  /// **'AI models'**
  String get admAI;

  /// No description provided for @admPrompts.
  ///
  /// In en, this message translates to:
  /// **'Prompts'**
  String get admPrompts;

  /// No description provided for @admMail.
  ///
  /// In en, this message translates to:
  /// **'Mail delivery'**
  String get admMail;

  /// No description provided for @admAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get admAudit;

  /// No description provided for @admVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your account password to verify administrator access.'**
  String get admVerifyHint;

  /// No description provided for @admPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get admPassword;

  /// No description provided for @admVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get admVerify;

  /// No description provided for @admLock.
  ///
  /// In en, this message translates to:
  /// **'End admin session'**
  String get admLock;

  /// No description provided for @admTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get admTest;

  /// No description provided for @admEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get admEnvironment;

  /// No description provided for @admForget.
  ///
  /// In en, this message translates to:
  /// **'Clear the stored credentials?'**
  String get admForget;

  /// No description provided for @admBroadcastConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send this notification to all users?'**
  String get admBroadcastConfirm;

  /// No description provided for @admReady.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get admReady;

  /// No description provided for @admNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get admNotSet;

  /// No description provided for @admChangeUser.
  ///
  /// In en, this message translates to:
  /// **'Change permissions or status for this user?'**
  String get admChangeUser;

  /// No description provided for @admPasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password (6 characters or more)'**
  String get admPasswordNew;

  /// No description provided for @admSignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices for this user'**
  String get admSignOutAll;

  /// No description provided for @admEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get admEmpty;

  /// No description provided for @admBackup.
  ///
  /// In en, this message translates to:
  /// **'Download database backup'**
  String get admBackup;

  /// No description provided for @admExternalBackup.
  ///
  /// In en, this message translates to:
  /// **'Use your database backup tools.'**
  String get admExternalBackup;

  /// No description provided for @admRollback.
  ///
  /// In en, this message translates to:
  /// **'Restore this version'**
  String get admRollback;

  /// No description provided for @admVariables.
  ///
  /// In en, this message translates to:
  /// **'Available variables'**
  String get admVariables;

  /// No description provided for @admDefault.
  ///
  /// In en, this message translates to:
  /// **'Built-in default'**
  String get admDefault;

  /// No description provided for @admTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total users'**
  String get admTotalUsers;

  /// No description provided for @admTotalScopes.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get admTotalScopes;

  /// No description provided for @admTotalTasks.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get admTotalTasks;

  /// No description provided for @admSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get admSessions;

  /// No description provided for @admActiveUsers.
  ///
  /// In en, this message translates to:
  /// **'Active users'**
  String get admActiveUsers;

  /// No description provided for @admAdminSessions.
  ///
  /// In en, this message translates to:
  /// **'Admin sessions'**
  String get admAdminSessions;

  /// No description provided for @admPending.
  ///
  /// In en, this message translates to:
  /// **'Pending notifications'**
  String get admPending;

  /// No description provided for @admAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get admAttachments;

  /// No description provided for @admStorage.
  ///
  /// In en, this message translates to:
  /// **'Attachment storage'**
  String get admStorage;

  /// No description provided for @admInstance.
  ///
  /// In en, this message translates to:
  /// **'Instance status'**
  String get admInstance;

  /// No description provided for @admRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get admRecent;

  /// No description provided for @admOpen.
  ///
  /// In en, this message translates to:
  /// **'Open registration'**
  String get admOpen;

  /// No description provided for @admInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get admInvite;

  /// No description provided for @admClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get admClosed;

  /// No description provided for @admBackupHint.
  ///
  /// In en, this message translates to:
  /// **'This backup contains every user\'s data. Save it in a secure location.'**
  String get admBackupHint;

  /// No description provided for @admBrand.
  ///
  /// In en, this message translates to:
  /// **'Site name'**
  String get admBrand;

  /// No description provided for @admSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get admSubtitle;

  /// No description provided for @admUrl.
  ///
  /// In en, this message translates to:
  /// **'Public base URL'**
  String get admUrl;

  /// No description provided for @admZone.
  ///
  /// In en, this message translates to:
  /// **'Default timezone'**
  String get admZone;

  /// No description provided for @admLocale.
  ///
  /// In en, this message translates to:
  /// **'Default language'**
  String get admLocale;

  /// No description provided for @admIcp.
  ///
  /// In en, this message translates to:
  /// **'ICP registration'**
  String get admIcp;

  /// No description provided for @admIcpLink.
  ///
  /// In en, this message translates to:
  /// **'ICP URL'**
  String get admIcpLink;

  /// No description provided for @admFooter.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get admFooter;

  /// No description provided for @admBanner.
  ///
  /// In en, this message translates to:
  /// **'Announcement banner'**
  String get admBanner;

  /// No description provided for @admNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify all users as well'**
  String get admNotify;

  /// No description provided for @admRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration mode'**
  String get admRegistration;

  /// No description provided for @admVerifyMail.
  ///
  /// In en, this message translates to:
  /// **'Require verified email'**
  String get admVerifyMail;

  /// No description provided for @admSmtp.
  ///
  /// In en, this message translates to:
  /// **'SMTP host'**
  String get admSmtp;

  /// No description provided for @admPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get admPort;

  /// No description provided for @admLogin.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get admLogin;

  /// No description provided for @admSmtpPassword.
  ///
  /// In en, this message translates to:
  /// **'SMTP password'**
  String get admSmtpPassword;

  /// No description provided for @admSender.
  ///
  /// In en, this message translates to:
  /// **'From address'**
  String get admSender;

  /// No description provided for @admTls.
  ///
  /// In en, this message translates to:
  /// **'Use TLS'**
  String get admTls;

  /// No description provided for @admClearMail.
  ///
  /// In en, this message translates to:
  /// **'Clear stored SMTP password'**
  String get admClearMail;

  /// No description provided for @admKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get admKey;

  /// No description provided for @admClearKey.
  ///
  /// In en, this message translates to:
  /// **'Clear stored API key'**
  String get admClearKey;

  /// No description provided for @admByok.
  ///
  /// In en, this message translates to:
  /// **'Allow personal model connections'**
  String get admByok;

  /// No description provided for @admDailyFree.
  ///
  /// In en, this message translates to:
  /// **'Free daily AI quota'**
  String get admDailyFree;

  /// No description provided for @admDailyPro.
  ///
  /// In en, this message translates to:
  /// **'Pro daily AI quota'**
  String get admDailyPro;

  /// No description provided for @admTestRecipient.
  ///
  /// In en, this message translates to:
  /// **'Test recipient'**
  String get admTestRecipient;

  /// No description provided for @admSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send test email'**
  String get admSendTest;

  /// No description provided for @admBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast notification'**
  String get admBroadcast;

  /// No description provided for @admTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get admTitle;

  /// No description provided for @admCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get admCategory;

  /// No description provided for @admContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get admContent;

  /// No description provided for @admChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Change note'**
  String get admChangeNote;

  /// No description provided for @admHistory.
  ///
  /// In en, this message translates to:
  /// **'Version history'**
  String get admHistory;

  /// No description provided for @admCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get admCurrency;

  /// No description provided for @admClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get admClear;

  /// No description provided for @admStorageLimit.
  ///
  /// In en, this message translates to:
  /// **'Storage limit (bytes)'**
  String get admStorageLimit;

  /// No description provided for @admChannels.
  ///
  /// In en, this message translates to:
  /// **'Payment channels'**
  String get admChannels;

  /// No description provided for @admPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get admPlans;

  /// No description provided for @admCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies & rules'**
  String get admCurrencies;

  /// No description provided for @admOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get admOrders;

  /// No description provided for @admSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get admSubscriptions;

  /// No description provided for @admPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get admPaid;

  /// No description provided for @admPendingOrder.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get admPendingOrder;

  /// No description provided for @admCallbacks.
  ///
  /// In en, this message translates to:
  /// **'Recent payment events'**
  String get admCallbacks;

  /// No description provided for @admEnv.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get admEnv;

  /// No description provided for @admSandbox.
  ///
  /// In en, this message translates to:
  /// **'Sandbox'**
  String get admSandbox;

  /// No description provided for @admLive.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get admLive;

  /// No description provided for @admExpire.
  ///
  /// In en, this message translates to:
  /// **'Order timeout (minutes)'**
  String get admExpire;

  /// No description provided for @admGrace.
  ///
  /// In en, this message translates to:
  /// **'Grace period (days)'**
  String get admGrace;

  /// No description provided for @admContact.
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get admContact;

  /// No description provided for @admInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice note'**
  String get admInvoice;

  /// No description provided for @admEnforce.
  ///
  /// In en, this message translates to:
  /// **'Enforce quotas'**
  String get admEnforce;

  /// No description provided for @admSymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get admSymbol;

  /// No description provided for @admPrecision.
  ///
  /// In en, this message translates to:
  /// **'Decimal places'**
  String get admPrecision;

  /// No description provided for @admPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Enter non-negative prices with the correct number of decimal places for each currency. Leave limits blank for unlimited.'**
  String get admPriceHint;

  /// No description provided for @admPlanId.
  ///
  /// In en, this message translates to:
  /// **'Plan ID'**
  String get admPlanId;

  /// No description provided for @admDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get admDescription;

  /// No description provided for @admFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features (one per line)'**
  String get admFeatures;

  /// No description provided for @admGateway.
  ///
  /// In en, this message translates to:
  /// **'Gateway price IDs (one key=value per line)'**
  String get admGateway;

  /// No description provided for @admSort.
  ///
  /// In en, this message translates to:
  /// **'Display order'**
  String get admSort;

  /// No description provided for @admDefaultFree.
  ///
  /// In en, this message translates to:
  /// **'Default free plan'**
  String get admDefaultFree;

  /// No description provided for @admGrant.
  ///
  /// In en, this message translates to:
  /// **'Adjust subscription'**
  String get admGrant;

  /// No description provided for @admIssue.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get admIssue;

  /// No description provided for @admDays.
  ///
  /// In en, this message translates to:
  /// **'Duration (days)'**
  String get admDays;

  /// No description provided for @admExtensions.
  ///
  /// In en, this message translates to:
  /// **'Extensions'**
  String get admExtensions;

  /// No description provided for @admLocal.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get admLocal;

  /// No description provided for @admDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database size'**
  String get admDatabase;

  /// No description provided for @admConfigure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get admConfigure;

  /// No description provided for @admUpdate.
  ///
  /// In en, this message translates to:
  /// **'Updates available'**
  String get admUpdate;

  /// No description provided for @ingestReading.
  ///
  /// In en, this message translates to:
  /// **'Reading context'**
  String get ingestReading;

  /// No description provided for @ingestPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning tasks'**
  String get ingestPlanning;

  /// No description provided for @ingestChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking conflicts'**
  String get ingestChecking;

  /// No description provided for @ingestExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting tasks'**
  String get ingestExtracting;

  /// No description provided for @ingestNoModel.
  ///
  /// In en, this message translates to:
  /// **'No AI model is available. Configure one in Settings or use Quick create.'**
  String get ingestNoModel;

  /// No description provided for @assignHelp.
  ///
  /// In en, this message translates to:
  /// **'Assignment suggestions'**
  String get assignHelp;

  /// No description provided for @draftSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions'**
  String get draftSuggestions;

  /// No description provided for @assignRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load suggestions. Retry'**
  String get assignRetry;

  /// No description provided for @assignLoad.
  ///
  /// In en, this message translates to:
  /// **'Active tasks'**
  String get assignLoad;

  /// No description provided for @assignSlots.
  ///
  /// In en, this message translates to:
  /// **'Free slots'**
  String get assignSlots;

  /// No description provided for @assignTemplates.
  ///
  /// In en, this message translates to:
  /// **'Task drafts'**
  String get assignTemplates;

  /// No description provided for @draftEmpty.
  ///
  /// In en, this message translates to:
  /// **'No suggestions available'**
  String get draftEmpty;

  /// No description provided for @negParse.
  ///
  /// In en, this message translates to:
  /// **'Parse message'**
  String get negParse;

  /// No description provided for @negParsed.
  ///
  /// In en, this message translates to:
  /// **'Review the suggested changes before sending.'**
  String get negParsed;

  /// No description provided for @negStale.
  ///
  /// In en, this message translates to:
  /// **'The draft changed. Parse the new message again.'**
  String get negStale;

  /// No description provided for @negMoreFields.
  ///
  /// In en, this message translates to:
  /// **'Deliverable, steps and assignee'**
  String get negMoreFields;

  /// No description provided for @weekMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Drag the bottom edge to resize.'**
  String get weekMoveHint;

  /// No description provided for @weekTouchHint.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a task to move it.'**
  String get weekTouchHint;

  /// No description provided for @weekGrip.
  ///
  /// In en, this message translates to:
  /// **'Resize task'**
  String get weekGrip;

  /// No description provided for @batchNext.
  ///
  /// In en, this message translates to:
  /// **'Next available slots'**
  String get batchNext;

  /// No description provided for @batchTomorrow.
  ///
  /// In en, this message translates to:
  /// **'From tomorrow'**
  String get batchTomorrow;

  /// No description provided for @batchUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get batchUpdated;

  /// No description provided for @batchSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get batchSkipped;

  /// No description provided for @navFocusInput.
  ///
  /// In en, this message translates to:
  /// **'Focus the schedule composer'**
  String get navFocusInput;

  /// No description provided for @navCycleTasks.
  ///
  /// In en, this message translates to:
  /// **'Next / previous task'**
  String get navCycleTasks;

  /// No description provided for @navOpenTask.
  ///
  /// In en, this message translates to:
  /// **'Open focused task'**
  String get navOpenTask;

  /// No description provided for @navToggleLock.
  ///
  /// In en, this message translates to:
  /// **'Lock or unlock the task time'**
  String get navToggleLock;

  /// No description provided for @keepSource.
  ///
  /// In en, this message translates to:
  /// **'Save original text with task'**
  String get keepSource;

  /// No description provided for @rippleNegotiable.
  ///
  /// In en, this message translates to:
  /// **'Other flexible tasks overlap this time.'**
  String get rippleNegotiable;

  /// No description provided for @taskAttReadError.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file. Choose it again.'**
  String get taskAttReadError;

  /// No description provided for @upgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Server upgrade required'**
  String get upgradeTitle;

  /// No description provided for @upgradeBody.
  ///
  /// In en, this message translates to:
  /// **'This OnCue client requires server version 0.4.0 or newer. Connected server reports {version}.'**
  String upgradeBody(Object version);

  /// No description provided for @upgradeRefreshBtn.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get upgradeRefreshBtn;

  /// No description provided for @upgradeSwitchServerBtn.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get upgradeSwitchServerBtn;

  /// No description provided for @errBotSelfApprovalDenied.
  ///
  /// In en, this message translates to:
  /// **'A Bot token cannot approve or resume its own draft. Confirm it from a signed-in user session.'**
  String get errBotSelfApprovalDenied;

  /// No description provided for @errCoordinationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Realtime coordination service is unavailable. Please retry shortly.'**
  String get errCoordinationUnavailable;

  /// No description provided for @errPasswordConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to confirm this action.'**
  String get errPasswordConfirmationRequired;

  /// No description provided for @errPersonalScopeImmutable.
  ///
  /// In en, this message translates to:
  /// **'Personal Space is private and cannot be modified or shared.'**
  String get errPersonalScopeImmutable;

  /// No description provided for @errQuoteExpired.
  ///
  /// In en, this message translates to:
  /// **'This quote has expired. Request a fresh quote before paying.'**
  String get errQuoteExpired;

  /// No description provided for @errQuoteMismatch.
  ///
  /// In en, this message translates to:
  /// **'Pricing changed since this quote. Review the updated quote before paying.'**
  String get errQuoteMismatch;

  /// No description provided for @errQuotaDecreaseAckRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you understand the quota reduction before proceeding.'**
  String get errQuotaDecreaseAckRequired;

  /// No description provided for @errExternalSubscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'An active external recurring subscription exists. Cancel or wait until it expires before switching.'**
  String get errExternalSubscriptionActive;

  /// No description provided for @privacyHeading.
  ///
  /// In en, this message translates to:
  /// **'Outside-organization privacy'**
  String get privacyHeading;

  /// No description provided for @privacyHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to directory search, independent workspaces, and joining organizations. Inside an organization, admins assign members from the roster.'**
  String get privacyHint;

  /// No description provided for @privacySearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search visibility'**
  String get privacySearchLabel;

  /// No description provided for @privacySearchPublic.
  ///
  /// In en, this message translates to:
  /// **'Public directory'**
  String get privacySearchPublic;

  /// No description provided for @privacySearchExact.
  ///
  /// In en, this message translates to:
  /// **'Exact username only'**
  String get privacySearchExact;

  /// No description provided for @privacySearchShared.
  ///
  /// In en, this message translates to:
  /// **'Shared workspace members only'**
  String get privacySearchShared;

  /// No description provided for @privacySearchHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden from search'**
  String get privacySearchHidden;

  /// No description provided for @privacyDirectAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Direct add policy'**
  String get privacyDirectAddLabel;

  /// No description provided for @privacyDirectAddAnyone.
  ///
  /// In en, this message translates to:
  /// **'Allow direct add'**
  String get privacyDirectAddAnyone;

  /// No description provided for @privacyDirectAddShared.
  ///
  /// In en, this message translates to:
  /// **'Allow from shared workspaces'**
  String get privacyDirectAddShared;

  /// No description provided for @privacyDirectAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Always require confirmation'**
  String get privacyDirectAddConfirm;

  /// No description provided for @privacyDirectAddSelfOnly.
  ///
  /// In en, this message translates to:
  /// **'Invite link or self-join only'**
  String get privacyDirectAddSelfOnly;

  /// No description provided for @wsPendingInvitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get wsPendingInvitesTitle;

  /// No description provided for @wsInvitePendingToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {name}. Waiting for confirmation.'**
  String wsInvitePendingToast(Object name);

  /// No description provided for @wsInviteRevokedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get wsInviteRevokedToast;

  /// No description provided for @wsInviteStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get wsInviteStatusPending;

  /// No description provided for @wsOrgManagedBadge.
  ///
  /// In en, this message translates to:
  /// **'Organization workspace'**
  String get wsOrgManagedBadge;

  /// No description provided for @inboxSectionInvites.
  ///
  /// In en, this message translates to:
  /// **'Invitations ({count})'**
  String inboxSectionInvites(Object count);

  /// No description provided for @inboxSectionPendingRuns.
  ///
  /// In en, this message translates to:
  /// **'Pending drafts ({count})'**
  String inboxSectionPendingRuns(Object count);

  /// No description provided for @inboxAcceptBtn.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get inboxAcceptBtn;

  /// No description provided for @inboxDeclineBtn.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get inboxDeclineBtn;

  /// No description provided for @inboxInviteScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Join workspace \"{scope}\"'**
  String inboxInviteScopeTitle(Object scope);

  /// No description provided for @inboxInviteOrgTitle.
  ///
  /// In en, this message translates to:
  /// **'Join organization \"{org}\"'**
  String inboxInviteOrgTitle(Object org);

  /// No description provided for @inboxInviteFrom.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String inboxInviteFrom(Object name);

  /// No description provided for @inboxRunBotBadge.
  ///
  /// In en, this message translates to:
  /// **'Personal Bot draft'**
  String get inboxRunBotBadge;

  /// No description provided for @inboxRunAiBadge.
  ///
  /// In en, this message translates to:
  /// **'AI draft'**
  String get inboxRunAiBadge;

  /// No description provided for @inboxRunReviewBtn.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get inboxRunReviewBtn;

  /// No description provided for @inboxRunCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get inboxRunCancelBtn;

  /// No description provided for @navOrganizations.
  ///
  /// In en, this message translates to:
  /// **'Organizations'**
  String get navOrganizations;

  /// No description provided for @orgTitle.
  ///
  /// In en, this message translates to:
  /// **'Organizations'**
  String get orgTitle;

  /// No description provided for @orgCreateBtn.
  ///
  /// In en, this message translates to:
  /// **'New organization'**
  String get orgCreateBtn;

  /// No description provided for @orgNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization name'**
  String get orgNameLabel;

  /// No description provided for @orgSlugLabel.
  ///
  /// In en, this message translates to:
  /// **'Slug (optional)'**
  String get orgSlugLabel;

  /// No description provided for @orgEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No organizations yet'**
  String get orgEmptyTitle;

  /// No description provided for @orgEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an organization to manage members, workspaces, seats, and Bot grants together.'**
  String get orgEmptySubtitle;

  /// No description provided for @orgTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get orgTabOverview;

  /// No description provided for @orgTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get orgTabMembers;

  /// No description provided for @orgTabScopes.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get orgTabScopes;

  /// No description provided for @orgTabBots.
  ///
  /// In en, this message translates to:
  /// **'Org Bots'**
  String get orgTabBots;

  /// No description provided for @orgTabAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get orgTabAudit;

  /// No description provided for @orgArchivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get orgArchivedBadge;

  /// No description provided for @orgRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get orgRoleOwner;

  /// No description provided for @orgRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get orgRoleAdmin;

  /// No description provided for @orgRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get orgRoleMember;

  /// No description provided for @orgSeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get orgSeatsLabel;

  /// No description provided for @orgWorkspacesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get orgWorkspacesCountLabel;

  /// No description provided for @orgStorageLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get orgStorageLabel;

  /// No description provided for @orgAiUsageLabel.
  ///
  /// In en, this message translates to:
  /// **'AI usage today'**
  String get orgAiUsageLabel;

  /// No description provided for @orgRenameBtn.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get orgRenameBtn;

  /// No description provided for @orgTransferOwnerBtn.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get orgTransferOwnerBtn;

  /// No description provided for @orgArchiveBtn.
  ///
  /// In en, this message translates to:
  /// **'Archive organization'**
  String get orgArchiveBtn;

  /// No description provided for @orgArchiveConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Archiving stops new writes and detaches billing changes. Enter your password to confirm.'**
  String get orgArchiveConfirmMsg;

  /// No description provided for @orgTransferOwnerMsg.
  ///
  /// In en, this message translates to:
  /// **'Select a member to become the new Owner and confirm with your password.'**
  String get orgTransferOwnerMsg;

  /// No description provided for @orgPasswordDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with password'**
  String get orgPasswordDialogTitle;

  /// No description provided for @orgPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get orgPasswordLabel;

  /// No description provided for @orgInviteUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get orgInviteUsernameLabel;

  /// No description provided for @orgInviteBtn.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get orgInviteBtn;

  /// No description provided for @orgCreateScopeBtn.
  ///
  /// In en, this message translates to:
  /// **'New workspace'**
  String get orgCreateScopeBtn;

  /// No description provided for @orgExplicitJoinBtn.
  ///
  /// In en, this message translates to:
  /// **'Join workspace'**
  String get orgExplicitJoinBtn;

  /// No description provided for @orgExplicitJoinHint.
  ///
  /// In en, this message translates to:
  /// **'Org admins do not read workspace tasks by default. Joining records both organization and workspace audit logs.'**
  String get orgExplicitJoinHint;

  /// No description provided for @orgAssignMemberBtn.
  ///
  /// In en, this message translates to:
  /// **'Assign member'**
  String get orgAssignMemberBtn;

  /// No description provided for @orgTransfersHeading.
  ///
  /// In en, this message translates to:
  /// **'Adopt / Detach requests'**
  String get orgTransfersHeading;

  /// No description provided for @orgAdoptBtn.
  ///
  /// In en, this message translates to:
  /// **'Request adoption'**
  String get orgAdoptBtn;

  /// No description provided for @orgDetachBtn.
  ///
  /// In en, this message translates to:
  /// **'Request detach'**
  String get orgDetachBtn;

  /// No description provided for @orgAdoptScopeIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace ID'**
  String get orgAdoptScopeIdLabel;

  /// No description provided for @orgAdoptSelectScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Select workspace'**
  String get orgAdoptSelectScopeLabel;

  /// No description provided for @orgNoAdoptableScopes.
  ///
  /// In en, this message translates to:
  /// **'No independent workspaces you own are available to adopt.'**
  String get orgNoAdoptableScopes;

  /// No description provided for @orgMemberSummary.
  ///
  /// In en, this message translates to:
  /// **'{role} · {scopes} workspaces · {members} members'**
  String orgMemberSummary(String role, int scopes, int members);

  /// No description provided for @orgAdoptTransferFiles.
  ///
  /// In en, this message translates to:
  /// **'Transfer existing attachments to organization'**
  String get orgAdoptTransferFiles;

  /// No description provided for @orgApproveBtn.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get orgApproveBtn;

  /// No description provided for @orgRejectBtn.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get orgRejectBtn;

  /// No description provided for @orgCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get orgCancelBtn;

  /// No description provided for @orgNoAudit.
  ///
  /// In en, this message translates to:
  /// **'No audit events yet.'**
  String get orgNoAudit;

  /// No description provided for @orgNoBots.
  ///
  /// In en, this message translates to:
  /// **'No organization Bots yet.'**
  String get orgNoBots;

  /// No description provided for @orgLeaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Leave organization'**
  String get orgLeaveBtn;

  /// No description provided for @attOwnerOrg.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get attOwnerOrg;

  /// No description provided for @attOwnerUser.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get attOwnerUser;

  /// No description provided for @attTransferBtn.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get attTransferBtn;

  /// No description provided for @attTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer attachment ownership'**
  String get attTransferTitle;

  /// No description provided for @attTransferDone.
  ///
  /// In en, this message translates to:
  /// **'Attachment ownership transferred.'**
  String get attTransferDone;

  /// No description provided for @botKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Bot kind'**
  String get botKindLabel;

  /// No description provided for @botKindPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal Bot'**
  String get botKindPersonal;

  /// No description provided for @botKindWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace Bot'**
  String get botKindWorkspace;

  /// No description provided for @botKindOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization Bot'**
  String get botKindOrganization;

  /// No description provided for @botAllowDirectWrite.
  ///
  /// In en, this message translates to:
  /// **'Allow direct writes without confirmation'**
  String get botAllowDirectWrite;

  /// No description provided for @botAllowDirectWriteHint.
  ///
  /// In en, this message translates to:
  /// **'When off, drafts from this Personal Bot wait in your Inbox for approval.'**
  String get botAllowDirectWriteHint;

  /// No description provided for @botSelectOrgLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get botSelectOrgLabel;

  /// No description provided for @botGrantsHeading.
  ///
  /// In en, this message translates to:
  /// **'Workspace grants'**
  String get botGrantsHeading;

  /// No description provided for @botAddGrantBtn.
  ///
  /// In en, this message translates to:
  /// **'Add grant'**
  String get botAddGrantBtn;

  /// No description provided for @botPauseBtn.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get botPauseBtn;

  /// No description provided for @botResumeBtn.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get botResumeBtn;

  /// No description provided for @botAuditBtn.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get botAuditBtn;

  /// No description provided for @botAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Bot audit log'**
  String get botAuditTitle;

  /// No description provided for @botAuditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No audit entries yet.'**
  String get botAuditEmpty;

  /// No description provided for @billingSubjectPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get billingSubjectPersonal;

  /// No description provided for @billingSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing account'**
  String get billingSubjectLabel;

  /// No description provided for @billingFreeHostedTitle.
  ///
  /// In en, this message translates to:
  /// **'Hosted free mode'**
  String get billingFreeHostedTitle;

  /// No description provided for @billingFreeHostedBody.
  ///
  /// In en, this message translates to:
  /// **'This instance tracks usage quotas without paid subscription management.'**
  String get billingFreeHostedBody;

  /// No description provided for @billingCheckoutPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'New purchases paused'**
  String get billingCheckoutPausedTitle;

  /// No description provided for @billingCheckoutPausedBody.
  ///
  /// In en, this message translates to:
  /// **'You can review plans and order history, while checkout is temporarily disabled.'**
  String get billingCheckoutPausedBody;

  /// No description provided for @billingOrgSeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization seats'**
  String get billingOrgSeatsLabel;

  /// No description provided for @billingQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm subscription quote'**
  String get billingQuoteTitle;

  /// No description provided for @billingQuoteStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard price'**
  String get billingQuoteStandard;

  /// No description provided for @billingQuoteCredit.
  ///
  /// In en, this message translates to:
  /// **'Unused credit applied'**
  String get billingQuoteCredit;

  /// No description provided for @billingQuotePayable.
  ///
  /// In en, this message translates to:
  /// **'Net payable'**
  String get billingQuotePayable;

  /// No description provided for @billingQuoteCurrentEnd.
  ///
  /// In en, this message translates to:
  /// **'Current period end'**
  String get billingQuoteCurrentEnd;

  /// No description provided for @billingQuoteProjectedEnd.
  ///
  /// In en, this message translates to:
  /// **'Projected period end'**
  String get billingQuoteProjectedEnd;

  /// No description provided for @billingQuoteNextRenewal.
  ///
  /// In en, this message translates to:
  /// **'Next renewal price'**
  String get billingQuoteNextRenewal;

  /// No description provided for @billingQuoteCreditActiveProrated.
  ///
  /// In en, this message translates to:
  /// **'Remaining current period credit'**
  String get billingQuoteCreditActiveProrated;

  /// No description provided for @billingQuoteCreditScheduledFull.
  ///
  /// In en, this message translates to:
  /// **'Prepaid future period credit'**
  String get billingQuoteCreditScheduledFull;

  /// No description provided for @billingQuotaDailyAiLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily AI limit'**
  String get billingQuotaDailyAiLimit;

  /// No description provided for @billingQuotaMaxTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Workspace member limit'**
  String get billingQuotaMaxTeamMembers;

  /// No description provided for @billingQuotaMaxOrgSeats.
  ///
  /// In en, this message translates to:
  /// **'Organization seat limit'**
  String get billingQuotaMaxOrgSeats;

  /// No description provided for @billingQuotaMaxFreeOrgs.
  ///
  /// In en, this message translates to:
  /// **'Free organizations limit'**
  String get billingQuotaMaxFreeOrgs;

  /// No description provided for @billingQuotaMaxAttachmentBytes.
  ///
  /// In en, this message translates to:
  /// **'Max single attachment'**
  String get billingQuotaMaxAttachmentBytes;

  /// No description provided for @billingQuotaMaxStorageBytes.
  ///
  /// In en, this message translates to:
  /// **'Total storage limit'**
  String get billingQuotaMaxStorageBytes;

  /// No description provided for @billingQuoteOrderKind.
  ///
  /// In en, this message translates to:
  /// **'Order type'**
  String get billingQuoteOrderKind;

  /// No description provided for @billingQuoteQuotaDecrease.
  ///
  /// In en, this message translates to:
  /// **'Quota changes in this plan'**
  String get billingQuoteQuotaDecrease;

  /// No description provided for @billingQuoteAckCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I understand some quotas will decrease immediately.'**
  String get billingQuoteAckCheckbox;

  /// No description provided for @billingQuoteConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Proceed to payment'**
  String get billingQuoteConfirmBtn;

  /// No description provided for @billingQuoteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan change is not eligible.'**
  String get billingQuoteUnavailable;

  /// No description provided for @billingKindNew.
  ///
  /// In en, this message translates to:
  /// **'New subscription'**
  String get billingKindNew;

  /// No description provided for @billingKindRenew.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get billingKindRenew;

  /// No description provided for @billingKindUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get billingKindUpgrade;

  /// No description provided for @billingKindMonthlyToYearly.
  ///
  /// In en, this message translates to:
  /// **'Monthly to yearly'**
  String get billingKindMonthlyToYearly;

  /// No description provided for @admRuntime.
  ///
  /// In en, this message translates to:
  /// **'Runtime coordination'**
  String get admRuntime;

  /// No description provided for @admRedisHealthy.
  ///
  /// In en, this message translates to:
  /// **'Redis healthy'**
  String get admRedisHealthy;

  /// No description provided for @admRedisUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'Redis unhealthy'**
  String get admRedisUnhealthy;

  /// No description provided for @admAiQuotaManagedNote.
  ///
  /// In en, this message translates to:
  /// **'Daily AI quotas are configured per billing plan under Plans.'**
  String get admAiQuotaManagedNote;

  /// No description provided for @admSubjectType.
  ///
  /// In en, this message translates to:
  /// **'Subject type'**
  String get admSubjectType;

  /// No description provided for @admSubjectUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get admSubjectUser;

  /// No description provided for @admSubjectOrg.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get admSubjectOrg;

  /// No description provided for @admMaxOrgSeats.
  ///
  /// In en, this message translates to:
  /// **'Max organization seats'**
  String get admMaxOrgSeats;

  /// No description provided for @admMaxFreeOrgs.
  ///
  /// In en, this message translates to:
  /// **'Max free organizations'**
  String get admMaxFreeOrgs;

  /// No description provided for @admSubMgmtEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable subscription management'**
  String get admSubMgmtEnabled;

  /// No description provided for @admCheckoutEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable new checkouts'**
  String get admCheckoutEnabled;

  /// No description provided for @admSubjectTarget.
  ///
  /// In en, this message translates to:
  /// **'Username or org ID'**
  String get admSubjectTarget;

  /// No description provided for @orderStatusDeferredConflict.
  ///
  /// In en, this message translates to:
  /// **'Needs reconciliation'**
  String get orderStatusDeferredConflict;

  /// No description provided for @billingCheckoutDeferredTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid (reconciliation needed) · {plan}'**
  String billingCheckoutDeferredTitle(String plan);

  /// No description provided for @billingOrderDeferredConflictMsg.
  ///
  /// In en, this message translates to:
  /// **'Payment received, but this order conflicts with your current subscription and did not add entitlement. Contact support for reconciliation.'**
  String get billingOrderDeferredConflictMsg;

  /// No description provided for @billingQuotaFreeOrgs.
  ///
  /// In en, this message translates to:
  /// **'Free organizations'**
  String get billingQuotaFreeOrgs;

  /// No description provided for @admDeferredConflict.
  ///
  /// In en, this message translates to:
  /// **'Needs reconciliation'**
  String get admDeferredConflict;

  /// No description provided for @attTransferTargetOrg.
  ///
  /// In en, this message translates to:
  /// **'Organization ({name})'**
  String attTransferTargetOrg(String name);

  /// No description provided for @attTransferTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'New owner'**
  String get attTransferTargetLabel;

  /// No description provided for @botGrantApproveBtn.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get botGrantApproveBtn;

  /// No description provided for @botGrantStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get botGrantStatusPending;

  /// No description provided for @botGrantStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get botGrantStatusActive;

  /// No description provided for @botGrantStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get botGrantStatusPaused;

  /// No description provided for @botGrantStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get botGrantStatusRevoked;

  /// No description provided for @botGrantsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Bot grants yet.'**
  String get botGrantsEmpty;

  /// No description provided for @botSelectScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get botSelectScopeLabel;

  /// No description provided for @botGrantUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Bot grant updated.'**
  String get botGrantUpdatedToast;

  /// No description provided for @authAccountCreatedVerifyInviteBound.
  ///
  /// In en, this message translates to:
  /// **'Account created and invite bound. Verify your email, sign in, and confirm joining the workspace.'**
  String get authAccountCreatedVerifyInviteBound;

  /// No description provided for @inviteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm workspace invitation'**
  String get inviteConfirmTitle;

  /// No description provided for @inviteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{inviter} invited you to join \"{scope}\". Join now?'**
  String inviteConfirmBody(String inviter, String scope);

  /// No description provided for @inviteConfirmBodyWithTasks.
  ///
  /// In en, this message translates to:
  /// **'{inviter} invited you to join \"{scope}\" and claim {count} pending tasks. Join now?'**
  String inviteConfirmBodyWithTasks(String inviter, String scope, int count);

  /// No description provided for @inviteConfirmLaterBtn.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get inviteConfirmLaterBtn;

  /// No description provided for @inviteConfirmAcceptBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm & join'**
  String get inviteConfirmAcceptBtn;

  /// No description provided for @inviteAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Joined workspace.'**
  String get inviteAcceptedToast;

  /// No description provided for @inboxInviteShadowSeat.
  ///
  /// In en, this message translates to:
  /// **'Reclaims placeholder seat: {name}'**
  String inboxInviteShadowSeat(String name);

  /// No description provided for @inboxInviteShadowWithTasks.
  ///
  /// In en, this message translates to:
  /// **'Reclaims placeholder seat: {name} ({count} pending tasks)'**
  String inboxInviteShadowWithTasks(String name, int count);

  /// No description provided for @billingSwitchToPersonal.
  ///
  /// In en, this message translates to:
  /// **'Switch to personal billing'**
  String get billingSwitchToPersonal;

  /// No description provided for @admActiveSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Active subscriptions'**
  String get admActiveSubscriptions;

  /// No description provided for @admNetRevenue.
  ///
  /// In en, this message translates to:
  /// **'Net revenue ({currency})'**
  String admNetRevenue(String currency);

  /// No description provided for @admRefundedAmount.
  ///
  /// In en, this message translates to:
  /// **'Refunded {amount}'**
  String admRefundedAmount(String amount);

  /// No description provided for @composerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type a task, or paste chat logs and meeting notes...'**
  String get composerPlaceholder;

  /// No description provided for @composerPlaceholderNoAi.
  ///
  /// In en, this message translates to:
  /// **'Type a plan or paste notes (AI disabled; use New task)'**
  String get composerPlaceholderNoAi;

  /// No description provided for @composerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get composerSubmit;

  /// No description provided for @composerClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get composerClear;

  /// No description provided for @composerHintSlash.
  ///
  /// In en, this message translates to:
  /// **'commands'**
  String get composerHintSlash;

  /// No description provided for @composerHintAt.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get composerHintAt;

  /// No description provided for @composerAcCommands.
  ///
  /// In en, this message translates to:
  /// **'Commands'**
  String get composerAcCommands;

  /// No description provided for @composerAcMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get composerAcMembers;

  /// No description provided for @composerMemberShadow.
  ///
  /// In en, this message translates to:
  /// **'Unclaimed'**
  String get composerMemberShadow;

  /// No description provided for @composerMemberActive.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get composerMemberActive;

  /// No description provided for @composerCmdAssignLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign task'**
  String get composerCmdAssignLabel;

  /// No description provided for @composerCmdAssignDesc.
  ///
  /// In en, this message translates to:
  /// **'Assign to a member and check schedule conflicts'**
  String get composerCmdAssignDesc;

  /// No description provided for @composerCmdPrivateLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal task'**
  String get composerCmdPrivateLabel;

  /// No description provided for @composerCmdPrivateDesc.
  ///
  /// In en, this message translates to:
  /// **'Visible only to you; others see busy time only'**
  String get composerCmdPrivateDesc;

  /// No description provided for @composerCmdNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Import notes'**
  String get composerCmdNotesLabel;

  /// No description provided for @composerCmdNotesDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract tasks from chat logs or meeting notes'**
  String get composerCmdNotesDesc;

  /// No description provided for @composerCmdPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Break down goal'**
  String get composerCmdPlanLabel;

  /// No description provided for @composerCmdPlanDesc.
  ///
  /// In en, this message translates to:
  /// **'Split goals into assigned steps without conflicts'**
  String get composerCmdPlanDesc;

  /// No description provided for @composerCmdBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch import'**
  String get composerCmdBatchLabel;

  /// No description provided for @composerCmdBatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Parse long text and review tasks in bulk'**
  String get composerCmdBatchDesc;

  /// No description provided for @dateNextDayShort.
  ///
  /// In en, this message translates to:
  /// **'+1d'**
  String get dateNextDayShort;

  /// No description provided for @weekContinuedFromPrev.
  ///
  /// In en, this message translates to:
  /// **'Cont.'**
  String get weekContinuedFromPrev;

  /// No description provided for @fieldEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get fieldEndTime;

  /// No description provided for @schedOvernightTag.
  ///
  /// In en, this message translates to:
  /// **'Overnight · +1d {time}'**
  String schedOvernightTag(String time);

  /// No description provided for @schedEndTimeRangeErr.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time and within 24 hours'**
  String get schedEndTimeRangeErr;

  /// No description provided for @fieldFlexWindowEnd.
  ///
  /// In en, this message translates to:
  /// **'Flexible deadline'**
  String get fieldFlexWindowEnd;

  /// No description provided for @schedFlexWindowBefore.
  ///
  /// In en, this message translates to:
  /// **'Before {date}'**
  String schedFlexWindowBefore(String date);

  /// No description provided for @schedFlexWindowClear.
  ///
  /// In en, this message translates to:
  /// **'Clear deadline'**
  String get schedFlexWindowClear;

  /// No description provided for @schedOvernightContTag.
  ///
  /// In en, this message translates to:
  /// **'↳ Cont.'**
  String get schedOvernightContTag;

  /// No description provided for @schedPendingChangesBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending changes'**
  String get schedPendingChangesBadge;

  /// No description provided for @composerChunkEstimate.
  ///
  /// In en, this message translates to:
  /// **'~{count} chunks'**
  String composerChunkEstimate(int count);

  /// No description provided for @composerRadarBusy.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} busy'**
  String composerRadarBusy(String name, int count);

  /// No description provided for @composerRadarFree.
  ///
  /// In en, this message translates to:
  /// **'{name}: free'**
  String composerRadarFree(String name);

  /// No description provided for @composerRadarUseSlot.
  ///
  /// In en, this message translates to:
  /// **'Use {slot}'**
  String composerRadarUseSlot(String slot);

  /// No description provided for @composerPerspectivePrompt.
  ///
  /// In en, this message translates to:
  /// **'Looks like a pasted message — pick who is speaking:'**
  String get composerPerspectivePrompt;

  /// No description provided for @composerPerspectiveToMe.
  ///
  /// In en, this message translates to:
  /// **'Sent to me'**
  String get composerPerspectiveToMe;

  /// No description provided for @composerPerspectiveFromMe.
  ///
  /// In en, this message translates to:
  /// **'Sent by me'**
  String get composerPerspectiveFromMe;

  /// No description provided for @composerPerspectiveGroup.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get composerPerspectiveGroup;

  /// No description provided for @composerPerspectiveRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get composerPerspectiveRecipient;

  /// No description provided for @composerPerspectiveDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get composerPerspectiveDismiss;

  /// No description provided for @negCounterOffer.
  ///
  /// In en, this message translates to:
  /// **'Counter-offer'**
  String get negCounterOffer;

  /// No description provided for @negCounterSend.
  ///
  /// In en, this message translates to:
  /// **'Send counter-offer'**
  String get negCounterSend;

  /// No description provided for @negCounterNeedTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a start time for exact mode'**
  String get negCounterNeedTime;

  /// No description provided for @desktopDevWebhookScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All workspaces'**
  String get desktopDevWebhookScopeAll;

  /// No description provided for @desktopDevWebhookScopeAria.
  ///
  /// In en, this message translates to:
  /// **'Webhook workspace'**
  String get desktopDevWebhookScopeAria;

  /// No description provided for @desktopDevWebhookEventsAll.
  ///
  /// In en, this message translates to:
  /// **'All events (*)'**
  String get desktopDevWebhookEventsAll;

  /// No description provided for @desktopLinksBridgeDeliverablePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Deliverable (optional)'**
  String get desktopLinksBridgeDeliverablePlaceholder;

  /// No description provided for @desktopLinksBridgePeerUrlPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Peer webhook URL (optional)'**
  String get desktopLinksBridgePeerUrlPlaceholder;

  /// No description provided for @desktopLinksBridgeDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get desktopLinksBridgeDueLabel;

  /// No description provided for @desktopLinksBridgeTitleErr.
  ///
  /// In en, this message translates to:
  /// **'Title must be at most 30 visual units (15 CJK chars)'**
  String get desktopLinksBridgeTitleErr;

  /// No description provided for @desktopLinksBridgeUrlErr.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http/https URL'**
  String get desktopLinksBridgeUrlErr;

  /// No description provided for @ingestDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Duration must be between 1 and 1440 minutes'**
  String get ingestDurationInvalid;

  /// No description provided for @botNoScopesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No workspaces available to grant.'**
  String get botNoScopesAvailable;

  /// No description provided for @desktopDevWebhookPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get desktopDevWebhookPause;

  /// No description provided for @desktopDevWebhookResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get desktopDevWebhookResume;

  /// No description provided for @desktopLinksRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove workspace link with \"{name}\"?'**
  String desktopLinksRemoveConfirm(String name);

  /// No description provided for @desktopLinksBridgeRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get desktopLinksBridgeRevoke;

  /// No description provided for @desktopLinksBridgeRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revoke federation bridge \"{id}\"?'**
  String desktopLinksBridgeRevokeConfirm(String id);

  /// No description provided for @schedJumpToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get schedJumpToday;

  /// No description provided for @schedAddOnDay.
  ///
  /// In en, this message translates to:
  /// **'Add task on {day}'**
  String schedAddOnDay(String day);

  /// No description provided for @admReconcileResolve.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get admReconcileResolve;

  /// No description provided for @admReconcileResolveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this deferred order as reconciled without adding extra entitlement?'**
  String get admReconcileResolveConfirm;

  /// No description provided for @admReconcileRefund.
  ///
  /// In en, this message translates to:
  /// **'Mark refunded'**
  String get admReconcileRefund;

  /// No description provided for @admReconcileRefundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this deferred order as refunded?'**
  String get admReconcileRefundConfirm;

  /// No description provided for @factRefsBtn.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get factRefsBtn;

  /// No description provided for @factRefsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active tasks reference this fact.'**
  String get factRefsEmpty;

  /// No description provided for @factRefsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load referenced tasks.'**
  String get factRefsLoadFailed;

  /// No description provided for @factRefsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks referencing {label}'**
  String factRefsDialogTitle(String label);

  /// No description provided for @rebalanceTriggerBtn.
  ///
  /// In en, this message translates to:
  /// **'Rebalance'**
  String get rebalanceTriggerBtn;

  /// No description provided for @rebalanceDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Initiate cross-team rebalance'**
  String get rebalanceDialogTitle;

  /// No description provided for @rebalanceDialogDesc.
  ///
  /// In en, this message translates to:
  /// **'Request a slot in {scope} without revealing other workspace details.'**
  String rebalanceDialogDesc(String scope);

  /// No description provided for @rebalanceMemberLabel.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get rebalanceMemberLabel;

  /// No description provided for @rebalanceTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get rebalanceTitleLabel;

  /// No description provided for @rebalanceMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Select a member and enter a task title.'**
  String get rebalanceMissingFields;

  /// No description provided for @rebalanceSentToast.
  ///
  /// In en, this message translates to:
  /// **'Rebalance request sent.'**
  String get rebalanceSentToast;

  /// No description provided for @rebalanceSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get rebalanceSubmitBtn;

  /// No description provided for @wsWorkPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Work hours preset'**
  String get wsWorkPresetLabel;

  /// No description provided for @wsPresetStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (09:00–18:00)'**
  String get wsPresetStandard;

  /// No description provided for @wsPresetDev.
  ///
  /// In en, this message translates to:
  /// **'Dev (10:00–20:00)'**
  String get wsPresetDev;

  /// No description provided for @wsPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get wsPresetCustom;

  /// No description provided for @wsLiaisonLabel.
  ///
  /// In en, this message translates to:
  /// **'Liaison'**
  String get wsLiaisonLabel;

  /// No description provided for @orgShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get orgShowArchived;

  /// No description provided for @orgAuditFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by action...'**
  String get orgAuditFilterHint;

  /// No description provided for @orgAuditFilterBtn.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get orgAuditFilterBtn;

  /// No description provided for @orgAuditLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get orgAuditLoadMore;

  /// No description provided for @botGrantPermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get botGrantPermsLabel;

  /// No description provided for @botGrantExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Grant expiry'**
  String get botGrantExpiryLabel;

  /// No description provided for @botGrantEditPermsBtn.
  ///
  /// In en, this message translates to:
  /// **'Edit perms'**
  String get botGrantEditPermsBtn;

  /// No description provided for @webhookEditEventsBtn.
  ///
  /// In en, this message translates to:
  /// **'Edit events'**
  String get webhookEditEventsBtn;

  /// No description provided for @negCounterChecklistErr.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 steps, each within 50 visual units (25 CJK chars)'**
  String get negCounterChecklistErr;

  /// No description provided for @negCounterChecklistHint.
  ///
  /// In en, this message translates to:
  /// **'One step per line (max 3)'**
  String get negCounterChecklistHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
