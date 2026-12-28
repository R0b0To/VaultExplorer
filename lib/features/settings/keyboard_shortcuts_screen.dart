import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/utils/keyboard_shortcuts.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_page_modal.dart';
import 'package:vaultexplorer/features/settings/widgets/settings_detail_frame.dart';

bool _isShortcutsModalOpen = false;

/// Opens the keyboard shortcut map in a desktop modal card (or as a pushed
/// page on mobile), preventing stacked duplicate modals when the help key is
/// pressed repeatedly.
Future<void> showKeyboardShortcutsModal(
  BuildContext context, {
  ShortcutGroup? initialGroup,
}) async {
  if (_isShortcutsModalOpen) return;
  _isShortcutsModalOpen = true;
  try {
    await showDesktopPageModal(
      context,
      maxWidth: 820,
      maxHeight: 720,
      builder: (_, close) => SkinAreaScope(
        area: SkinArea.settings,
        child: KeyboardShortcutsScreen(
          initialGroup: initialGroup,
          onClose: close,
        ),
      ),
    );
  } finally {
    _isShortcutsModalOpen = false;
  }
}

/// Interactive keyboard shortcut map showing every keybind in the app grouped
/// by area, with live search, conflict detection, and per-action rebinding.
class KeyboardShortcutsScreen extends ConsumerStatefulWidget {
  const KeyboardShortcutsScreen({
    super.key,
    this.embedded = false,
    this.initialGroup,
    this.onClose,
  });

  /// True when shown inside the wide App Settings detail pane.
  final bool embedded;

  /// Optionally pre-selects a single group filter when opened contextually
  /// (for example from the media viewer or text editor).
  final ShortcutGroup? initialGroup;

  /// Close button handler when hosted inside [showDesktopPageModal].
  final VoidCallback? onClose;

  @override
  ConsumerState<KeyboardShortcutsScreen> createState() =>
      _KeyboardShortcutsScreenState();
}

class _KeyboardShortcutsScreenState
    extends ConsumerState<KeyboardShortcutsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  late ShortcutGroup? _selectedGroup = widget.initialGroup;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _saveBindings(KeyboardShortcutBindings next) {
    appShortcutsNotifier.value = next;
    unawaited(
      ref
          .read(appSettingsControllerProvider.notifier)
          .updateSettings((s) => s.copyWith(keyboardShortcuts: next)),
    );
  }

  Future<void> _confirmResetAll(
    BuildContext context,
    KeyboardShortcutBindings bindings,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.keyboardShortcutsResetAllTitle,
      message: l10n.keyboardShortcutsResetAllMessage,
      confirmLabel: l10n.keyboardShortcutsResetAll,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    _saveBindings(bindings.resetAll());
  }

  Future<void> _openRebindDialog(
    BuildContext context,
    ShortcutAction action,
    KeyboardShortcutBindings bindings, {
    required bool isMac,
    required bool isDesktop,
  }) async {
    final updated = await showDialog<KeyboardShortcutBindings>(
      context: context,
      builder: (dialogContext) => _RebindShortcutDialog(
        action: action,
        bindings: bindings,
        isMac: isMac,
        isDesktop: isDesktop,
      ),
    );
    if (updated != null && mounted) {
      _saveBindings(updated);
    }
  }

  List<ShortcutGroup> _visibleGroups(bool isDesktop) => [
    for (final g in ShortcutGroup.values)
      if (!g.desktopOnly || isDesktop) g,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;
    final isDesktop = PlatformFeatures.isDesktop;

    final bindings = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.keyboardShortcuts),
    );
    final conflicts = bindings.allConflicts(isMac: isMac, isDesktop: isDesktop);
    final groups = _visibleGroups(isDesktop);
    final effectiveGroup =
        (_selectedGroup != null && groups.contains(_selectedGroup))
        ? _selectedGroup
        : null;
    final normalizedQuery = _query.trim().toLowerCase();

    final sections = <Widget>[];
    for (final group in groups) {
      if (effectiveGroup != null && group != effectiveGroup) continue;
      final groupLabel = _groupLabel(l10n, group);
      final groupMatches =
          normalizedQuery.isNotEmpty &&
          groupLabel.toLowerCase().contains(normalizedQuery);

      final matchingActions = <ShortcutAction>[
        for (final action in ShortcutAction.inGroup(
          group,
          isDesktop: isDesktop,
        ))
          if (normalizedQuery.isEmpty ||
              groupMatches ||
              _actionMatchesQuery(
                l10n,
                action,
                bindings,
                normalizedQuery,
                isMac: isMac,
              ))
            action,
      ];

      final matchingRefs = <_ShortcutRef>[
        for (final refItem in _referenceShortcuts(l10n, group))
          if (normalizedQuery.isEmpty ||
              groupMatches ||
              refItem.matches(normalizedQuery))
            refItem,
      ];

      if (matchingActions.isEmpty && matchingRefs.isEmpty) continue;

      sections.add(
        Padding(
          padding: EdgeInsets.only(top: sections.isEmpty ? 4 : 16),
          child: SectionHeader(groupLabel),
        ),
      );
      sections.add(
        SectionCard(
          children: [
            for (final action in matchingActions)
              _ShortcutActionRow(
                action: action,
                label: _actionLabel(l10n, action),
                subtitle: _actionSubtitle(l10n, action),
                bindings: bindings,
                conflicts: conflicts[action] ?? const [],
                isMac: isMac,
                onTap: () => unawaited(
                  _openRebindDialog(
                    context,
                    action,
                    bindings,
                    isMac: isMac,
                    isDesktop: isDesktop,
                  ),
                ),
                onReset: bindings.isCustomized(action)
                    ? () => _saveBindings(bindings.resetAction(action))
                    : null,
              ),
            for (final refItem in matchingRefs)
              _ShortcutReferenceRow(item: refItem),
          ],
        ),
      );
    }

    final resetButton = TextButton.icon(
      onPressed: bindings.hasCustomizations
          ? () => unawaited(_confirmResetAll(context, bindings))
          : null,
      icon: const Icon(Icons.restart_alt_rounded, size: 18),
      label: Text(l10n.keyboardShortcutsResetAll),
    );

    final body = SafeArea(
      child: Align(
        alignment: widget.embedded ? Alignment.topLeft : Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.embedded ? 680 : 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.embedded ? 24 : 16,
                  12,
                  widget.embedded ? 24 : 16,
                  8,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.keyboardShortcutsSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: cs.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.embedded ? 24 : 16,
                  0,
                  widget.embedded ? 24 : 16,
                  6,
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: Text(l10n.keyboardShortcutsFilterAll),
                      selected: effectiveGroup == null,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onSelected: (_) =>
                          setState(() => _selectedGroup = null),
                    ),
                    for (final group in groups)
                      FilterChip(
                        label: Text(_groupLabel(l10n, group)),
                        selected: effectiveGroup == group,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onSelected: (selected) => setState(
                          () => _selectedGroup = selected ? group : null,
                        ),
                      ),
                  ],
                ),
              ),
              if (conflicts.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    widget.embedded ? 24 : 16,
                    10,
                    widget.embedded ? 24 : 16,
                    0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cs.errorContainer.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 20,
                          color: cs.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.keyboardShortcutsConflictBanner(
                              conflicts.length,
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onErrorContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: sections.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.keyboard_outlined,
                                size: 40,
                                color: cs.onSurfaceVariant.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.keyboardShortcutsNoResults,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          widget.embedded ? 24 : 16,
                          8,
                          widget.embedded ? 24 : 16,
                          24,
                        ),
                        children: sections,
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) {
      return Scaffold(
        body: SettingsDetailFrame(
          title: l10n.keyboardShortcutsTitle,
          actions: [resetButton],
          child: body,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.onClose == null,
        title: Text(
          l10n.keyboardShortcutsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          resetButton,
          if (widget.onClose != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: widget.onClose,
            ),
        ],
      ),
      body: body,
    );
  }
}

class _ShortcutActionRow extends StatelessWidget {
  const _ShortcutActionRow({
    required this.action,
    required this.label,
    required this.subtitle,
    required this.bindings,
    required this.conflicts,
    required this.isMac,
    required this.onTap,
    required this.onReset,
  });

  final ShortcutAction action;
  final String label;
  final String? subtitle;
  final KeyboardShortcutBindings bindings;
  final List<ShortcutConflict> conflicts;
  final bool isMac;
  final VoidCallback onTap;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final primary = bindings.primaryOf(action);
    final alternates = bindings.displayAlternatesOf(action, isMac: isMac);
    final hasConflict = conflicts.isNotEmpty;
    final customized = bindings.isCustomized(action);

    final conflictSummary = hasConflict
        ? conflicts.map((c) => _actionLabel(l10n, c.action)).join(', ')
        : null;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: hasConflict ? cs.error : cs.onSurface,
                          ),
                        ),
                      ),
                      if (customized) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      if (hasConflict && conflictSummary != null) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: l10n.keyboardShortcutsConflictTooltip(
                            conflictSummary,
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: cs.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (primary == null)
              Text(
                l10n.keyboardShortcutsUnboundLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              )
            else
              Flexible(
                flex: 0,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.end,
                  children: [
                    _KeyComboCaps(
                      caps: primary.keycaps(isMac: isMac),
                      highlighted: customized,
                      error: hasConflict,
                    ),
                    for (final alt in alternates) ...[
                      Text(
                        '/',
                        style: textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                      _SingleKeyCap(label: alt, muted: true),
                    ],
                  ],
                ),
              ),
            if (onReset != null) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  Icons.undo_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.keyboardShortcutsResetOneTooltip,
                onPressed: onReset,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShortcutReferenceRow extends StatelessWidget {
  const _ShortcutReferenceRow({required this.item});

  final _ShortcutRef item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                Text(
                  l10n.keyboardShortcutsFixedLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _SingleKeyCap(label: item.keys, muted: true),
        ],
      ),
    );
  }
}

class _KeyComboCaps extends StatelessWidget {
  const _KeyComboCaps({
    required this.caps,
    this.highlighted = false,
    this.error = false,
  });

  final List<String> caps;
  final bool highlighted;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < caps.length; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          _SingleKeyCap(
            label: caps[i],
            highlighted: highlighted,
            error: error,
          ),
        ],
      ],
    );
  }
}

class _SingleKeyCap extends StatelessWidget {
  const _SingleKeyCap({
    required this.label,
    this.highlighted = false,
    this.error = false,
    this.muted = false,
  });

  final String label;
  final bool highlighted;
  final bool error;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = error
        ? cs.errorContainer
        : highlighted
        ? cs.primaryContainer
        : muted
        ? cs.surfaceContainerHighest.withValues(alpha: 0.45)
        : cs.surfaceContainerHighest;
    final border = error
        ? cs.error.withValues(alpha: 0.6)
        : highlighted
        ? cs.primary.withValues(alpha: 0.5)
        : cs.outlineVariant.withValues(alpha: muted ? 0.45 : 0.75);
    final fg = error
        ? cs.onErrorContainer
        : highlighted
        ? cs.onPrimaryContainer
        : muted
        ? cs.onSurfaceVariant
        : cs.onSurface;

    return Container(
      constraints: const BoxConstraints(minWidth: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: fg,
          height: 1.2,
        ),
      ),
    );
  }
}

class _RebindShortcutDialog extends StatefulWidget {
  const _RebindShortcutDialog({
    required this.action,
    required this.bindings,
    required this.isMac,
    required this.isDesktop,
  });

  final ShortcutAction action;
  final KeyboardShortcutBindings bindings;
  final bool isMac;
  final bool isDesktop;

  @override
  State<_RebindShortcutDialog> createState() => _RebindShortcutDialogState();
}

class _RebindShortcutDialogState extends State<_RebindShortcutDialog> {
  final FocusNode _focusNode = FocusNode();
  KeyBinding? _pendingBinding;
  List<ShortcutConflict> _pendingConflicts = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _acceptCandidate(KeyBinding candidate) {
    final conflicts = widget.bindings.conflictsFor(
      widget.action,
      candidate,
      isMac: widget.isMac,
      isDesktop: widget.isDesktop,
    );
    if (conflicts.isEmpty) {
      Navigator.of(
        context,
      ).pop(widget.bindings.withBinding(widget.action, candidate));
      return;
    }
    setState(() {
      _pendingBinding = candidate;
      _pendingConflicts = conflicts;
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final kb = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        !kb.isControlPressed &&
        !kb.isMetaPressed &&
        !kb.isAltPressed &&
        !kb.isShiftPressed) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    final candidate = KeyBinding.fromKeyEvent(event, kb, isMac: widget.isMac);
    if (candidate == null) return KeyEventResult.handled;
    _acceptCandidate(candidate);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final current = widget.bindings.primaryOf(widget.action);
    final currentLabel =
        current?.format(isMac: widget.isMac) ??
        l10n.keyboardShortcutsUnboundLabel;
    final defaultLabel = widget.action.defaultBinding.format(
      isMac: widget.isMac,
    );
    final isCustomized = widget.bindings.isCustomized(widget.action);
    final escapeBinding = KeyBinding.of(LogicalKeyboardKey.escape);
    final pending = _pendingBinding;

    String? conflictText;
    if (pending != null && _pendingConflicts.isNotEmpty) {
      final keys = pending.format(isMac: widget.isMac);
      if (_pendingConflicts.length == 1) {
        final other = _pendingConflicts.single.action;
        conflictText = l10n.keyboardShortcutsAlreadyUsedMessage(
          keys,
          _actionLabel(l10n, other),
          _groupLabel(l10n, other.group),
        );
      } else {
        final names = _pendingConflicts
            .map(
              (c) =>
                  '"${_actionLabel(l10n, c.action)}" (${_groupLabel(l10n, c.action.group)})',
            )
            .join(', ');
        conflictText = l10n.keyboardShortcutsAlreadyUsedMultipleMessage(
          keys,
          names,
        );
      }
    }

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: AlertDialog(
        title: Text(_actionLabel(l10n, widget.action)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _groupLabel(l10n, widget.action.group),
                style: textTheme.labelMedium?.copyWith(color: cs.primary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: pending != null
                      ? cs.errorContainer.withValues(alpha: 0.45)
                      : cs.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: pending != null
                        ? cs.error.withValues(alpha: 0.7)
                        : cs.primary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (pending != null)
                      _KeyComboCaps(
                        caps: pending.keycaps(isMac: widget.isMac),
                        error: true,
                      )
                    else ...[
                      Icon(
                        Icons.keyboard_rounded,
                        size: 28,
                        color: cs.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.keyboardShortcutsRebindPrompt,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (conflictText != null) ...[
                const SizedBox(height: 12),
                Text(
                  conflictText,
                  style: textTheme.bodySmall?.copyWith(color: cs.error),
                ),
              ] else ...[
                const SizedBox(height: 10),
                Text(
                  l10n.keyboardShortcutsRebindHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                l10n.keyboardShortcutsCurrentLabel(currentLabel),
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              Text(
                l10n.keyboardShortcutsDefaultLabel(defaultLabel),
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (pending != null) ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(
                widget.bindings.replaceConflicts(
                  widget.action,
                  pending,
                  _pendingConflicts.map((c) => c.action),
                ),
              ),
              child: Text(l10n.keyboardShortcutsReplaceButton),
            ),
          ] else ...[
            if (current != null)
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(widget.bindings.withBinding(widget.action, null)),
                child: Text(l10n.keyboardShortcutsClearButton),
              ),
            if (current != escapeBinding)
              TextButton(
                onPressed: () => _acceptCandidate(escapeBinding),
                child: Text(l10n.keyboardShortcutsUseEscapeButton),
              ),
            if (isCustomized)
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(widget.bindings.resetAction(widget.action)),
                child: Text(l10n.keyboardShortcutsResetOneTooltip),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShortcutRef {
  const _ShortcutRef({required this.label, required this.keys});

  final String label;
  final String keys;

  bool matches(String query) =>
      label.toLowerCase().contains(query) || keys.toLowerCase().contains(query);
}

bool _actionMatchesQuery(
  AppLocalizations l10n,
  ShortcutAction action,
  KeyboardShortcutBindings bindings,
  String query, {
  required bool isMac,
}) {
  if (_actionLabel(l10n, action).toLowerCase().contains(query)) return true;
  final sub = _actionSubtitle(l10n, action);
  if (sub != null && sub.toLowerCase().contains(query)) return true;
  final primary = bindings.primaryOf(action);
  if (primary != null &&
      primary.format(isMac: isMac).toLowerCase().contains(query)) {
    return true;
  }
  for (final alt in bindings.displayAlternatesOf(action, isMac: isMac)) {
    if (alt.toLowerCase().contains(query)) return true;
  }
  if (primary == null &&
      l10n.keyboardShortcutsUnboundLabel.toLowerCase().contains(query)) {
    return true;
  }
  return false;
}

String _groupLabel(AppLocalizations l10n, ShortcutGroup group) =>
    switch (group) {
      ShortcutGroup.app => l10n.keyboardShortcutsGroupApp,
      ShortcutGroup.fileBrowser => l10n.keyboardShortcutsGroupFileBrowser,
      ShortcutGroup.mediaViewer => l10n.keyboardShortcutsGroupMediaViewer,
      ShortcutGroup.textEditor => l10n.keyboardShortcutsGroupTextEditor,
      ShortcutGroup.pdfViewer => l10n.keyboardShortcutsGroupPdfViewer,
      ShortcutGroup.comicReader => l10n.keyboardShortcutsGroupComicReader,
      ShortcutGroup.imageEditor => l10n.keyboardShortcutsGroupImageEditor,
      ShortcutGroup.authenticator => l10n.keyboardShortcutsGroupAuthenticator,
    };

String? _actionSubtitle(AppLocalizations l10n, ShortcutAction action) =>
    switch (action) {
      ShortcutAction.mediaSeekBack ||
      ShortcutAction.mediaSeekForward => l10n.shortcutMediaSeekHint,
      _ => null,
    };

String _actionLabel(AppLocalizations l10n, ShortcutAction action) =>
    switch (action) {
      ShortcutAction.appOpenSettings => l10n.shortcutAppOpenSettings,
      ShortcutAction.appShowShortcuts => l10n.shortcutAppShowShortcuts,
      ShortcutAction.appNewWindow => l10n.shortcutAppNewWindow,
      ShortcutAction.tabNew => l10n.shortcutTabNew,
      ShortcutAction.tabClose => l10n.shortcutTabClose,
      ShortcutAction.tabNext => l10n.shortcutTabNext,
      ShortcutAction.tabPrevious => l10n.shortcutTabPrevious,
      ShortcutAction.browserBack => l10n.shortcutBrowserBack,
      ShortcutAction.browserForward => l10n.shortcutBrowserForward,
      ShortcutAction.browserUp => l10n.shortcutBrowserUp,
      ShortcutAction.browserEditPath => l10n.shortcutBrowserEditPath,
      ShortcutAction.browserSearch => l10n.shortcutBrowserSearch,
      ShortcutAction.browserRefresh => l10n.shortcutBrowserRefresh,
      ShortcutAction.browserNewFolder => l10n.shortcutBrowserNewFolder,
      ShortcutAction.browserSelectAll => l10n.shortcutBrowserSelectAll,
      ShortcutAction.browserCopy => l10n.shortcutBrowserCopy,
      ShortcutAction.browserCut => l10n.shortcutBrowserCut,
      ShortcutAction.browserPaste => l10n.shortcutBrowserPaste,
      ShortcutAction.browserRename => l10n.shortcutBrowserRename,
      ShortcutAction.browserDelete => l10n.shortcutBrowserDelete,
      ShortcutAction.browserOpen => l10n.shortcutBrowserOpen,
      ShortcutAction.browserClearSelection =>
        l10n.shortcutBrowserClearSelection,
      ShortcutAction.browserJumpFirst => l10n.shortcutBrowserJumpFirst,
      ShortcutAction.browserJumpLast => l10n.shortcutBrowserJumpLast,
      ShortcutAction.mediaPlayPause => l10n.shortcutMediaPlayPause,
      ShortcutAction.mediaSeekBack => l10n.shortcutMediaSeekBack,
      ShortcutAction.mediaSeekForward => l10n.shortcutMediaSeekForward,
      ShortcutAction.mediaSeekBack10 => l10n.shortcutMediaSeekBack10,
      ShortcutAction.mediaSeekForward10 => l10n.shortcutMediaSeekForward10,
      ShortcutAction.mediaVolumeUp => l10n.shortcutMediaVolumeUp,
      ShortcutAction.mediaVolumeDown => l10n.shortcutMediaVolumeDown,
      ShortcutAction.mediaMute => l10n.shortcutMediaMute,
      ShortcutAction.mediaSpeedDown => l10n.shortcutMediaSpeedDown,
      ShortcutAction.mediaSpeedUp => l10n.shortcutMediaSpeedUp,
      ShortcutAction.mediaJumpStart => l10n.shortcutMediaJumpStart,
      ShortcutAction.mediaJumpEnd => l10n.shortcutMediaJumpEnd,
      ShortcutAction.mediaSubtitles => l10n.shortcutMediaSubtitles,
      ShortcutAction.mediaAbLoop => l10n.shortcutMediaAbLoop,
      ShortcutAction.mediaNext => l10n.shortcutMediaNext,
      ShortcutAction.mediaPrevious => l10n.shortcutMediaPrevious,
      ShortcutAction.mediaCopyImage => l10n.shortcutMediaCopyImage,
      ShortcutAction.mediaRotate => l10n.shortcutMediaRotate,
      ShortcutAction.mediaFileInfo => l10n.shortcutMediaFileInfo,
      ShortcutAction.mediaBookmark => l10n.shortcutMediaBookmark,
      ShortcutAction.mediaThumbnails => l10n.shortcutMediaThumbnails,
      ShortcutAction.mediaOpenWith => l10n.shortcutMediaOpenWith,
      ShortcutAction.mediaRename => l10n.shortcutMediaRename,
      ShortcutAction.mediaDelete => l10n.shortcutMediaDelete,
      ShortcutAction.mediaToggleUi => l10n.shortcutMediaToggleUi,
      ShortcutAction.mediaFullscreen => l10n.shortcutMediaFullscreen,
      ShortcutAction.mediaClose => l10n.shortcutMediaClose,
      ShortcutAction.editorSave => l10n.shortcutEditorSave,
      ShortcutAction.editorFind => l10n.shortcutEditorFind,
      ShortcutAction.editorFindNext => l10n.shortcutEditorFindNext,
      ShortcutAction.editorFindPrevious => l10n.shortcutEditorFindPrevious,
      ShortcutAction.editorGoToLine => l10n.shortcutEditorGoToLine,
      ShortcutAction.editorUndo => l10n.shortcutEditorUndo,
      ShortcutAction.editorRedo => l10n.shortcutEditorRedo,
      ShortcutAction.editorSelectAll => l10n.shortcutEditorSelectAll,
      ShortcutAction.editorToggleComment => l10n.shortcutEditorToggleComment,
      ShortcutAction.editorWordWrap => l10n.shortcutEditorWordWrap,
      ShortcutAction.editorMoveLineUp => l10n.shortcutEditorMoveLineUp,
      ShortcutAction.editorMoveLineDown => l10n.shortcutEditorMoveLineDown,
      ShortcutAction.editorIndent => l10n.shortcutEditorIndent,
      ShortcutAction.editorOutdent => l10n.shortcutEditorOutdent,
      ShortcutAction.editorCloseTab => l10n.shortcutEditorCloseTab,
      ShortcutAction.editorNextTab => l10n.shortcutEditorNextTab,
      ShortcutAction.editorPreviousTab => l10n.shortcutEditorPreviousTab,
      ShortcutAction.pdfFind => l10n.shortcutPdfFind,
      ShortcutAction.pdfFindNext => l10n.shortcutPdfFindNext,
      ShortcutAction.pdfFindPrevious => l10n.shortcutPdfFindPrevious,
      ShortcutAction.pdfPrint => l10n.shortcutPdfPrint,
      ShortcutAction.pdfZoomIn => l10n.shortcutPdfZoomIn,
      ShortcutAction.pdfZoomOut => l10n.shortcutPdfZoomOut,
      ShortcutAction.pdfFitZoom => l10n.shortcutPdfFitZoom,
      ShortcutAction.pdfCopy => l10n.shortcutPdfCopy,
      ShortcutAction.pdfSelectAll => l10n.shortcutPdfSelectAll,
      ShortcutAction.pdfPageNext => l10n.shortcutPdfPageNext,
      ShortcutAction.pdfPagePrevious => l10n.shortcutPdfPagePrevious,
      ShortcutAction.pdfFirstPage => l10n.shortcutPdfFirstPage,
      ShortcutAction.pdfLastPage => l10n.shortcutPdfLastPage,
      ShortcutAction.comicNextPage => l10n.shortcutComicNextPage,
      ShortcutAction.comicPreviousPage => l10n.shortcutComicPreviousPage,
      ShortcutAction.comicScrollDown => l10n.shortcutComicScrollDown,
      ShortcutAction.comicScrollUp => l10n.shortcutComicScrollUp,
      ShortcutAction.comicFirstPage => l10n.shortcutComicFirstPage,
      ShortcutAction.comicLastPage => l10n.shortcutComicLastPage,
      ShortcutAction.imageEditorUndo => l10n.shortcutImageEditorUndo,
      ShortcutAction.imageEditorSave => l10n.shortcutImageEditorSave,
      ShortcutAction.authSearch => l10n.shortcutAuthSearch,
      ShortcutAction.authRefresh => l10n.shortcutAuthRefresh,
    };

List<_ShortcutRef> _referenceShortcuts(
  AppLocalizations l10n,
  ShortcutGroup group,
) => switch (group) {
  ShortcutGroup.app => [
    _ShortcutRef(label: l10n.shortcutTabJump, keys: shortcutKeys('Ctrl+1–9')),
  ],
  ShortcutGroup.fileBrowser => [
    _ShortcutRef(label: l10n.shortcutBrowserArrows, keys: '↑ ↓ ← →'),
    _ShortcutRef(
      label: l10n.shortcutBrowserTypeAhead,
      keys: l10n.shortcutBrowserTypeAheadKey,
    ),
  ],
  ShortcutGroup.mediaViewer => [
    _ShortcutRef(label: l10n.shortcutMediaJumpPercent, keys: '0–9'),
  ],
  ShortcutGroup.pdfViewer => [
    _ShortcutRef(label: l10n.shortcutPdfScroll, keys: '↑ ↓'),
    _ShortcutRef(label: l10n.shortcutPdfPanOrTurn, keys: '← →'),
    _ShortcutRef(label: l10n.shortcutPdfClose, keys: 'Esc'),
  ],
  ShortcutGroup.comicReader => [
    _ShortcutRef(label: l10n.shortcutComicTurnDirection, keys: '← →'),
    _ShortcutRef(label: l10n.shortcutComicClose, keys: 'Esc'),
  ],
  ShortcutGroup.imageEditor => [
    _ShortcutRef(label: l10n.shortcutImageEditorClose, keys: 'Esc'),
  ],
  _ => const [],
};
