import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Orqestra'**
  String get appTitle;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found. Back to Command Center'**
  String get pageNotFound;

  /// No description provided for @navCommand.
  ///
  /// In en, this message translates to:
  /// **'Command Center'**
  String get navCommand;

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsLabel;

  /// No description provided for @pressBackAgain.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgain;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick capture'**
  String get captureTitle;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'Idea, task, or anything to follow up'**
  String get captureHint;

  /// No description provided for @captureEntity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get captureEntity;

  /// No description provided for @captureNoEntity.
  ///
  /// In en, this message translates to:
  /// **'No entity'**
  String get captureNoEntity;

  /// No description provided for @captureSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to Inbox'**
  String get captureSaved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your company\'s work on the phone. Sign in with your Orqestra account email.'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get loginEmailInvalid;

  /// No description provided for @loginSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send sign-in link'**
  String get loginSendLink;

  /// No description provided for @loginSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be sent. Try again shortly.'**
  String get loginSendFailed;

  /// No description provided for @loginCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Open the link sent to {email}'**
  String loginCheckEmail(String email);

  /// No description provided for @loginWaiting.
  ///
  /// In en, this message translates to:
  /// **'This screen continues by itself once the link is opened.'**
  String get loginWaiting;

  /// No description provided for @loginExpired.
  ///
  /// In en, this message translates to:
  /// **'The link expired. Send a new one.'**
  String get loginExpired;

  /// No description provided for @loginRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out or has no access. Sign in again.'**
  String get loginRevoked;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesianShort.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get languageIndonesianShort;

  /// No description provided for @languageEnglishShort.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageEnglishShort;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hoursAgo(int n);

  /// No description provided for @approvalWants.
  ///
  /// In en, this message translates to:
  /// **'Wants to use {tool}'**
  String approvalWants(String tool);

  /// No description provided for @approvalAllowOnce.
  ///
  /// In en, this message translates to:
  /// **'Allow once'**
  String get approvalAllowOnce;

  /// No description provided for @approvalDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get approvalDeny;

  /// No description provided for @approvalAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get approvalAllowed;

  /// No description provided for @approvalDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get approvalDenied;

  /// No description provided for @decisionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get decisionAllow;

  /// No description provided for @decisionDeny.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get decisionDeny;

  /// No description provided for @approvalAlreadyDesktop.
  ///
  /// In en, this message translates to:
  /// **'Already answered on the desktop: {decision}'**
  String approvalAlreadyDesktop(String decision);

  /// No description provided for @approvalAlreadyMobile.
  ///
  /// In en, this message translates to:
  /// **'Already answered from a phone: {decision}'**
  String approvalAlreadyMobile(String decision);

  /// No description provided for @approvalExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired; the agent no longer waits'**
  String get approvalExpired;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get openChat;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server'**
  String get errorNetwork;

  /// No description provided for @sectionJobs.
  ///
  /// In en, this message translates to:
  /// **'Sent from this phone'**
  String get sectionJobs;

  /// No description provided for @sectionRuns.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get sectionRuns;

  /// No description provided for @sectionEntities.
  ///
  /// In en, this message translates to:
  /// **'Entities'**
  String get sectionEntities;

  /// No description provided for @emptyRuns.
  ///
  /// In en, this message translates to:
  /// **'No agent is running'**
  String get emptyRuns;

  /// No description provided for @emptyEntities.
  ///
  /// In en, this message translates to:
  /// **'No entities synced yet'**
  String get emptyEntities;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get neverSynced;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String lastSynced(String when);

  /// No description provided for @unsentCount.
  ///
  /// In en, this message translates to:
  /// **'{n} not sent yet'**
  String unsentCount(int n);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'last sync failed'**
  String get syncFailed;

  /// No description provided for @jobUnsent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get jobUnsent;

  /// No description provided for @jobPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {device}'**
  String jobPending(String device);

  /// No description provided for @jobClaimed.
  ///
  /// In en, this message translates to:
  /// **'Running on {device}'**
  String jobClaimed(String device);

  /// No description provided for @jobDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get jobDone;

  /// No description provided for @jobFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String jobFailed(String error);

  /// No description provided for @emptyInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox is empty'**
  String get emptyInbox;

  /// No description provided for @inboxRunDone.
  ///
  /// In en, this message translates to:
  /// **'Run finished'**
  String get inboxRunDone;

  /// No description provided for @inboxRunFailed.
  ///
  /// In en, this message translates to:
  /// **'Run failed'**
  String get inboxRunFailed;

  /// No description provided for @inboxCapture.
  ///
  /// In en, this message translates to:
  /// **'Knowledge capture'**
  String get inboxCapture;

  /// No description provided for @inboxNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get inboxNote;

  /// No description provided for @inboxResolve.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get inboxResolve;

  /// No description provided for @inboxResolved.
  ///
  /// In en, this message translates to:
  /// **'Marked done'**
  String get inboxResolved;

  /// No description provided for @emptyChats.
  ///
  /// In en, this message translates to:
  /// **'No synced chats yet'**
  String get emptyChats;

  /// No description provided for @untitledChat.
  ///
  /// In en, this message translates to:
  /// **'Untitled chat'**
  String get untitledChat;

  /// No description provided for @messageQueued.
  ///
  /// In en, this message translates to:
  /// **'Sent; the desktop runs it next'**
  String get messageQueued;

  /// No description provided for @showTools.
  ///
  /// In en, this message translates to:
  /// **'Show tool output'**
  String get showTools;

  /// No description provided for @hideTools.
  ///
  /// In en, this message translates to:
  /// **'Hide tool output'**
  String get hideTools;

  /// No description provided for @chatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this chat. Tap to retry.'**
  String get chatLoadFailed;

  /// No description provided for @composerHint.
  ///
  /// In en, this message translates to:
  /// **'Message the agent'**
  String get composerHint;

  /// No description provided for @composerHintBusy.
  ///
  /// In en, this message translates to:
  /// **'Agent is working; your message waits its turn'**
  String get composerHintBusy;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @newChatProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get newChatProject;

  /// No description provided for @newChatNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No project has a folder yet. Set one on the desktop (Project → folder).'**
  String get newChatNoProjects;

  /// No description provided for @newChatAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get newChatAgent;

  /// No description provided for @newChatDevice.
  ///
  /// In en, this message translates to:
  /// **'Run on'**
  String get newChatDevice;

  /// No description provided for @newChatPrompt.
  ///
  /// In en, this message translates to:
  /// **'First prompt'**
  String get newChatPrompt;

  /// No description provided for @newChatStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get newChatStart;

  /// No description provided for @newChatPickProject.
  ///
  /// In en, this message translates to:
  /// **'Pick a project first'**
  String get newChatPickProject;

  /// No description provided for @newChatNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No desktop is signed in to this account'**
  String get newChatNoDevice;

  /// No description provided for @newChatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {device}'**
  String newChatSent(String device);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @executorTitle.
  ///
  /// In en, this message translates to:
  /// **'Executor device'**
  String get executorTitle;

  /// No description provided for @executorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New chats from this phone run here. Pick one that stays on.'**
  String get executorSubtitle;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'This device\'s token is revoked and the cached data on this phone is deleted.'**
  String get signOutMessage;

  /// No description provided for @darkModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkModeTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @versionTitle.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionTitle;

  /// No description provided for @connectionOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get connectionOnline;

  /// No description provided for @connectionOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get connectionOffline;

  /// No description provided for @connectionReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get connectionReconnecting;

  /// No description provided for @projectNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get projectNoFolder;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get statusPlanned;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'{n} waiting for you'**
  String statusWaiting(int n);

  /// No description provided for @statusInbox.
  ///
  /// In en, this message translates to:
  /// **'{n} in Inbox'**
  String statusInbox(int n);

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'{n} running'**
  String statusRunning(int n);

  /// No description provided for @inboxSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to mark done'**
  String get inboxSwipeHint;

  /// No description provided for @captureEntityPick.
  ///
  /// In en, this message translates to:
  /// **'Add entity'**
  String get captureEntityPick;

  /// No description provided for @captureEntityIs.
  ///
  /// In en, this message translates to:
  /// **'Entity: {name}'**
  String captureEntityIs(String name);

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @newChatNoPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write the first prompt'**
  String get newChatNoPrompt;

  /// No description provided for @newChatPromptHint.
  ///
  /// In en, this message translates to:
  /// **'What should the agent do?'**
  String get newChatPromptHint;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @loginServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL (https://…)'**
  String get loginServerLabel;

  /// No description provided for @loginServerHint.
  ///
  /// In en, this message translates to:
  /// **'The address of your own orqestra-sync server.'**
  String get loginServerHint;

  /// No description provided for @loginServerInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid https:// server URL'**
  String get loginServerInvalid;

  /// No description provided for @serverTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverTitle;

  /// No description provided for @changeServer.
  ///
  /// In en, this message translates to:
  /// **'Change server'**
  String get changeServer;

  /// No description provided for @changeServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Change server?'**
  String get changeServerTitle;

  /// No description provided for @changeServerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are signed out and the cached data on this phone is deleted. Then enter the new server URL.'**
  String get changeServerMessage;

  /// No description provided for @navCommandShort.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get navCommandShort;

  /// No description provided for @inboxSummary.
  ///
  /// In en, this message translates to:
  /// **'Morning summary'**
  String get inboxSummary;

  /// No description provided for @chatPaneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick a chat on the left'**
  String get chatPaneEmpty;

  /// No description provided for @inboxPaneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick an inbox item on the left'**
  String get inboxPaneEmpty;

  /// No description provided for @quickPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Throw a task at {agent}…'**
  String quickPromptHint(String agent);

  /// No description provided for @quickPromptSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get quickPromptSend;

  /// No description provided for @quickPromptIn.
  ///
  /// In en, this message translates to:
  /// **'in {project}'**
  String quickPromptIn(String project);

  /// No description provided for @sectionChats.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sectionChats;

  /// No description provided for @sectionEvents.
  ///
  /// In en, this message translates to:
  /// **'Latest events'**
  String get sectionEvents;

  /// No description provided for @emptyEvents.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get emptyEvents;

  /// No description provided for @loginScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR from desktop'**
  String get loginScanQr;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair desktop'**
  String get pairTitle;

  /// No description provided for @pairClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pairClose;

  /// No description provided for @pairHelp.
  ///
  /// In en, this message translates to:
  /// **'How pairing works'**
  String get pairHelp;

  /// No description provided for @pairHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing a desktop'**
  String get pairHelpTitle;

  /// No description provided for @pairHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR that Orqestra desktop shows under Settings → Sync → Pair phone. This phone reads it straight from the screen; nothing is picked from the gallery.'**
  String get pairHelpBody;

  /// No description provided for @pairTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn the light on'**
  String get pairTorchOn;

  /// No description provided for @pairTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn the light off'**
  String get pairTorchOff;

  /// No description provided for @pairScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Point at the QR on your Mac'**
  String get pairScanTitle;

  /// No description provided for @pairScanHint.
  ///
  /// In en, this message translates to:
  /// **'In Orqestra desktop open Settings → Sync → Pair phone.'**
  String get pairScanHint;

  /// No description provided for @pairStepScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get pairStepScan;

  /// No description provided for @pairStepMatch.
  ///
  /// In en, this message translates to:
  /// **'Match the code'**
  String get pairStepMatch;

  /// No description provided for @pairStepAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get pairStepAllow;

  /// No description provided for @pairDetected.
  ///
  /// In en, this message translates to:
  /// **'QR read'**
  String get pairDetected;

  /// No description provided for @pairContacting.
  ///
  /// In en, this message translates to:
  /// **'Contacting {host}…'**
  String pairContacting(String host);

  /// No description provided for @pairVerifyConnected.
  ///
  /// In en, this message translates to:
  /// **'Server · {host}'**
  String pairVerifyConnected(String host);

  /// No description provided for @pairVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Match this code with your Mac'**
  String get pairVerifyTitle;

  /// No description provided for @pairVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'This code is for this phone only. If it does not match the screen, do not tap Allow.'**
  String get pairVerifyNote;

  /// No description provided for @pairVerifyMacShows.
  ///
  /// In en, this message translates to:
  /// **'The Mac shows \"{device} wants to sign in. Check code {code}\" with an Allow button.'**
  String pairVerifyMacShows(String device, String code);

  /// No description provided for @pairInvalid.
  ///
  /// In en, this message translates to:
  /// **'That is not an Orqestra pairing code.'**
  String get pairInvalid;

  /// No description provided for @pairCheckCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get pairCheckCodeLabel;

  /// No description provided for @pairWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval on the Mac'**
  String get pairWaiting;

  /// No description provided for @pairSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone connected'**
  String get pairSuccessTitle;

  /// No description provided for @pairSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'This phone can now send prompts and answer agent permissions on {host}.'**
  String pairSuccessBody(String host);

  /// No description provided for @pairStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get pairStart;

  /// No description provided for @pairScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get pairScanAgain;

  /// No description provided for @pairBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get pairBack;

  /// No description provided for @pairOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get pairOpenSettings;

  /// No description provided for @pairErrUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'This QR is already used'**
  String get pairErrUsedTitle;

  /// No description provided for @pairErrUsedBody.
  ///
  /// In en, this message translates to:
  /// **'Another device scanned it first, or it expired. Make a new QR on the Mac and scan again.'**
  String get pairErrUsedBody;

  /// No description provided for @pairErrDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Denied on the Mac'**
  String get pairErrDeniedTitle;

  /// No description provided for @pairErrDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'The desktop rejected this phone. Scan a new QR and allow it there.'**
  String get pairErrDeniedBody;

  /// No description provided for @pairErrTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'No answer from the Mac'**
  String get pairErrTimeoutTitle;

  /// No description provided for @pairErrTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'The code expired before the desktop allowed it. Scan a new QR.'**
  String get pairErrTimeoutBody;

  /// No description provided for @pairErrNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server'**
  String get pairErrNetworkTitle;

  /// No description provided for @pairErrNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer. Check the address on the Mac and this phone\'s connection.'**
  String get pairErrNetworkBody;

  /// No description provided for @pairErrCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get pairErrCameraTitle;

  /// No description provided for @pairErrCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Orqestra needs the camera to read the QR. Turn it on in Settings.'**
  String get pairErrCameraBody;

  /// No description provided for @pairErrInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Not an Orqestra QR'**
  String get pairErrInvalidTitle;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
