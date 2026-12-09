import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart'
    show logSwallowed;
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

/// One size the SAF mirror's read cache can be limited to. [id] is what native
/// stores; [bytes] is 0 for the automatic option, which adapts to free space.
typedef MirrorCacheLimitOption = ({String id, int bytes});

/// What the storage-cache settings screen shows: the chosen [limitId], how
/// much cache is held across the unlocked vaults ([usedBytes]) out of what the
/// limit and the free space allow right now ([budgetBytes]), and the sizes on
/// offer ([limits], in the order to show them).
typedef MirrorCacheInfo = ({
  String limitId,
  int usedBytes,
  int budgetBytes,
  List<MirrorCacheLimitOption> limits,
});

/// Reads native's `getMirrorCacheInfo` reply. Null when it is missing or has
/// no usable size options, so the screen can say the info is unavailable
/// instead of showing an empty list.
MirrorCacheInfo? parseMirrorCacheInfo(Map<String, Object?>? raw) {
  if (raw == null) return null;
  final limitId = raw['limit'];
  final rawLimits = raw['limits'];
  if (limitId is! String || rawLimits is! List) return null;

  final limits = <MirrorCacheLimitOption>[];
  for (final entry in rawLimits) {
    if (entry is! Map) continue;
    final id = entry['id'];
    final bytes = entry['bytes'];
    if (id is! String || bytes is! num) continue;
    limits.add((id: id, bytes: bytes.toInt()));
  }
  if (limits.isEmpty) return null;

  return (
    limitId: limitId,
    usedBytes: (raw['usedBytes'] as num?)?.toInt() ?? 0,
    budgetBytes: (raw['budgetBytes'] as num?)?.toInt() ?? 0,
    limits: limits,
  );
}

/// The SAF mirror's read cache, from the settings screen: how much it holds,
/// the size limit, and clearing it (see MirrorCacheHandlers.kt). Android only;
/// every failure degrades to "unavailable" rather than throwing, since this is
/// a convenience screen and must never get in the way of the vaults.
class MirrorCacheApi {
  final MethodChannel _channel;
  const MirrorCacheApi(this._channel);

  /// Null when there is no cache to describe (other platforms, older native
  /// builds) or the call failed.
  Future<MirrorCacheInfo?> getInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        ChannelMethods.getMirrorCacheInfo,
      );
      return parseMirrorCacheInfo(raw);
    } catch (e) {
      logSwallowed('getMirrorCacheInfo', e);
      return null;
    }
  }

  Future<bool> setLimit(String limitId) async {
    try {
      await _channel.invokeMethod<void>(ChannelMethods.setMirrorCacheLimit, {
        'limit': limitId,
      });
      return true;
    } catch (e) {
      logSwallowed('setMirrorCacheLimit', e);
      return false;
    }
  }

  /// The bytes released, or null if clearing failed.
  Future<int?> clear() async {
    try {
      final freed = await _channel.invokeMethod<int>(
        ChannelMethods.clearMirrorCache,
      );
      return freed ?? 0;
    } catch (e) {
      logSwallowed('clearMirrorCache', e);
      return null;
    }
  }
}

final mirrorCacheApiProvider = Provider<MirrorCacheApi>(
  (ref) => MirrorCacheApi(ref.watch(vaultEngineChannelProvider)),
);
