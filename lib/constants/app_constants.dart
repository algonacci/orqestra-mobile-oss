import 'package:flutter/material.dart';

class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String inbox = '/inbox';
  static const String chats = '/chats';
  static const String settings = '/settings';
  static const String newChat = '/new-chat';
  static const String talker = '/talker';
}

String chatPath(String uid) => '${AppRoutes.chats}/$uid';

class PrefKeys {
  static const String isDarkMode = 'is_dark_mode';
  static const String animationEnabled = 'animation_enabled';
  static const String executor = 'executor_device';
  static const String lastRuntime = 'last_runtime';
  static const String lastProject = 'last_project';
  static const String serverUrl = 'server_url';
}

class AppDurations {
  static const veryShort = Duration(milliseconds: 100);
  static const short = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 400);
  static const long = Duration(milliseconds: 600);
  static const exitWarning = Duration(seconds: 2);
}

class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

class BorderRadiusRadius {
  static const small = 4.0;
  static const medium = 8.0;
  static const large = 12.0;
  static const xl = 16.0;
}

class IconSizes {
  static const small = 16.0;
  static const medium = 24.0;
  static const large = 32.0;
}

class ToastConfig {
  static const autoCloseDuration = Duration(seconds: 2);
  static const margin = EdgeInsets.all(Spacing.md);
}

class NavRailConfig {
  static const railWidth = 72.0;
  static const expandedWidth = 200.0;
  static const iconSize = 24.0;
}

class AppInfo {
  static const String version = '0.1.0';
}

/// Agent runtimes a desktop can run (the desktop's agent IDs). The desktop
/// refuses one it does not have installed.
const List<String> kRuntimes = ['claude', 'codex', 'opencode', 'pi', 'dsh'];

class ConnectivityConfig {
  static const String pingUrl = 'https://connectivitycheck.gstatic.com/generate_204';
  static const Duration pingTimeout = Duration(seconds: 5);
  static const Duration checkInterval = Duration(seconds: 15);
  static const Duration revalidationDelay = Duration(seconds: 2);
}
