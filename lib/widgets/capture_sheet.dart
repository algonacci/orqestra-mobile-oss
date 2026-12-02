import 'package:flutter/material.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../state/models.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../utils/toast_helper.dart';
import 'adaptive.dart';

/// Quick capture: a note that lands in every desktop's Inbox.
Future<void> showCaptureSheet(BuildContext context) => showSheet(context, (_) => const _CaptureSheet());

class _CaptureSheet extends StatefulWidget {
  const _CaptureSheet();

  @override
  State<_CaptureSheet> createState() => _CaptureSheetState();
}

class _CaptureSheetState extends State<_CaptureSheet> {
  final _text = TextEditingController();
  Rec? _entity;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_text.text.trim().isEmpty) return;
    await context.read<AppStore>().capture(_text.text, entityId: _entity?.id ?? '');
    if (!mounted) return;
    Navigator.pop(context);
    ToastHelper.show(context, title: l10n.captureSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final entities = context.select<AppStore, List<Rec>>((s) => s.entities);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text(l10n.captureTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: t.text)),
          const Spacer(),
          TextAction(label: l10n.save, onPressed: _save),
        ]),
        const SizedBox(height: 8),
        AdaptiveField(controller: _text, placeholder: l10n.captureHint, minLines: 4, maxLines: 10, autofocus: true),
        if (entities.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextAction(
              label: _entity == null ? l10n.captureEntityPick : l10n.captureEntityIs(_entity!.s('name')),
              onPressed: () async {
                final picked = await pickOne<Rec?>(context,
                    title: l10n.captureEntity,
                    options: [null, ...entities],
                    label: (e) => e == null ? l10n.captureNoEntity : e.s('name'),
                    selected: _entity,
                    cancel: l10n.cancelButton);
                if (mounted) setState(() => _entity = picked);
              },
            ),
          ),
        ],
      ]),
    );
  }
}
