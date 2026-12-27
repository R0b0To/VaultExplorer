import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/hold_trigger.dart';
import 'package:vaultexplorer/features/decoy/vault_title_hold.dart';

/// Wraps the file manager's title in a vault revealed from Mask Mode that is
/// kept in front while the app is away ("Hide vault after leaving"). Holding it
/// calls [onHide], the same gesture that revealed the vault, so the person can
/// put it away without waiting for the time to run out.
class HideVaultTrigger extends StatefulWidget {
  const HideVaultTrigger({
    super.key,
    required this.onHide,
    required this.child,
  });

  final VoidCallback onHide;
  final Widget child;

  @override
  State<HideVaultTrigger> createState() => _HideVaultTriggerState();
}

class _HideVaultTriggerState extends State<HideVaultTrigger> {
  late final _hold = HoldTrigger(
    duration: kVaultTitleHoldDuration,
    onComplete: _fire,
  );

  Future<void> _fire() async {
    await HapticFeedback.heavyImpact();
    if (!mounted) return;
    widget.onHide();
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _hold.start(),
      onTapUp: (_) => _hold.cancel(),
      onTapCancel: _hold.cancel,
      child: widget.child,
    );
  }
}
