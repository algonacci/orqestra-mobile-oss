import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Opens this app's page in the OS settings, where a denied camera permission
/// is turned back on. Flutter has no API for the permission itself, so the
/// deep link is the only route the user has.
Future<bool> openAppSettings() async {
  final uri = Uri.parse(Platform.isIOS ? 'app-settings:' : 'package:io.github.algonacci.orqestra');
  if (await canLaunchUrl(uri)) return launchUrl(uri, mode: LaunchMode.externalApplication);
  return launchUrl(Uri.parse('app-settings:'), mode: LaunchMode.externalApplication);
}
