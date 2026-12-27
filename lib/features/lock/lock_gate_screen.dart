import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/app/main_shell.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/browser/browser_tabs_host.dart';
import 'package:vaultexplorer/features/browser/models/browser_viewport_options.dart';
import 'package:vaultexplorer/features/lock/lock_gate_controller.dart';
import 'package:vaultexplorer/features/lock/widgets/pattern_lock_view.dart';
import 'package:vaultexplorer/features/lock/widgets/pin_lock_view.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

enum _LockGateCredential { biometric, pattern, pin, password }

class LockGateScreen extends ConsumerStatefulWidget {
  final bool popOnSuccess;

  const LockGateScreen({super.key, this.popOnSuccess = false});

  @override
  ConsumerState<LockGateScreen> createState() => _LockGateScreenState();
}

const _kLogTag = 'LockGateScreen';

/// How long after the app is in the foreground the gate waits before it
/// starts the biometric prompt by itself, so the window has settled (and the
/// keyguard is gone) by the time the system prompt is asked to appear.
const _kAutoPromptDelay = Duration(milliseconds: 300);

class _LockGateScreenState extends ConsumerState<LockGateScreen>
    with WidgetsBindingObserver {
  final _pwCtrl = TextEditingController();
  bool _obscure = true;
  bool _navigating = false;

  /// The gate has loaded with biometrics as its method and still owes the
  /// person the prompt that opens on its own. Cleared once that prompt has
  /// been started; see [_armAutoPrompt].
  bool _autoPromptPending = false;
  Timer? _autoPromptTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoPromptTimer?.cancel();
    _pwCtrl.dispose();
    super.dispose();
  }

  /// Same notion of "in the foreground" the decoy shell uses: a null state
  /// (no lifecycle message yet) counts as foreground.
  bool get _isForeground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  /// Asks for the biometric prompt to open on its own, as soon as the app is
  /// in the foreground.
  ///
  /// The gate is not always created with the app in the foreground. With the
  /// app lock on "Immediately" and following the screen lock, it is pushed by
  /// `SessionLockController.handleScreenOff`, while the screen is turning off
  /// and the activity is being paused. The system biometric prompt cannot be
  /// shown to an activity in that state: androidx silently drops a request
  /// made once the activity has stopped (no callback, so the plugin's future
  /// never completes), and one made while it is pausing is cancelled by the
  /// system, which [LockGate.tryBiometric] swallows as a dismissal. All that
  /// is left to show the prompt then is the plugin's restart on resume, which
  /// starts in the middle of the resume transition; when that one does not
  /// take, the gate sits on its biometric screen and the person has to press
  /// Authenticate.
  ///
  /// So the prompt is only started while the app is resumed. When the gate is
  /// not in that state yet, [didChangeAppLifecycleState] starts it on the next
  /// resume.
  void _armAutoPrompt() {
    _autoPromptPending = true;
    _startAutoPromptWhenForeground();
  }

  void _startAutoPromptWhenForeground() {
    if (!_autoPromptPending) return;
    if (!_isForeground) {
      VeLog.d(
        _kLogTag,
        'auto biometric prompt deferred until resumed '
        '(lifecycle=${WidgetsBinding.instance.lifecycleState})',
      );
      return;
    }
    _autoPromptTimer?.cancel();
    _autoPromptTimer = Timer(_kAutoPromptDelay, () {
      if (!mounted || !_autoPromptPending) return;
      // The app can leave again during the delay (the screen going off right
      // after the gate appeared); the next resume starts the prompt then.
      if (!_isForeground) return;
      _autoPromptPending = false;
      VeLog.d(_kLogTag, 'auto biometric prompt: starting');
      ref.read(lockGateProvider.notifier).tryBiometric(context.l10n);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _startAutoPromptWhenForeground();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        // Still pending when it had not started yet, so it starts on resume.
        _autoPromptTimer?.cancel();
        _autoPromptTimer = null;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void _goToDashboard() {
    if (_navigating) return;
    _navigating = true;
    if (widget.popOnSuccess) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
  }

  void _goToDecoyContainer(MountedContainer container) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SkinAreaScope(area: SkinArea.files, child: BrowserTabsShell(
          initialContainer: container,
          appRoot: true,
          resolveContainer: (volId) =>
              volId == container.volId ? container : null,
          mountedContainers: () => const <MountedContainer>[],
          primaryLocalContainer: () => container,
          viewportOptions: const BrowserViewportOptions(showBackButton: false),
        )),
      ),
    );
  }

  Future<void> _checkPassword() async {
    final l10n = context.l10n;
    final wrongPassword = await ref
        .read(lockGateProvider.notifier)
        .checkPassword(_pwCtrl.text, l10n);
    if (wrongPassword && mounted) {
      _pwCtrl.clear();
    }
  }

  /// The credential the gate is showing right now: the active method, or the
  /// one the person (or a failed biometric prompt) moved to.
  MasterUnlockMethod _shownMethod(AppSettings s, LockGateState state) {
    if (!state.showPasswordFallback) return s.masterUnlockMethod;
    return state.fallbackCredential ?? _defaultFallback(s, state);
  }

  /// Where the gate goes when it leaves the active method without being told
  /// where: the first other credential that is set. Password entry also
  /// counts while a duress password exists, so it can still be typed on a
  /// PIN- or pattern-only lock.
  MasterUnlockMethod _defaultFallback(AppSettings s, LockGateState state) {
    final primary = s.masterUnlockMethod;
    final other = s.masterFallbackFor(primary);
    if (other != null) return other;
    if (state.duressPasswordEntry && primary != MasterUnlockMethod.password) {
      return MasterUnlockMethod.password;
    }
    if (primary.isCredential) return primary;
    return s.configuredMasterCredentials.firstOrNull ??
        MasterUnlockMethod.password;
  }

  _LockGateCredential _credentialFor(AppSettings s, LockGateState state) {
    switch (_shownMethod(s, state)) {
      case MasterUnlockMethod.biometrics:
        return _LockGateCredential.biometric;
      case MasterUnlockMethod.pattern:
        return _LockGateCredential.pattern;
      case MasterUnlockMethod.pin:
        return _LockGateCredential.pin;
      case MasterUnlockMethod.password:
        return _LockGateCredential.password;
    }
  }

  /// The other ways in from [shown]: every other credential that is set, and
  /// biometrics when they are the active method and the gate has moved off
  /// them.
  List<MasterUnlockMethod> _switchTargets(
    AppSettings s,
    LockGateState state,
    MasterUnlockMethod shown,
  ) => [
    for (final m in MasterUnlockMethod.credentials)
      if (m != shown &&
          (s.hasMasterCredentialFor(m) ||
              (m == MasterUnlockMethod.password && state.duressPasswordEntry)))
        m,
    if (s.masterUnlockMethod == MasterUnlockMethod.biometrics &&
        shown != MasterUnlockMethod.biometrics)
      MasterUnlockMethod.biometrics,
  ];

  Widget _switchButton(MasterUnlockMethod target) {
    final l10n = context.l10n;
    final notifier = ref.read(lockGateProvider.notifier);
    void onTap() {
      _pwCtrl.clear();
      if (target == MasterUnlockMethod.biometrics) {
        notifier.setShowPasswordFallback(false);
        notifier.tryBiometric(l10n);
      } else {
        notifier.showCredential(target);
      }
    }

    if (target == MasterUnlockMethod.password) {
      return TextButton(
        onPressed: onTap,
        child: Text(l10n.usePasswordInsteadButtonLabel),
      );
    }
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(target.icon, size: 18),
      label: Text(target.getLocalizedLabel(l10n)),
    );
  }

  /// The button next to "Authenticate" on the biometric screen that moves to
  /// the credential behind it, or null when there is nowhere to go.
  Widget? _biometricFallbackButton(
    AppSettings s,
    LockGateState state,
    double height,
  ) {
    if (s.configuredMasterCredentials.isEmpty && !state.duressPasswordEntry) {
      return null;
    }
    final l10n = context.l10n;
    final fallback = _defaultFallback(s, state);
    return OutlinedButton(
      onPressed: () =>
          ref.read(lockGateProvider.notifier).setShowPasswordFallback(true),
      style: OutlinedButton.styleFrom(minimumSize: Size(0, height)),
      child: Text(
        fallback == MasterUnlockMethod.password
            ? l10n.usePasswordButtonLabel
            : fallback.getLocalizedLabel(l10n),
      ),
    );
  }

  /// One button per way to switch away from [shown]; empty when there is none.
  List<Widget> _buildSwitchButtons(
    AppSettings s,
    LockGateState state,
    MasterUnlockMethod shown,
  ) => [
    for (final target in _switchTargets(s, state, shown)) _switchButton(target),
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lockGateProvider);
    ref.listen<LockGateState>(lockGateProvider, (previous, next) {
      // The gate switched biometric unlock off before it was ever shown (the
      // device's biometrics changed); say why it is asking for the password.
      if (next.biometricsChanged && !(previous?.biometricsChanged ?? false)) {
        final l10n = context.l10n;
        Future<void>.microtask(() {
          if (mounted) {
            ref
                .read(lockGateProvider.notifier)
                .showBiometricsChangedNotice(l10n);
          }
        });
      }
      if (next.decoyNavigateTick > (previous?.decoyNavigateTick ?? 0)) {
        final container = next.decoyContainer;
        if (container != null) _goToDecoyContainer(container);
        return;
      }
      if (next.navigateTick > (previous?.navigateTick ?? 0)) {
        _goToDashboard();
        return;
      }
      final justLoadedWithBiometrics =
          previous?.settings == null &&
          next.settings?.masterUnlockMethod == MasterUnlockMethod.biometrics;
      if (justLoadedWithBiometrics) _armAutoPrompt();
    });

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    if (state.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }
    final s = state.settings!;
    final isLockedOut = state.isLockedOut;
    final credential = _credentialFor(s, state);

    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;

    return Scaffold(
      body: SafeArea(
        child: isLandscape
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ── Left: Branding, Info, Error & Fallback Action ──
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.asset(
                                    'assets/images/app_icon.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.l10n.brandNameNoSpace,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.enterPasswordSubtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (state.error != null &&
                                  credential != _LockGateCredential.password) ...[
                                const SizedBox(height: 8),
                                Text(
                                  state.error!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              if (credential == _LockGateCredential.pattern ||
                                  credential == _LockGateCredential.pin) ...[
                                const SizedBox(height: 8),
                                ..._buildSwitchButtons(
                                  s,
                                  state,
                                  _shownMethod(s, state),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const VerticalDivider(width: 1),
                    const SizedBox(width: 16),
                    // ── Right: Scaled Lock View (Directly Bounded, No Extra Column) ──
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: _buildLandscapeRightSide(
                          credential: credential,
                          state: state,
                          isLockedOut: isLockedOut,
                          cs: cs,
                          textTheme: textTheme,
                          mq: mq,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AutofillGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              'assets/images/app_icon.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          context.l10n.brandNameNoSpace,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.enterPasswordSubtitle,
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 36),
                        ..._buildPortraitCredential(
                          credential: credential,
                          state: state,
                          isLockedOut: isLockedOut,
                          cs: cs,
                          textTheme: textTheme,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLandscapeRightSide({
    required _LockGateCredential credential,
    required LockGateState state,
    required bool isLockedOut,
    required ColorScheme cs,
    required TextTheme textTheme,
    required MediaQueryData mq,
  }) {
    switch (credential) {
      case _LockGateCredential.pattern:
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: mq.size.height * 0.74,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: PatternLockView(
              hideTrace: LockInputPrivacy.hidePatternTrace,
              key: ValueKey(state.patternResetKey),
              enabled: !isLockedOut,
              showError: state.patternError,
              onPatternComplete: (pattern) => ref
                  .read(lockGateProvider.notifier)
                  .onPatternComplete(pattern, context.l10n),
            ),
          ),
        );

      case _LockGateCredential.pin:
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: mq.size.height * 0.76,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: PinLockView(
              scramble: LockInputPrivacy.scramblePinPad,
              key: ValueKey(state.pinResetKey),
              enabled: !isLockedOut,
              showError: state.pinError,
              onPinComplete: (pin) => ref
                  .read(lockGateProvider.notifier)
                  .onPinComplete(pin, context.l10n),
            ),
          ),
        );

      case _LockGateCredential.biometric:
        final landscapeBioFallback = _biometricFallbackButton(
          state.settings!,
          state,
          44,
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.fingerprint_rounded,
                  size: 44,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  if (landscapeBioFallback != null) ...[
                    Expanded(child: landscapeBioFallback),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: isLockedOut
                          ? null
                          : () => ref
                                .read(lockGateProvider.notifier)
                                .tryBiometric(context.l10n),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text(context.l10n.authenticateButtonLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

     case _LockGateCredential.password:
        final passwordSwitchButtons = _buildSwitchButtons(
          state.settings!,
          state,
          MasterUnlockMethod.password,
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _pwCtrl,
                  obscureText: _obscure,
                  enabled: !isLockedOut && !state.checking,
                  autofocus: true,
                  autofillHints: null,
                  onSubmitted: (_) => _checkPassword(),
                  decoration: InputDecoration(
                    labelText: context.l10n.masterPasswordFieldLabelTitleCase,
                    prefixIcon: const Icon(Icons.key_rounded, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.error!,
                    style: textTheme.bodySmall?.copyWith(color: cs.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: (state.checking || isLockedOut)
                      ? null
                      : _checkPassword,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  child: state.checking
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(cs.onPrimary),
                          ),
                        )
                      : Text(context.l10n.unlock),
                ),
                if (passwordSwitchButtons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...passwordSwitchButtons,
                ],
              ],
            ),
          ),
        );
    }
  }

  List<Widget> _buildPortraitCredential({
    required _LockGateCredential credential,
    required LockGateState state,
    required bool isLockedOut,
    required ColorScheme cs,
    required TextTheme textTheme,
  }) {
    switch (credential) {
      case _LockGateCredential.biometric:
        final portraitBioFallback = _biometricFallbackButton(
          state.settings!,
          state,
          48,
        );
        return [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fingerprint_rounded,
              size: 56,
              color: cs.primary,
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 16),
            Text(
              state.error!,
              style: textTheme.bodySmall?.copyWith(color: cs.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              if (portraitBioFallback != null) ...[
                Expanded(child: portraitBioFallback),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: isLockedOut
                      ? null
                      : () => ref
                            .read(lockGateProvider.notifier)
                            .tryBiometric(context.l10n),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(context.l10n.authenticateButtonLabel),
                ),
              ),
            ],
          ),
        ];

      case _LockGateCredential.pattern:
        return [
          Text(
            context.l10n.drawUnlockPatternTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: PatternLockView(
              hideTrace: LockInputPrivacy.hidePatternTrace,
              key: ValueKey(state.patternResetKey),
              enabled: !isLockedOut,
              showError: state.patternError,
              onPatternComplete: (pattern) => ref
                  .read(lockGateProvider.notifier)
                  .onPatternComplete(pattern, context.l10n),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Text(
              state.error!,
              style: textTheme.bodySmall?.copyWith(color: cs.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 12),
          ..._buildSwitchButtons(
            state.settings!,
            state,
            _shownMethod(state.settings!, state),
          ),
        ];

      case _LockGateCredential.pin:
        return [
          Text(
            context.l10n.enterUnlockPinTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: PinLockView(
              scramble: LockInputPrivacy.scramblePinPad,
              key: ValueKey(state.pinResetKey),
              enabled: !isLockedOut,
              showError: state.pinError,
              onPinComplete: (pin) => ref
                  .read(lockGateProvider.notifier)
                  .onPinComplete(pin, context.l10n),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Text(
              state.error!,
              style: textTheme.bodySmall?.copyWith(color: cs.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 12),
          ..._buildSwitchButtons(
            state.settings!,
            state,
            _shownMethod(state.settings!, state),
          ),
        ];

      case _LockGateCredential.password:
        final passwordSwitchButtons = _buildSwitchButtons(
          state.settings!,
          state,
          MasterUnlockMethod.password,
        );
        return [
          TextField(
            controller: _pwCtrl,
            obscureText: _obscure,
            enabled: !isLockedOut && !state.checking,
            autofocus: true,
            autofillHints: null,
            onSubmitted: (_) => _checkPassword(),
            decoration: InputDecoration(
              labelText: context.l10n.masterPasswordFieldLabelTitleCase,
              prefixIcon: const Icon(Icons.key_rounded, size: 18),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Text(
              state.error!,
              style: textTheme.bodySmall?.copyWith(color: cs.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: (state.checking || isLockedOut)
                ? null
                : _checkPassword,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: state.checking
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation(cs.onPrimary),
                    ),
                  )
                : Text(context.l10n.unlock),
          ),
          if (passwordSwitchButtons.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...passwordSwitchButtons,
          ],
        ];
    }
  }
}