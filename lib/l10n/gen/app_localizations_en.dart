// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Orqestra';

  @override
  String get pageNotFound => 'Page not found. Back to Command Center';

  @override
  String get navCommand => 'Command Center';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navChats => 'Chats';

  @override
  String get settingsLabel => 'Settings';

  @override
  String get pressBackAgain => 'Press back again to exit';

  @override
  String get newChat => 'New chat';

  @override
  String get captureTitle => 'Quick capture';

  @override
  String get captureHint => 'Idea, task, or anything to follow up';

  @override
  String get captureEntity => 'Entity';

  @override
  String get captureNoEntity => 'No entity';

  @override
  String get captureSaved => 'Saved to Inbox';

  @override
  String get save => 'Save';

  @override
  String get loginSubtitle =>
      'Your company\'s work on the phone. Sign in with your Orqestra account email.';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailInvalid => 'Enter a valid email';

  @override
  String get loginSendLink => 'Send sign-in link';

  @override
  String get loginSendFailed =>
      'The link could not be sent. Try again shortly.';

  @override
  String loginCheckEmail(String email) {
    return 'Open the link sent to $email';
  }

  @override
  String get loginWaiting =>
      'This screen continues by itself once the link is opened.';

  @override
  String get loginExpired => 'The link expired. Send a new one.';

  @override
  String get loginRevoked =>
      'This device was signed out or has no access. Sign in again.';

  @override
  String get languageIndonesian => 'Indonesian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesianShort => 'ID';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String approvalWants(String tool) {
    return 'Wants to use $tool';
  }

  @override
  String get approvalAllowOnce => 'Allow once';

  @override
  String get approvalDeny => 'Deny';

  @override
  String get approvalAllowed => 'Allowed';

  @override
  String get approvalDenied => 'Denied';

  @override
  String get decisionAllow => 'Allowed';

  @override
  String get decisionDeny => 'Denied';

  @override
  String approvalAlreadyDesktop(String decision) {
    return 'Already answered on the desktop: $decision';
  }

  @override
  String approvalAlreadyMobile(String decision) {
    return 'Already answered from a phone: $decision';
  }

  @override
  String get approvalExpired => 'Expired; the agent no longer waits';

  @override
  String get openChat => 'Open chat';

  @override
  String get errorNetwork => 'Could not reach the server';

  @override
  String get sectionJobs => 'Sent from this phone';

  @override
  String get sectionRuns => 'Running now';

  @override
  String get sectionEntities => 'Entities';

  @override
  String get emptyRuns => 'No agent is running';

  @override
  String get emptyEntities => 'No entities synced yet';

  @override
  String get neverSynced => 'Not synced yet';

  @override
  String lastSynced(String when) {
    return 'Synced $when';
  }

  @override
  String unsentCount(int n) {
    return '$n not sent yet';
  }

  @override
  String get syncFailed => 'last sync failed';

  @override
  String get jobUnsent => 'Not sent yet';

  @override
  String jobPending(String device) {
    return 'Waiting for $device';
  }

  @override
  String jobClaimed(String device) {
    return 'Running on $device';
  }

  @override
  String get jobDone => 'Done';

  @override
  String jobFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String get emptyInbox => 'Inbox is empty';

  @override
  String get inboxRunDone => 'Run finished';

  @override
  String get inboxRunFailed => 'Run failed';

  @override
  String get inboxCapture => 'Knowledge capture';

  @override
  String get inboxNote => 'Note';

  @override
  String get inboxResolve => 'Done';

  @override
  String get inboxResolved => 'Marked done';

  @override
  String get emptyChats => 'No synced chats yet';

  @override
  String get untitledChat => 'Untitled chat';

  @override
  String get messageQueued => 'Sent; the desktop runs it next';

  @override
  String get showTools => 'Show tool output';

  @override
  String get hideTools => 'Hide tool output';

  @override
  String get chatLoadFailed => 'Could not load this chat. Tap to retry.';

  @override
  String get composerHint => 'Message the agent';

  @override
  String get composerHintBusy =>
      'Agent is working; your message waits its turn';

  @override
  String get send => 'Send';

  @override
  String get newChatProject => 'Project';

  @override
  String get newChatNoProjects =>
      'No project has a folder yet. Set one on the desktop (Project → folder).';

  @override
  String get newChatAgent => 'Agent';

  @override
  String get newChatDevice => 'Run on';

  @override
  String get newChatPrompt => 'First prompt';

  @override
  String get newChatStart => 'Start';

  @override
  String get newChatPickProject => 'Pick a project first';

  @override
  String get newChatNoDevice => 'No desktop is signed in to this account';

  @override
  String newChatSent(String device) {
    return 'Sent to $device';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get executorTitle => 'Executor device';

  @override
  String get executorSubtitle =>
      'New chats from this phone run here. Pick one that stays on.';

  @override
  String get none => 'None';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage =>
      'This device\'s token is revoked and the cached data on this phone is deleted.';

  @override
  String get darkModeTitle => 'Dark mode';

  @override
  String get languageTitle => 'Language';

  @override
  String get versionTitle => 'Version';

  @override
  String get connectionOnline => 'Online';

  @override
  String get connectionOffline => 'Offline';

  @override
  String get connectionReconnecting => 'Reconnecting…';

  @override
  String get projectNoFolder => 'No folder';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPlanned => 'Planned';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get syncing => 'Syncing…';

  @override
  String statusWaiting(int n) {
    return '$n waiting for you';
  }

  @override
  String statusInbox(int n) {
    return '$n in Inbox';
  }

  @override
  String statusRunning(int n) {
    return '$n running';
  }

  @override
  String get inboxSwipeHint => 'Swipe left to mark done';

  @override
  String get captureEntityPick => 'Add entity';

  @override
  String captureEntityIs(String name) {
    return 'Entity: $name';
  }

  @override
  String get choose => 'Choose';

  @override
  String get newChatNoPrompt => 'Write the first prompt';

  @override
  String get newChatPromptHint => 'What should the agent do?';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get loginServerLabel => 'Server URL (https://…)';

  @override
  String get loginServerHint => 'The address of your own orqestra-sync server.';

  @override
  String get loginServerInvalid => 'Enter a valid https:// server URL';

  @override
  String get serverTitle => 'Server';

  @override
  String get changeServer => 'Change server';

  @override
  String get changeServerTitle => 'Change server?';

  @override
  String get changeServerMessage =>
      'You are signed out and the cached data on this phone is deleted. Then enter the new server URL.';

  @override
  String get navCommandShort => 'Command';

  @override
  String get inboxSummary => 'Morning summary';

  @override
  String get chatPaneEmpty => 'Pick a chat on the left';

  @override
  String get inboxPaneEmpty => 'Pick an inbox item on the left';

  @override
  String quickPromptHint(String agent) {
    return 'Throw a task at $agent…';
  }

  @override
  String get quickPromptSend => 'Send';

  @override
  String quickPromptIn(String project) {
    return 'in $project';
  }

  @override
  String get sectionChats => 'Sessions';
}
