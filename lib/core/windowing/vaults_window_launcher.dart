/// How code in `core/windowing` asks the app to open the Vaults page in a
/// window of its own, without knowing which feature does it.
///
/// The one that knows how registers itself while it can answer (the file
/// manager's environment does, for as long as the main shell or the desktop
/// session keeper is attached) and unregisters when it cannot, for instance
/// while the lock gate is on screen. With nothing registered, [open] reports
/// that no window was opened and the caller falls back to something else.
class VaultsWindowLauncher {
  VaultsWindowLauncher._();

  static final VaultsWindowLauncher instance = VaultsWindowLauncher._();

  bool Function(String? title)? _open;

  /// Whether something is registered. It does not mean [open] will succeed.
  bool get isRegistered => _open != null;

  /// Replaces whatever was registered before.
  void register(bool Function(String? title) open) => _open = open;

  void unregister() => _open = null;

  /// Opens the Vaults page in a new window, titled [title]. Returns false when
  /// that is not possible.
  bool open({String? title}) => _open?.call(title) ?? false;
}
