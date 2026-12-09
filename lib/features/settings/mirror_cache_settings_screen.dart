import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vaultexplorer/core/api/mirror_cache_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';

/// The size limit and a clear button for the SAF mirror's read cache (see
/// MirrorSyncCoordinator.kt). Only vaults reached through a document provider
/// that cannot be read directly -- cloud folders and the like -- keep copies;
/// SD cards and USB drives are read in place and use none, which the screen
/// says up front. Self-contained load/reload like QuickCaptureSettingsScreen,
/// since it only needs its own small snapshot.
class MirrorCacheSettingsScreen extends ConsumerStatefulWidget {
  const MirrorCacheSettingsScreen({super.key});

  @override
  ConsumerState<MirrorCacheSettingsScreen> createState() =>
      _MirrorCacheSettingsScreenState();
}

class _MirrorCacheSettingsScreenState
    extends ConsumerState<MirrorCacheSettingsScreen> {
  bool _loading = true;
  bool _clearing = false;
  MirrorCacheInfo? _info;

  @override
  void initState() {
    super.initState();
    _load();
  }

  MirrorCacheApi get _api => ref.read(mirrorCacheApiProvider);

  Future<void> _load() async {
    final info = await _api.getInfo();
    if (!mounted) return;
    setState(() {
      _info = info;
      _loading = false;
    });
  }

  Future<void> _selectLimit(String id) async {
    if (id == _info?.limitId) return;
    final ok = await _api.setLimit(id);
    if (ok && mounted) await _load();
  }

  Future<void> _clear() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    final freed = await _api.clear();
    if (!mounted) return;
    setState(() => _clearing = false);
    showAppSnackBar(
      context,
      message: freed == null
          ? context.l10n.mirrorCacheClearFailedMessage
          : context.l10n.mirrorCacheClearedMessage(formatBytes(freed)),
      tone: freed == null ? AppBannerTone.error : AppBannerTone.success,
    );
    if (freed != null) await _load();
  }

  String _limitLabel(MirrorCacheLimitOption option) => option.bytes == 0
      ? context.l10n.mirrorCacheLimitAuto
      : formatBytes(option.bytes);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final info = _info;

    return CaptionScaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.mirrorCacheSettingsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                        child: Text(
                          context.l10n.mirrorCacheExplain,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (info == null)
                        InlineBanner(
                          context.l10n.mirrorCacheLoadFailed,
                          tone: AppBannerTone.warning,
                        )
                      else ...[
                        SectionCard(
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.storage_rounded,
                                color: cs.primary,
                              ),
                              title: Text(
                                context.l10n.mirrorCacheInUseTitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Text(
                                context.l10n.mirrorCacheInUseValue(
                                  formatBytes(info.usedBytes),
                                  formatBytes(info.budgetBytes),
                                ),
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            ListTile(
                              enabled: !_clearing && info.usedBytes > 0,
                              leading: _clearing
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      Icons.delete_sweep_outlined,
                                      color: cs.primary,
                                    ),
                              title: Text(
                                context.l10n.mirrorCacheClearTitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                context.l10n.mirrorCacheClearSubtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              onTap: _clear,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SectionHeader(context.l10n.mirrorCacheLimitSection),
                        SectionCard(
                          children: [
                            for (final option in info.limits)
                              ListTile(
                                title: Text(
                                  _limitLabel(option),
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: option.bytes == 0
                                    ? Text(
                                        context.l10n
                                            .mirrorCacheLimitAutoSubtitle,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      )
                                    : null,
                                trailing: option.id == info.limitId
                                    ? Icon(Icons.check_rounded, color: cs.primary)
                                    : null,
                                onTap: () => _selectLimit(option.id),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
