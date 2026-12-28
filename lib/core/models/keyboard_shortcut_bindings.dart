import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart'
    show ShortcutActivator, SingleActivator, VoidCallback;
import 'package:meta/meta.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';

/// Live mirror of the user's keyboard shortcut bindings so global key
/// handlers, tooltips, menus, and pushed viewers stay in sync immediately
/// without waiting for a restart or threading settings through every helper.
final ValueNotifier<KeyboardShortcutBindings> appShortcutsNotifier =
    ValueNotifier<KeyboardShortcutBindings>(const KeyboardShortcutBindings());

/// Logical areas of the app whose shortcuts are shown together in the
/// shortcut map and conflict-checked against each other.
enum ShortcutGroup {
  app,
  fileBrowser,
  mediaViewer,
  textEditor,
  pdfViewer,
  comicReader,
  imageEditor,
  authenticator;

  /// Groups whose shortcuts are not available outside desktop windows.
  bool get desktopOnly => this == ShortcutGroup.pdfViewer;

  /// Groups that live on the main shell / file-manager route (so their
  /// handlers compete with [ShortcutGroup.app]). The other groups are pushed
  /// routes or dedicated windows whose modals block [ShortcutGroup.app].
  bool get sharesRouteWithApp =>
      this == ShortcutGroup.fileBrowser || this == ShortcutGroup.authenticator;
}

/// A single key combination (one logical key plus modifiers).
///
/// [primary] means Ctrl on Windows, Linux and Android, and Command (Meta) on
/// macOS. [ctrl] means the literal Control key on every platform — used for
/// shortcuts such as `Ctrl+Tab` that must not turn into `Cmd+Tab` on macOS.
@immutable
class KeyBinding {
  const KeyBinding({
    required this.keyId,
    this.primary = false,
    this.ctrl = false,
    this.alt = false,
    this.shift = false,
  });

  factory KeyBinding.of(
    LogicalKeyboardKey key, {
    bool primary = false,
    bool ctrl = false,
    bool alt = false,
    bool shift = false,
  }) => KeyBinding(
    keyId: key.keyId,
    primary: primary,
    ctrl: ctrl,
    alt: alt,
    shift: shift,
  );

  final int keyId;
  final bool primary;
  final bool ctrl;
  final bool alt;
  final bool shift;

  LogicalKeyboardKey get key =>
      LogicalKeyboardKey.findKeyByKeyId(keyId) ?? LogicalKeyboardKey(keyId);

  bool get hasModifier => primary || ctrl || alt || shift;

  /// Whether [key] is a bare modifier or lock key that cannot act as the
  /// main key of a binding.
  static bool isModifierKey(LogicalKeyboardKey key) =>
      _modifierKeyIds.contains(key.keyId);

  static final Set<int> _modifierKeyIds = {
    LogicalKeyboardKey.controlLeft.keyId,
    LogicalKeyboardKey.controlRight.keyId,
    LogicalKeyboardKey.shiftLeft.keyId,
    LogicalKeyboardKey.shiftRight.keyId,
    LogicalKeyboardKey.altLeft.keyId,
    LogicalKeyboardKey.altRight.keyId,
    LogicalKeyboardKey.metaLeft.keyId,
    LogicalKeyboardKey.metaRight.keyId,
    LogicalKeyboardKey.capsLock.keyId,
    LogicalKeyboardKey.numLock.keyId,
    LogicalKeyboardKey.scrollLock.keyId,
    LogicalKeyboardKey.fn.keyId,
  };

  /// Captures a [KeyBinding] from a pressed key event, or returns `null` when
  /// [event] is only a modifier or lock key.
  ///
  /// When [isMac] is true, Command (`meta`) is recorded as [primary] while
  /// Control is recorded as [ctrl]. Elsewhere, Control is recorded as
  /// [primary].
  static KeyBinding? fromKeyEvent(
    KeyEvent event,
    HardwareKeyboard keyboard, {
    required bool isMac,
  }) {
    final key = event.logicalKey;
    if (isModifierKey(key)) return null;
    final hasCtrl = keyboard.isControlPressed;
    final hasMeta = keyboard.isMetaPressed;
    final primary = isMac ? hasMeta : hasCtrl;
    final ctrl = isMac ? hasCtrl : false;
    return KeyBinding(
      keyId: key.keyId,
      primary: primary,
      ctrl: ctrl,
      alt: keyboard.isAltPressed,
      shift: keyboard.isShiftPressed,
    );
  }

  /// Lossless wire format used inside `AppSettings` JSON and backups, e.g.
  /// `"primary+shift+0x0000006e"`, `"ctrl+0x00100000009"`, `"0x00100000070"`.
  String serialize() {
    final parts = <String>[
      if (primary) 'primary',
      if (ctrl) 'ctrl',
      if (alt) 'alt',
      if (shift) 'shift',
      '0x${keyId.toRadixString(16)}',
    ];
    return parts.join('+');
  }

  /// Parses a string produced by [serialize]. Returns `null` on malformed
  /// input (callers handle empty strings as explicitly unbound before calling).
  static KeyBinding? tryParse(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('+');
    if (parts.isEmpty) return null;
    var primary = false;
    var ctrl = false;
    var alt = false;
    var shift = false;
    int? keyId;
    for (var i = 0; i < parts.length; i++) {
      final token = parts[i].trim();
      if (token.isEmpty) return null;
      if (i == parts.length - 1) {
        if (!token.startsWith('0x')) return null;
        keyId = int.tryParse(token.substring(2), radix: 16);
        if (keyId == null || keyId < 0) return null;
      } else {
        switch (token) {
          case 'primary':
            primary = true;
          case 'ctrl':
            ctrl = true;
          case 'alt':
            alt = true;
          case 'shift':
            shift = true;
          default:
            return null;
        }
      }
    }
    if (keyId == null) return null;
    if (_modifierKeyIds.contains(keyId)) return null;
    return KeyBinding(
      keyId: keyId,
      primary: primary,
      ctrl: ctrl,
      alt: alt,
      shift: shift,
    );
  }

  /// Individual keycap labels (modifiers in platform order followed by the key)
  /// for rendering keycap badges in the shortcut map.
  List<String> keycaps({required bool isMac}) {
    final caps = <String>[];
    if (isMac) {
      if (ctrl) caps.add('Ctrl');
      if (alt) caps.add('⌥');
      if (shift) caps.add('⇧');
      if (primary) caps.add('⌘');
    } else {
      if (primary || ctrl) caps.add('Ctrl');
      if (alt) caps.add('Alt');
      if (shift) caps.add('Shift');
    }
    caps.add(keyDisplayLabel(keyId));
    return caps;
  }

  /// Compact single-string label for tooltips and context menus, matching the
  /// repo's existing conventions (`Ctrl+C`, `Alt+←`, `⌘C`, `F2`, `Del`).
  String format({required bool isMac}) {
    final caps = keycaps(isMac: isMac);
    if (caps.length == 1) return caps.single;
    if (isMac) {
      // macOS writes compact symbols directly before the key: e.g. ⌘⇧N.
      final buf = StringBuffer();
      for (var i = 0; i < caps.length; i++) {
        final cap = caps[i];
        buf.write(cap);
        if (i < caps.length - 1 && cap.length > 1) {
          buf.write('+');
        }
      }
      return buf.toString();
    }
    return caps.join('+');
  }

  /// Whether [event] (with modifier state [keyboard]) triggers this binding.
  ///
  /// When [acceptEitherPrimary] is true, `primary` accepts either Ctrl or Meta
  /// on any platform (matching the existing file manager, media viewer and
  /// text editor handlers). When [allowShiftVariant] is true and this binding
  /// does not require Shift, holding Shift still matches (e.g. Shift+Home to
  /// extend selection or Shift+Arrow for a 30-second video seek).
  bool matchesEvent(
    KeyEvent event,
    HardwareKeyboard keyboard, {
    required bool isMac,
    bool acceptEitherPrimary = false,
    bool allowShiftVariant = false,
  }) {
    if (event.logicalKey.keyId != keyId) return false;
    if (keyboard.isAltPressed != alt) return false;
    if (!shift && allowShiftVariant) {
      // Either Shift state is accepted.
    } else if (keyboard.isShiftPressed != shift) {
      return false;
    }

    final hasCtrl = keyboard.isControlPressed;
    final hasMeta = keyboard.isMetaPressed;
    if (ctrl && primary) {
      return hasCtrl && hasMeta;
    }
    if (ctrl) {
      return hasCtrl && !hasMeta;
    }
    if (primary) {
      if (acceptEitherPrimary) return hasCtrl || hasMeta;
      return isMac ? hasMeta && !hasCtrl : hasCtrl && !hasMeta;
    }
    return !hasCtrl && !hasMeta;
  }

  /// Converts this binding into one or more [SingleActivator]s suitable for
  /// `CallbackShortcuts`.
  List<SingleActivator> toActivators({
    required bool isMac,
    bool acceptEitherPrimary = false,
    bool includeRepeats = true,
  }) {
    final targetKey = key;
    if (ctrl && primary) {
      return [
        SingleActivator(
          targetKey,
          control: true,
          meta: true,
          alt: alt,
          shift: shift,
          includeRepeats: includeRepeats,
        ),
      ];
    }
    if (ctrl) {
      return [
        SingleActivator(
          targetKey,
          control: true,
          alt: alt,
          shift: shift,
          includeRepeats: includeRepeats,
        ),
      ];
    }
    if (primary) {
      if (acceptEitherPrimary) {
        return [
          SingleActivator(
            targetKey,
            control: true,
            alt: alt,
            shift: shift,
            includeRepeats: includeRepeats,
          ),
          SingleActivator(
            targetKey,
            meta: true,
            alt: alt,
            shift: shift,
            includeRepeats: includeRepeats,
          ),
        ];
      }
      return [
        SingleActivator(
          targetKey,
          control: !isMac,
          meta: isMac,
          alt: alt,
          shift: shift,
          includeRepeats: includeRepeats,
        ),
      ];
    }
    return [
      SingleActivator(
        targetKey,
        alt: alt,
        shift: shift,
        includeRepeats: includeRepeats,
      ),
    ];
  }

  /// Normalized equality key taking platform Ctrl vs Cmd semantics into account.
  (int keyId, bool hasCtrl, bool hasMeta, bool alt, bool shift) _normalized(
    bool isMac,
  ) {
    final hasCtrl = ctrl || (!isMac && primary);
    final hasMeta = isMac && primary;
    return (keyId, hasCtrl, hasMeta, alt, shift);
  }

  bool conflictsWith(KeyBinding other, {required bool isMac}) =>
      _normalized(isMac) == other._normalized(isMac);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyBinding &&
          other.keyId == keyId &&
          other.primary == primary &&
          other.ctrl == ctrl &&
          other.alt == alt &&
          other.shift == shift);

  @override
  int get hashCode => Object.hash(keyId, primary, ctrl, alt, shift);

  @override
  String toString() => 'KeyBinding(${serialize()})';
}

/// Every configurable keyboard shortcut in the app.
///
/// Each entry carries its stable persistence [id], its [group], its
/// [defaultBinding], and any [defaultAlternates] that also trigger the action
/// while it remains at its default (for example `Backspace` alongside `Alt+↑`,
/// or `K` alongside `Space`). Once the user rebinds or clears an action, only
/// their chosen binding (or none) applies.
enum ShortcutAction {
  // ── App & Tabs ────────────────────────────────────────────────────────────
  appOpenSettings(
    id: 'app.openSettings',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.comma,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  appShowShortcuts(
    id: 'app.showShortcuts',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.f1,
  ),
  appNewWindow(
    id: 'app.newWindow',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.keyN,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  tabNew(
    id: 'tab.new',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.keyT,
    defaultPrimary: true,
  ),
  tabClose(
    id: 'tab.close',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.keyW,
    defaultPrimary: true,
  ),
  tabNext(
    id: 'tab.next',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.tab,
    defaultCtrl: true,
  ),
  tabPrevious(
    id: 'tab.previous',
    group: ShortcutGroup.app,
    defaultKey: LogicalKeyboardKey.tab,
    defaultCtrl: true,
    defaultShift: true,
  ),

  // ── File Manager ──────────────────────────────────────────────────────────
  browserBack(
    id: 'browser.back',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.arrowLeft,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  browserForward(
    id: 'browser.forward',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.arrowRight,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  browserUp(
    id: 'browser.up',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.arrowUp,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  browserEditPath(
    id: 'browser.editPath',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyL,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserSearch(
    id: 'browser.search',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyF,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserRefresh(
    id: 'browser.refresh',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.f5,
    acceptEitherPrimary: true,
  ),
  browserNewFolder(
    id: 'browser.newFolder',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyN,
    defaultPrimary: true,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),
  browserSelectAll(
    id: 'browser.selectAll',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyA,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserCopy(
    id: 'browser.copy',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyC,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserCut(
    id: 'browser.cut',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyX,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserPaste(
    id: 'browser.paste',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.keyV,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  browserRename(
    id: 'browser.rename',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.f2,
    acceptEitherPrimary: true,
  ),
  browserDelete(
    id: 'browser.delete',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.delete,
    acceptEitherPrimary: true,
  ),
  browserOpen(
    id: 'browser.open',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.enter,
    acceptEitherPrimary: true,
  ),
  browserClearSelection(
    id: 'browser.clearSelection',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.escape,
    acceptEitherPrimary: true,
  ),
  browserJumpFirst(
    id: 'browser.jumpFirst',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.home,
    acceptEitherPrimary: true,
    allowShiftVariant: true,
  ),
  browserJumpLast(
    id: 'browser.jumpLast',
    group: ShortcutGroup.fileBrowser,
    defaultKey: LogicalKeyboardKey.end,
    acceptEitherPrimary: true,
    allowShiftVariant: true,
  ),

  // ── Media Viewer ──────────────────────────────────────────────────────────
  mediaPlayPause(
    id: 'media.playPause',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.space,
    acceptEitherPrimary: true,
  ),
  mediaSeekBack(
    id: 'media.seekBack',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.arrowLeft,
    acceptEitherPrimary: true,
    allowShiftVariant: true,
  ),
  mediaSeekForward(
    id: 'media.seekForward',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.arrowRight,
    acceptEitherPrimary: true,
    allowShiftVariant: true,
  ),
  mediaSeekBack10(
    id: 'media.seekBack10',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyJ,
    acceptEitherPrimary: true,
  ),
  mediaSeekForward10(
    id: 'media.seekForward10',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyL,
    acceptEitherPrimary: true,
  ),
  mediaVolumeUp(
    id: 'media.volumeUp',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.arrowUp,
    acceptEitherPrimary: true,
  ),
  mediaVolumeDown(
    id: 'media.volumeDown',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.arrowDown,
    acceptEitherPrimary: true,
  ),
  mediaMute(
    id: 'media.mute',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyM,
    acceptEitherPrimary: true,
  ),
  mediaSpeedDown(
    id: 'media.speedDown',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.comma,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),
  mediaSpeedUp(
    id: 'media.speedUp',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.period,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),
  mediaJumpStart(
    id: 'media.jumpStart',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.home,
    acceptEitherPrimary: true,
  ),
  mediaJumpEnd(
    id: 'media.jumpEnd',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.end,
    acceptEitherPrimary: true,
  ),
  mediaSubtitles(
    id: 'media.subtitles',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyC,
    acceptEitherPrimary: true,
  ),
  mediaAbLoop(
    id: 'media.abLoop',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyA,
    acceptEitherPrimary: true,
  ),
  mediaNext(
    id: 'media.next',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyN,
    acceptEitherPrimary: true,
  ),
  mediaPrevious(
    id: 'media.previous',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyP,
    acceptEitherPrimary: true,
  ),
  mediaCopyImage(
    id: 'media.copyImage',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyC,
    defaultPrimary: true,
    desktopOnly: true,
    acceptEitherPrimary: true,
  ),
  mediaRotate(
    id: 'media.rotate',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyR,
    acceptEitherPrimary: true,
  ),
  mediaFileInfo(
    id: 'media.fileInfo',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyI,
    acceptEitherPrimary: true,
  ),
  mediaBookmark(
    id: 'media.bookmark',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyB,
    acceptEitherPrimary: true,
  ),
  mediaThumbnails(
    id: 'media.thumbnails',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyT,
    acceptEitherPrimary: true,
  ),
  mediaOpenWith(
    id: 'media.openWith',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyO,
    acceptEitherPrimary: true,
  ),
  mediaRename(
    id: 'media.rename',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.f2,
    acceptEitherPrimary: true,
  ),
  mediaDelete(
    id: 'media.delete',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.delete,
    acceptEitherPrimary: true,
  ),
  mediaToggleUi(
    id: 'media.toggleUi',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyH,
    acceptEitherPrimary: true,
  ),
  mediaFullscreen(
    id: 'media.fullscreen',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.keyF,
    desktopOnly: true,
    acceptEitherPrimary: true,
  ),
  mediaClose(
    id: 'media.close',
    group: ShortcutGroup.mediaViewer,
    defaultKey: LogicalKeyboardKey.escape,
    acceptEitherPrimary: true,
  ),

  // ── Text Editor ───────────────────────────────────────────────────────────
  editorSave(
    id: 'editor.save',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyS,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorFind(
    id: 'editor.find',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyF,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorFindNext(
    id: 'editor.findNext',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.f3,
    acceptEitherPrimary: true,
  ),
  editorFindPrevious(
    id: 'editor.findPrevious',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.f3,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),
  editorGoToLine(
    id: 'editor.goToLine',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyG,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorUndo(
    id: 'editor.undo',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyZ,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorRedo(
    id: 'editor.redo',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyY,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorSelectAll(
    id: 'editor.selectAll',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyA,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorToggleComment(
    id: 'editor.toggleComment',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.slash,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorWordWrap(
    id: 'editor.wordWrap',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyZ,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  editorMoveLineUp(
    id: 'editor.moveLineUp',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.arrowUp,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  editorMoveLineDown(
    id: 'editor.moveLineDown',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.arrowDown,
    defaultAlt: true,
    acceptEitherPrimary: true,
  ),
  editorIndent(
    id: 'editor.indent',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.tab,
    acceptEitherPrimary: true,
  ),
  editorOutdent(
    id: 'editor.outdent',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.tab,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),
  editorCloseTab(
    id: 'editor.closeTab',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.keyW,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorNextTab(
    id: 'editor.nextTab',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.tab,
    defaultPrimary: true,
    acceptEitherPrimary: true,
  ),
  editorPreviousTab(
    id: 'editor.previousTab',
    group: ShortcutGroup.textEditor,
    defaultKey: LogicalKeyboardKey.tab,
    defaultPrimary: true,
    defaultShift: true,
    acceptEitherPrimary: true,
  ),

  // ── PDF Viewer (desktop) ──────────────────────────────────────────────────
  pdfFind(
    id: 'pdf.find',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.keyF,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfFindNext(
    id: 'pdf.findNext',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.f3,
    desktopOnly: true,
  ),
  pdfFindPrevious(
    id: 'pdf.findPrevious',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.f3,
    defaultShift: true,
    desktopOnly: true,
  ),
  pdfPrint(
    id: 'pdf.print',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.keyP,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfZoomIn(
    id: 'pdf.zoomIn',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.equal,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfZoomOut(
    id: 'pdf.zoomOut',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.minus,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfFitZoom(
    id: 'pdf.fitZoom',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.digit0,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfCopy(
    id: 'pdf.copy',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.keyC,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfSelectAll(
    id: 'pdf.selectAll',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.keyA,
    defaultPrimary: true,
    desktopOnly: true,
  ),
  pdfPageNext(
    id: 'pdf.pageNext',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.pageDown,
    desktopOnly: true,
  ),
  pdfPagePrevious(
    id: 'pdf.pagePrevious',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.pageUp,
    desktopOnly: true,
  ),
  pdfFirstPage(
    id: 'pdf.firstPage',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.home,
    desktopOnly: true,
  ),
  pdfLastPage(
    id: 'pdf.lastPage',
    group: ShortcutGroup.pdfViewer,
    defaultKey: LogicalKeyboardKey.end,
    desktopOnly: true,
  ),

  // ── Comic / Book Reader ───────────────────────────────────────────────────
  comicNextPage(
    id: 'comic.nextPage',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.pageDown,
  ),
  comicPreviousPage(
    id: 'comic.previousPage',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.pageUp,
  ),
  comicScrollDown(
    id: 'comic.scrollDown',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.arrowDown,
  ),
  comicScrollUp(
    id: 'comic.scrollUp',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.arrowUp,
  ),
  comicFirstPage(
    id: 'comic.firstPage',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.home,
  ),
  comicLastPage(
    id: 'comic.lastPage',
    group: ShortcutGroup.comicReader,
    defaultKey: LogicalKeyboardKey.end,
  ),

  // ── Image Editor ──────────────────────────────────────────────────────────
  imageEditorUndo(
    id: 'imageEditor.undo',
    group: ShortcutGroup.imageEditor,
    defaultKey: LogicalKeyboardKey.keyZ,
    defaultPrimary: true,
  ),
  imageEditorSave(
    id: 'imageEditor.save',
    group: ShortcutGroup.imageEditor,
    defaultKey: LogicalKeyboardKey.keyS,
    defaultPrimary: true,
  ),

  // ── Authenticator ─────────────────────────────────────────────────────────
  authSearch(
    id: 'auth.search',
    group: ShortcutGroup.authenticator,
    defaultKey: LogicalKeyboardKey.keyF,
    defaultPrimary: true,
  ),
  authRefresh(
    id: 'auth.refresh',
    group: ShortcutGroup.authenticator,
    defaultKey: LogicalKeyboardKey.f5,
  );

  const ShortcutAction({
    required this.id,
    required this.group,
    required this.defaultKey,
    this.defaultPrimary = false,
    this.defaultCtrl = false,
    this.defaultAlt = false,
    this.defaultShift = false,
    this.desktopOnly = false,
    this.acceptEitherPrimary = false,
    this.allowShiftVariant = false,
  });

  final String id;
  final ShortcutGroup group;
  final LogicalKeyboardKey defaultKey;
  final bool defaultPrimary;
  final bool defaultCtrl;
  final bool defaultAlt;
  final bool defaultShift;
  final bool desktopOnly;
  final bool acceptEitherPrimary;
  final bool allowShiftVariant;

  KeyBinding get defaultBinding => KeyBinding(
    keyId: defaultKey.keyId,
    primary: defaultPrimary,
    ctrl: defaultCtrl,
    alt: defaultAlt,
    shift: defaultShift,
  );

  /// Secondary bindings that also trigger this action while it remains at its
  /// default, expressed with `LogicalKeyboardKey` constants so no key IDs are
  /// hard-coded.
  List<KeyBinding> get defaultAlternates => switch (this) {
    ShortcutAction.browserUp => [KeyBinding.of(LogicalKeyboardKey.backspace)],
    ShortcutAction.browserEditPath => [
      KeyBinding.of(LogicalKeyboardKey.keyD, alt: true),
      KeyBinding.of(LogicalKeyboardKey.f4),
    ],
    ShortcutAction.browserOpen => [
      KeyBinding.of(LogicalKeyboardKey.numpadEnter),
    ],
    ShortcutAction.mediaPlayPause => [KeyBinding.of(LogicalKeyboardKey.keyK)],
    ShortcutAction.mediaSpeedDown => [
      KeyBinding.of(LogicalKeyboardKey.less),
      KeyBinding.of(LogicalKeyboardKey.less, shift: true),
    ],
    ShortcutAction.mediaSpeedUp => [
      KeyBinding.of(LogicalKeyboardKey.greater),
      KeyBinding.of(LogicalKeyboardKey.greater, shift: true),
    ],
    ShortcutAction.mediaNext => [KeyBinding.of(LogicalKeyboardKey.pageDown)],
    ShortcutAction.mediaPrevious => [KeyBinding.of(LogicalKeyboardKey.pageUp)],
    ShortcutAction.mediaFullscreen => [KeyBinding.of(LogicalKeyboardKey.f11)],
    ShortcutAction.editorRedo => [
      KeyBinding.of(LogicalKeyboardKey.keyZ, primary: true, shift: true),
    ],
    ShortcutAction.pdfFindNext => [
      KeyBinding.of(LogicalKeyboardKey.keyG, primary: true),
    ],
    ShortcutAction.pdfFindPrevious => [
      KeyBinding.of(LogicalKeyboardKey.keyG, primary: true, shift: true),
    ],
    ShortcutAction.pdfZoomIn => [
      KeyBinding.of(LogicalKeyboardKey.equal, primary: true, shift: true),
      KeyBinding.of(LogicalKeyboardKey.add, primary: true),
      KeyBinding.of(LogicalKeyboardKey.add, primary: true, shift: true),
      KeyBinding.of(LogicalKeyboardKey.numpadAdd, primary: true),
    ],
    ShortcutAction.pdfZoomOut => [
      KeyBinding.of(LogicalKeyboardKey.numpadSubtract, primary: true),
    ],
    ShortcutAction.pdfFitZoom => [
      KeyBinding.of(LogicalKeyboardKey.numpad0, primary: true),
    ],
    ShortcutAction.pdfCopy => [
      KeyBinding.of(LogicalKeyboardKey.insert, primary: true),
    ],
    ShortcutAction.pdfPageNext => [KeyBinding.of(LogicalKeyboardKey.space)],
    ShortcutAction.pdfPagePrevious => [
      KeyBinding.of(LogicalKeyboardKey.space, shift: true),
    ],
    ShortcutAction.comicNextPage => [KeyBinding.of(LogicalKeyboardKey.space)],
    _ => const [],
  };

  static final Map<String, ShortcutAction> _byId = {
    for (final a in ShortcutAction.values) a.id: a,
  };

  static ShortcutAction? fromId(String id) => _byId[id];

  static List<ShortcutAction> inGroup(
    ShortcutGroup group, {
    required bool isDesktop,
  }) => [
    for (final a in ShortcutAction.values)
      if (a.group == group && (!a.desktopOnly || isDesktop)) a,
  ];
}

/// Describes a conflict between two actions sharing a key binding in the same
/// active scope.
@immutable
class ShortcutConflict {
  const ShortcutConflict({
    required this.action,
    required this.binding,
    required this.isAlternate,
  });

  final ShortcutAction action;
  final KeyBinding binding;
  final bool isAlternate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShortcutConflict &&
          other.action == action &&
          other.binding == binding &&
          other.isAlternate == isAlternate);

  @override
  int get hashCode => Object.hash(action, binding, isAlternate);
}

/// User overrides layered on top of [ShortcutAction]'s defaults.
///
/// An absent entry means "use default (including alternates)". A present `null`
/// value means "explicitly unbound". A non-null value replaces the default.
@immutable
class KeyboardShortcutBindings {
  const KeyboardShortcutBindings([
    Map<String, KeyBinding?> overrides = const {},
  ]) : _overrides = overrides;

  final Map<String, KeyBinding?> _overrides;

  bool get hasCustomizations => _overrides.isNotEmpty;

  int get customizationCount => _overrides.length;

  bool isCustomized(ShortcutAction action) => _overrides.containsKey(action.id);

  /// The primary binding for [action], or `null` if explicitly unbound.
  KeyBinding? primaryOf(ShortcutAction action) {
    if (_overrides.containsKey(action.id)) return _overrides[action.id];
    return action.defaultBinding;
  }

  /// All bindings currently active for [action]: its default plus alternates
  /// when unmodified, its single custom binding when rebound, or empty when
  /// explicitly unbound.
  List<KeyBinding> activeBindingsOf(ShortcutAction action) {
    if (_overrides.containsKey(action.id)) {
      final custom = _overrides[action.id];
      return custom == null ? const [] : [custom];
    }
    if (action.defaultAlternates.isEmpty) return [action.defaultBinding];
    return [action.defaultBinding, ...action.defaultAlternates];
  }

  /// The alternate bindings currently shown next to the primary keycap. Only
  /// non-empty while [action] is still at its default.
  List<KeyBinding> activeAlternatesOf(ShortcutAction action) =>
      _overrides.containsKey(action.id) ? const [] : action.defaultAlternates;

  /// Distinct human-readable display alternates (collapses shifted duplicates
  /// like `Shift+,` / `<` / `Shift+<` and `Ctrl+=` / `Ctrl++` / `Ctrl+Numpad+`
  /// so the map stays crisp).
  List<String> displayAlternatesOf(
    ShortcutAction action, {
    required bool isMac,
  }) {
    if (_overrides.containsKey(action.id)) return const [];
    final primaryLabel = action.defaultBinding.format(isMac: isMac);
    final seen = <String>{primaryLabel};
    final out = <String>[];
    for (final alt in action.defaultAlternates) {
      // Skip redundant layout-alias duplicates used strictly for key matching.
      if (action == ShortcutAction.mediaSpeedDown ||
          action == ShortcutAction.mediaSpeedUp ||
          action == ShortcutAction.pdfZoomIn ||
          action == ShortcutAction.pdfZoomOut ||
          action == ShortcutAction.pdfFitZoom ||
          action == ShortcutAction.browserOpen) {
        continue;
      }
      final label = alt.format(isMac: isMac);
      if (seen.add(label)) out.add(label);
    }
    return out;
  }

  bool matches(
    ShortcutAction action,
    KeyEvent event,
    HardwareKeyboard keyboard, {
    required bool isMac,
  }) {
    for (final binding in activeBindingsOf(action)) {
      if (binding.matchesEvent(
        event,
        keyboard,
        isMac: isMac,
        acceptEitherPrimary: action.acceptEitherPrimary,
        allowShiftVariant: action.allowShiftVariant,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Adds all active [SingleActivator]s for [action] to [target].
  void addActivators(
    Map<ShortcutActivator, VoidCallback> target,
    ShortcutAction action,
    VoidCallback callback, {
    required bool isMac,
    bool includeRepeats = true,
  }) {
    for (final binding in activeBindingsOf(action)) {
      for (final activator in binding.toActivators(
        isMac: isMac,
        acceptEitherPrimary: action.acceptEitherPrimary,
        includeRepeats: includeRepeats,
      )) {
        target[activator] = callback;
      }
    }
  }

  /// Formatted label for tooltips and menus (e.g. `"Ctrl+C"`, `"⌘C"`, `"F2"`),
  /// or `null` when [action] is unbound.
  String? tooltipLabel(ShortcutAction action, {required bool isMac}) {
    final binding = primaryOf(action);
    return binding?.format(isMac: isMac);
  }

  /// Whether [groupA] and [groupB] can handle keys simultaneously.
  static bool groupsOverlap(ShortcutGroup groupA, ShortcutGroup groupB) {
    if (groupA == groupB) return true;
    if (groupA == ShortcutGroup.app && groupB.sharesRouteWithApp) return true;
    if (groupB == ShortcutGroup.app && groupA.sharesRouteWithApp) return true;
    return false;
  }

  /// Actions that would conflict with assigning [candidate] to [action].
  List<ShortcutConflict> conflictsFor(
    ShortcutAction action,
    KeyBinding candidate, {
    required bool isMac,
    bool? isDesktop,
  }) {
    final desktop = isDesktop ?? PlatformFeatures.isDesktop;
    final conflicts = <ShortcutConflict>[];
    for (final other in ShortcutAction.values) {
      if (other == action) continue;
      if (other.desktopOnly && !desktop) continue;
      if (!groupsOverlap(action.group, other.group)) continue;
      final active = activeBindingsOf(other);
      for (var i = 0; i < active.length; i++) {
        if (active[i].conflictsWith(candidate, isMac: isMac)) {
          conflicts.add(
            ShortcutConflict(
              action: other,
              binding: active[i],
              isAlternate: i > 0,
            ),
          );
          break;
        }
      }
    }
    return conflicts;
  }

  /// Every action that currently conflicts with another active action in an
  /// overlapping scope (for example after importing a backup with duplicates).
  Map<ShortcutAction, List<ShortcutConflict>> allConflicts({
    required bool isMac,
    bool? isDesktop,
  }) {
    final desktop = isDesktop ?? PlatformFeatures.isDesktop;
    final result = <ShortcutAction, List<ShortcutConflict>>{};
    for (final action in ShortcutAction.values) {
      if (action.desktopOnly && !desktop) continue;
      final primary = primaryOf(action);
      if (primary == null) continue;
      final found = conflictsFor(
        action,
        primary,
        isMac: isMac,
        isDesktop: desktop,
      );
      if (found.isNotEmpty) result[action] = found;
    }
    return result;
  }

  /// Returns a copy with [action] bound to [binding] (or unbound when `null`).
  /// Rebinding back to the exact default removes the override entry so the
  /// stored map stays minimal.
  KeyboardShortcutBindings withBinding(
    ShortcutAction action,
    KeyBinding? binding,
  ) {
    final next = Map<String, KeyBinding?>.from(_overrides);
    if (binding == action.defaultBinding) {
      next.remove(action.id);
    } else {
      next[action.id] = binding;
    }
    return KeyboardShortcutBindings(Map.unmodifiable(next));
  }

  KeyboardShortcutBindings resetAction(ShortcutAction action) {
    if (!_overrides.containsKey(action.id)) return this;
    final next = Map<String, KeyBinding?>.from(_overrides)..remove(action.id);
    return KeyboardShortcutBindings(Map.unmodifiable(next));
  }

  KeyboardShortcutBindings resetAll() =>
      _overrides.isEmpty ? this : const KeyboardShortcutBindings();

  /// Assigns [binding] to [action] and unbinds any [conflicting] actions.
  KeyboardShortcutBindings replaceConflicts(
    ShortcutAction action,
    KeyBinding binding,
    Iterable<ShortcutAction> conflicting,
  ) {
    final next = Map<String, KeyBinding?>.from(_overrides);
    for (final other in conflicting) {
      if (other == action) continue;
      next[other.id] = null;
    }
    if (binding == action.defaultBinding) {
      next.remove(action.id);
    } else {
      next[action.id] = binding;
    }
    return KeyboardShortcutBindings(Map.unmodifiable(next));
  }

  /// Compact JSON-safe map. Empty string encodes an explicitly unbound action.
  Map<String, String> toJson() => {
    for (final entry in _overrides.entries)
      entry.key: entry.value?.serialize() ?? '',
  };

  /// Safely restores bindings from persisted or imported JSON. Unknown action
  /// IDs and malformed values are ignored rather than throwing.
  static KeyboardShortcutBindings fromJson(Object? raw) {
    if (raw is! Map) return const KeyboardShortcutBindings();
    final overrides = <String, KeyBinding?>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is! String || value is! String) continue;
      final action = ShortcutAction.fromId(key);
      if (action == null) continue;
      if (value.isEmpty) {
        overrides[action.id] = null;
        continue;
      }
      final parsed = KeyBinding.tryParse(value);
      if (parsed == null) continue;
      if (parsed != action.defaultBinding) {
        overrides[action.id] = parsed;
      }
    }
    if (overrides.isEmpty) return const KeyboardShortcutBindings();
    return KeyboardShortcutBindings(Map.unmodifiable(overrides));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! KeyboardShortcutBindings) return false;
    if (_overrides.length != other._overrides.length) return false;
    for (final entry in _overrides.entries) {
      if (!other._overrides.containsKey(entry.key)) return false;
      if (other._overrides[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final sorted = _overrides.keys.toList()..sort();
    return Object.hashAll([for (final k in sorted) Object.hash(k, _overrides[k])]);
  }
}

/// Human-readable label for a [LogicalKeyboardKey.keyId] that works in release
/// builds (where `LogicalKeyboardKey.debugName` is stripped).
String keyDisplayLabel(int keyId) {
  final known = _keyDisplayNames[keyId];
  if (known != null) return known;
  final key = LogicalKeyboardKey.findKeyByKeyId(keyId);
  final label = key?.keyLabel ?? '';
  if (label.isNotEmpty) {
    if (label == ' ') return 'Space';
    return label.length == 1 ? label.toUpperCase() : label;
  }
  return '0x${keyId.toRadixString(16).toUpperCase()}';
}

final Map<int, String> _keyDisplayNames = {
  // Letters
  LogicalKeyboardKey.keyA.keyId: 'A',
  LogicalKeyboardKey.keyB.keyId: 'B',
  LogicalKeyboardKey.keyC.keyId: 'C',
  LogicalKeyboardKey.keyD.keyId: 'D',
  LogicalKeyboardKey.keyE.keyId: 'E',
  LogicalKeyboardKey.keyF.keyId: 'F',
  LogicalKeyboardKey.keyG.keyId: 'G',
  LogicalKeyboardKey.keyH.keyId: 'H',
  LogicalKeyboardKey.keyI.keyId: 'I',
  LogicalKeyboardKey.keyJ.keyId: 'J',
  LogicalKeyboardKey.keyK.keyId: 'K',
  LogicalKeyboardKey.keyL.keyId: 'L',
  LogicalKeyboardKey.keyM.keyId: 'M',
  LogicalKeyboardKey.keyN.keyId: 'N',
  LogicalKeyboardKey.keyO.keyId: 'O',
  LogicalKeyboardKey.keyP.keyId: 'P',
  LogicalKeyboardKey.keyQ.keyId: 'Q',
  LogicalKeyboardKey.keyR.keyId: 'R',
  LogicalKeyboardKey.keyS.keyId: 'S',
  LogicalKeyboardKey.keyT.keyId: 'T',
  LogicalKeyboardKey.keyU.keyId: 'U',
  LogicalKeyboardKey.keyV.keyId: 'V',
  LogicalKeyboardKey.keyW.keyId: 'W',
  LogicalKeyboardKey.keyX.keyId: 'X',
  LogicalKeyboardKey.keyY.keyId: 'Y',
  LogicalKeyboardKey.keyZ.keyId: 'Z',
  // Digits
  LogicalKeyboardKey.digit0.keyId: '0',
  LogicalKeyboardKey.digit1.keyId: '1',
  LogicalKeyboardKey.digit2.keyId: '2',
  LogicalKeyboardKey.digit3.keyId: '3',
  LogicalKeyboardKey.digit4.keyId: '4',
  LogicalKeyboardKey.digit5.keyId: '5',
  LogicalKeyboardKey.digit6.keyId: '6',
  LogicalKeyboardKey.digit7.keyId: '7',
  LogicalKeyboardKey.digit8.keyId: '8',
  LogicalKeyboardKey.digit9.keyId: '9',
  // Numpad
  LogicalKeyboardKey.numpad0.keyId: 'Num 0',
  LogicalKeyboardKey.numpad1.keyId: 'Num 1',
  LogicalKeyboardKey.numpad2.keyId: 'Num 2',
  LogicalKeyboardKey.numpad3.keyId: 'Num 3',
  LogicalKeyboardKey.numpad4.keyId: 'Num 4',
  LogicalKeyboardKey.numpad5.keyId: 'Num 5',
  LogicalKeyboardKey.numpad6.keyId: 'Num 6',
  LogicalKeyboardKey.numpad7.keyId: 'Num 7',
  LogicalKeyboardKey.numpad8.keyId: 'Num 8',
  LogicalKeyboardKey.numpad9.keyId: 'Num 9',
  LogicalKeyboardKey.numpadAdd.keyId: 'Num +',
  LogicalKeyboardKey.numpadSubtract.keyId: 'Num -',
  LogicalKeyboardKey.numpadMultiply.keyId: 'Num *',
  LogicalKeyboardKey.numpadDivide.keyId: 'Num /',
  LogicalKeyboardKey.numpadDecimal.keyId: 'Num .',
  LogicalKeyboardKey.numpadEnter.keyId: 'Num Enter',
  // Function keys
  LogicalKeyboardKey.f1.keyId: 'F1',
  LogicalKeyboardKey.f2.keyId: 'F2',
  LogicalKeyboardKey.f3.keyId: 'F3',
  LogicalKeyboardKey.f4.keyId: 'F4',
  LogicalKeyboardKey.f5.keyId: 'F5',
  LogicalKeyboardKey.f6.keyId: 'F6',
  LogicalKeyboardKey.f7.keyId: 'F7',
  LogicalKeyboardKey.f8.keyId: 'F8',
  LogicalKeyboardKey.f9.keyId: 'F9',
  LogicalKeyboardKey.f10.keyId: 'F10',
  LogicalKeyboardKey.f11.keyId: 'F11',
  LogicalKeyboardKey.f12.keyId: 'F12',
  // Navigation & editing
  LogicalKeyboardKey.arrowLeft.keyId: '←',
  LogicalKeyboardKey.arrowRight.keyId: '→',
  LogicalKeyboardKey.arrowUp.keyId: '↑',
  LogicalKeyboardKey.arrowDown.keyId: '↓',
  LogicalKeyboardKey.enter.keyId: 'Enter',
  LogicalKeyboardKey.escape.keyId: 'Esc',
  LogicalKeyboardKey.backspace.keyId: 'Backspace',
  LogicalKeyboardKey.delete.keyId: 'Del',
  LogicalKeyboardKey.insert.keyId: 'Ins',
  LogicalKeyboardKey.tab.keyId: 'Tab',
  LogicalKeyboardKey.space.keyId: 'Space',
  LogicalKeyboardKey.home.keyId: 'Home',
  LogicalKeyboardKey.end.keyId: 'End',
  LogicalKeyboardKey.pageUp.keyId: 'PgUp',
  LogicalKeyboardKey.pageDown.keyId: 'PgDn',
  // Punctuation
  LogicalKeyboardKey.comma.keyId: ',',
  LogicalKeyboardKey.period.keyId: '.',
  LogicalKeyboardKey.slash.keyId: '/',
  LogicalKeyboardKey.backslash.keyId: r'\',
  LogicalKeyboardKey.semicolon.keyId: ';',
  LogicalKeyboardKey.quote.keyId: "'",
  LogicalKeyboardKey.bracketLeft.keyId: '[',
  LogicalKeyboardKey.bracketRight.keyId: ']',
  LogicalKeyboardKey.minus.keyId: '-',
  LogicalKeyboardKey.equal.keyId: '=',
  LogicalKeyboardKey.add.keyId: '+',
  LogicalKeyboardKey.backquote.keyId: '`',
  LogicalKeyboardKey.less.keyId: '<',
  LogicalKeyboardKey.greater.keyId: '>',
  LogicalKeyboardKey.question.keyId: '?',
};
