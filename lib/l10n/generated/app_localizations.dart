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
  /// **'Join \"{scopeName}\" (invited by {inviter})'**
  String authInvitePreview(String scopeName, String inviter);

  /// No description provided for @authInvitePreviewWithTasks.
  ///
  /// In en, this message translates to:
  /// **'Join \"{scopeName}\" (invited by {inviter}, {count, plural, =1{1 task to claim} other{{count} tasks to claim}})'**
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
