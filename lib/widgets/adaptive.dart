import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// One building block per pattern: iOS gets the native Cupertino widget,
/// Android keeps Material 3. Screens use only these, so both stay in step.

/// A tab or page with a large title that collapses on scroll (iOS) or an
/// app bar (Android), pull to refresh, and slivers as content.
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({
    required this.title,
    required this.slivers,
    this.onRefresh,
    this.actions = const [],
    this.largeTitle = true,
    this.bottom,
    this.heroTag,
    this.maxContentWidth = 720,
    this.showBack = true,
    super.key,
  });

  final String title;
  final List<Widget> slivers;
  final double maxContentWidth;
  /// Tabs can sit beside a pushed chat without gaining a back button.
  final bool showBack;
  final Future<void> Function()? onRefresh;
  final List<Widget> actions;
  final bool largeTitle;
  final Widget? bottom;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final side = c.maxWidth > maxContentWidth ? (c.maxWidth - maxContentWidth) / 2 : 0.0;
        return _build(context, side == 0 ? slivers : [for (final s in slivers) SliverPadding(padding: EdgeInsets.symmetric(horizontal: side), sliver: s)]);
      });

  Widget _build(BuildContext context, List<Widget> slivers) {
    final t = Tok.of(context);
    if (isIOS(context)) {
      final trailing = actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions);
      return CupertinoPageScaffold(
        backgroundColor: t.bg,
        child: Column(children: [
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                if (largeTitle)
                  CupertinoSliverNavigationBar(
                    largeTitle: Text(title),
                    automaticallyImplyLeading: showBack,
                    trailing: trailing,
                    heroTag: heroTag ?? title,
                    transitionBetweenRoutes: false,
                    backgroundColor: t.bg.withValues(alpha: .92),
                    border: Border(bottom: BorderSide(color: t.border, width: .5)),
                  )
                else
                  SliverToBoxAdapter(
                    child: CupertinoNavigationBar(
                      middle: Text(title),
                      automaticallyImplyLeading: showBack,
                      trailing: trailing,
                      heroTag: heroTag ?? title,
                      transitionBetweenRoutes: false,
                      backgroundColor: t.bg,
                    ),
                  ),
                if (onRefresh != null) CupertinoSliverRefreshControl(onRefresh: onRefresh),
                ...slivers,
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
          ?bottom,
        ]),
      );
    }
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [...slivers, const SliverToBoxAdapter(child: SizedBox(height: 96))],
    );
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions, automaticallyImplyLeading: showBack),
      body: Column(children: [
        Expanded(child: onRefresh == null ? scroll : RefreshIndicator(onRefresh: onRefresh!, child: scroll)),
        ?bottom,
      ]),
    );
  }
}

/// A labelled group of rows: iOS inset-grouped list, Android a flat list
/// under a small monospace label (the desktop's section style).
class Section extends StatelessWidget {
  const Section({required this.children, this.label, this.footer, super.key});

  final String? label;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final header = label == null
        ? null
        : Text(label!.toUpperCase(),
            style: TextStyle(fontFamily: monoFamily(context), fontSize: 11, letterSpacing: 1.1, color: t.muted, fontWeight: FontWeight.w600));
    final foot = footer == null ? null : Text(footer!, style: TextStyle(fontSize: 12, color: t.muted));
    if (isIOS(context)) {
      return CupertinoListSection.insetGrouped(
        header: header,
        footer: foot,
        backgroundColor: t.bg,
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(10)),
        separatorColor: t.border,
        children: children.isEmpty ? null : children,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (header != null) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 6), child: header),
        // Use Material so tile ripples remain visible.
        Material(
          color: t.surface,
          shape: Border.symmetric(horizontal: BorderSide(color: t.border)),
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 16, color: t.border),
              children[i],
            ],
          ]),
        ),
        if (foot != null) Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 0), child: foot),
      ]),
    );
  }
}

/// One row in a [Section].
class Tile extends StatelessWidget {
  const Tile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.info,
    this.onTap,
    this.chevron,
    this.titleStyle,
    this.maxLines = 1,
    this.selected = false,
    super.key,
  });

  final bool selected;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final String? info;
  final VoidCallback? onTap;
  final bool? chevron;
  final TextStyle? titleStyle;
  final int maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        // Keep the title readable when the tile is in a narrow pane.
        final narrow = c.maxWidth < 360 && info != null && subtitle != null && subtitle!.isNotEmpty;
        return _build(context, narrow ? '${info!} · ${subtitle!}' : subtitle, narrow ? null : info);
      });

  Widget _build(BuildContext context, String? subtitle, String? info) {
    final t = Tok.of(context);
    final titleW = Text(title, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: (titleStyle ?? const TextStyle()).copyWith(color: titleStyle?.color ?? t.text));
    final subW = subtitle == null || subtitle.isEmpty
        ? null
        : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: t.muted));
    // Capped so a narrow list pane gives the title the room, not the time.
    final infoW = info == null
        ? null
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 72),
            child: Text(info, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: t.muted)),
          );
    if (isIOS(context)) {
      final showChevron = chevron ?? onTap != null;
      return CupertinoListTile(
        title: titleW,
        subtitle: subW,
        leading: leading,
        additionalInfo: infoW,
        trailing: trailing ?? (showChevron ? const CupertinoListTileChevron() : null),
        onTap: onTap,
        backgroundColor: selected ? t.attention : t.surface,
        backgroundColorActivated: t.border,
        padding: subW == null ? null : const EdgeInsetsDirectional.fromSTEB(20, 10, 14, 10),
      );
    }
    final tile = ListTile(
      title: titleW,
      subtitle: subW,
      leading: leading,
      trailing: trailing ?? infoW,
      onTap: onTap,
      selected: selected,
    );
    return selected ? Material(color: t.attention, child: tile) : tile;
  }
}

class Spinner extends StatelessWidget {
  const Spinner({this.size = 18, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => isIOS(context)
      ? CupertinoActivityIndicator(radius: size / 2)
      : SizedBox(width: size, height: size, child: const CircularProgressIndicator(strokeWidth: 2));
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({required this.label, required this.onPressed, this.busy = false, this.minHeight, super.key});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  /// Taller than the default when a screen wants a full 48dp touch target.
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final child = busy ? Spinner(size: 16) : Text(label);
    if (isIOS(context)) {
      return CupertinoButton(
        color: t.accent,
        borderRadius: BorderRadius.circular(10),
        minimumSize: Size(0, minHeight ?? 44),
        onPressed: busy ? null : onPressed,
        child: DefaultTextStyle.merge(style: TextStyle(color: t.onAccent, fontWeight: FontWeight.w600), child: child),
      );
    }
    return FilledButton(
      style: minHeight == null ? null : FilledButton.styleFrom(minimumSize: Size(0, minHeight!)),
      onPressed: busy ? null : onPressed,
      child: child,
    );
  }
}

class TextAction extends StatelessWidget {
  const TextAction({required this.label, required this.onPressed, this.destructive = false, this.minHeight, super.key});
  final String label;
  final VoidCallback? onPressed;
  final bool destructive;

  /// Taller than the default when a screen wants a full 48dp touch target.
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final style = TextStyle(color: destructive ? t.danger : t.accent, fontWeight: FontWeight.w600);
    if (isIOS(context)) {
      return CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: Size(44, minHeight ?? 36),
        onPressed: onPressed,
        child: Text(label, style: style),
      );
    }
    return TextButton(
      style: minHeight == null ? null : TextButton.styleFrom(minimumSize: Size(0, minHeight!)),
      onPressed: onPressed,
      child: Text(label, style: style),
    );
  }
}

/// An icon in a navigation bar.
class BarIcon extends StatelessWidget {
  const BarIcon({required this.ios, required this.material, required this.onPressed, required this.tooltip, super.key});
  final IconData ios;
  final IconData material;
  final VoidCallback? onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    if (isIOS(context)) {
      return Semantics(
        label: tooltip,
        button: true,
        child: CupertinoButton(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(36, 36), onPressed: onPressed, child: Icon(ios, size: 24)),
      );
    }
    return IconButton(icon: Icon(material), tooltip: tooltip, onPressed: onPressed);
  }
}

class AdaptiveField extends StatelessWidget {
  const AdaptiveField({
    required this.controller,
    this.placeholder,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.autofocus = false,
    this.enabled = true,
    this.onSubmitted,
    this.autofillHints,
    super.key,
  });

  final TextEditingController controller;
  final String? placeholder;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final caps = keyboardType == TextInputType.emailAddress ? TextCapitalization.none : TextCapitalization.sentences;
    if (isIOS(context)) {
      return CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        minLines: minLines,
        maxLines: maxLines,
        keyboardType: keyboardType,
        autofocus: autofocus,
        enabled: enabled,
        onSubmitted: onSubmitted,
        autofillHints: autofillHints,
        textCapitalization: caps,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        style: TextStyle(color: t.text),
        decoration: BoxDecoration(color: t.surface, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(10)),
      );
    }
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,
      autofocus: autofocus,
      enabled: enabled,
      onSubmitted: onSubmitted,
      autofillHints: autofillHints,
      textCapitalization: caps,
      decoration: InputDecoration(hintText: placeholder, border: const OutlineInputBorder(), isDense: true),
    );
  }
}

class AdaptiveSwitch extends StatelessWidget {
  const AdaptiveSwitch({required this.value, required this.onChanged, super.key});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => isIOS(context)
      ? CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: Tok.of(context).accent)
      : Switch(value: value, onChanged: onChanged);
}

/// Two to four choices side by side.
class Segmented<T extends Object> extends StatelessWidget {
  const Segmented({required this.values, required this.labels, required this.selected, required this.onChanged, super.key});
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (isIOS(context)) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        children: {for (var i = 0; i < values.length; i++) values[i]: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(labels[i]))},
        onValueChanged: (v) {
          if (v != null) onChanged(v);
        },
      );
    }
    return SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [for (var i = 0; i < values.length; i++) ButtonSegment(value: values[i], label: Text(labels[i]))],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// Pick one of [options]; null when dismissed.
Future<T?> pickOne<T>(BuildContext context,
    {required String title, required List<T> options, required String Function(T) label, String Function(T)? detail, T? selected, required String cancel}) {
  if (isIOS(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final o in options)
            CupertinoActionSheetAction(
              isDefaultAction: o == selected,
              onPressed: () => Navigator.pop(c, o),
              child: Column(children: [
                Text(label(o), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (detail != null && detail(o).isNotEmpty)
                  Text(detail(o), style: TextStyle(fontSize: 12, color: Tok.of(c).muted)),
              ]),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(c), child: Text(cancel)),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: ListView(shrinkWrap: true, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(title, style: Theme.of(c).textTheme.titleMedium)),
        for (final o in options)
          ListTile(
            title: Text(label(o)),
            subtitle: detail == null || detail(o).isEmpty ? null : Text(detail(o)),
            trailing: o == selected ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(c, o),
          ),
      ]),
    ),
  );
}

/// A yes/no question; true when confirmed.
Future<bool> confirm(BuildContext context,
    {required String title, required String message, required String ok, required String cancel, bool destructive = false}) async {
  final r = isIOS(context)
      ? await showCupertinoDialog<bool>(
          context: context,
          builder: (c) => CupertinoAlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              CupertinoDialogAction(onPressed: () => Navigator.pop(c, false), child: Text(cancel)),
              CupertinoDialogAction(isDestructiveAction: destructive, isDefaultAction: !destructive, onPressed: () => Navigator.pop(c, true), child: Text(ok)),
            ],
          ),
        )
      : await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel)),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
            ],
          ),
        );
  return r == true;
}

/// A sheet that slides up over the page (iOS card sheet / Material bottom sheet).
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) {
  if (isIOS(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (c) => Container(
        decoration: BoxDecoration(color: Tok.of(c).bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(top: false, child: Material(type: MaterialType.transparency, child: builder(c))),
      ),
    );
  }
  return showModalBottomSheet<T>(context: context, isScrollControlled: true, showDragHandle: true, builder: builder);
}

/// Text shown when a list has nothing yet.
class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Text(text, style: TextStyle(fontSize: 14, color: Tok.of(context).muted)),
      );
}
