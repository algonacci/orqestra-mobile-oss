import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/tokens.dart';

/// Agent output and inbox bodies are Markdown; render them in the app's
/// palette with monospace code, the way the desktop shows them.
class Md extends StatelessWidget {
  const Md(this.text, {this.fontSize = 15, super.key});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final mono = monoFamily(context);
    final base = TextStyle(color: t.text, fontSize: fontSize, height: 1.45);
    final sheet = MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: base,
      listBullet: base,
      strong: const TextStyle(fontWeight: FontWeight.w700),
      em: const TextStyle(fontStyle: FontStyle.italic),
      a: TextStyle(color: t.accent, decoration: TextDecoration.underline),
      h1: base.copyWith(fontSize: fontSize + 6, fontWeight: FontWeight.w700, height: 1.3),
      h2: base.copyWith(fontSize: fontSize + 4, fontWeight: FontWeight.w700, height: 1.3),
      h3: base.copyWith(fontSize: fontSize + 2, fontWeight: FontWeight.w600, height: 1.3),
      h4: base.copyWith(fontWeight: FontWeight.w600),
      h5: base.copyWith(fontWeight: FontWeight.w600),
      h6: base.copyWith(fontWeight: FontWeight.w600, color: t.muted),
      code: TextStyle(fontFamily: mono, fontSize: fontSize - 2, color: t.text, backgroundColor: t.attention),
      codeblockPadding: const EdgeInsets.all(10),
      codeblockDecoration: BoxDecoration(color: t.surface, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(8)),
      blockquote: base.copyWith(color: t.muted),
      blockquotePadding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
      blockquoteDecoration: BoxDecoration(border: Border(left: BorderSide(color: t.gold, width: 3))),
      tableHead: base.copyWith(fontWeight: FontWeight.w600, fontSize: fontSize - 1),
      tableBody: base.copyWith(fontSize: fontSize - 1),
      tableBorder: TableBorder.all(color: t.border),
      tableCellsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      horizontalRuleDecoration: BoxDecoration(border: Border(top: BorderSide(color: t.border))),
      blockSpacing: 10,
    );
    return MarkdownBody(data: text, selectable: true, styleSheet: sheet, softLineBreak: true, onTapLink: (_, href, _) => openLink(href));
  }
}

/// Agent output is untrusted: only web links open, always outside the app.
Future<void> openLink(String? href) async {
  final uri = Uri.tryParse(href ?? '');
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
