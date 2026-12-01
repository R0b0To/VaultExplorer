import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/external_storage_location.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';

class ExternalStorageRepository {
  /// [records] is the private, encrypted, non-roaming file the desktop apps keep the list in; without it the list
  /// is the plain `external_storages.json` in the app documents folder (Android, where that folder is app-private).
  ExternalStorageRepository({PrivateRecordFile? records}) : _records = records;

  static const _kLogTag = 'ExternalStorageRepository';

  final PrivateRecordFile? _records;

  /// The saved list exists but could not be opened (the OS key store did not answer). Saving is refused until a
  /// load succeeds, so an empty list is never written over the real one.
  bool _locked = false;

  static Future<File> get _dataFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/external_storages.json');
  }

  Future<List<ExternalStorageLocation>> loadAll() async {
    try {
      final String? text;
      final records = _records;
      if (records != null) {
        text = await records.read();
      } else {
        final file = await _dataFile;
        text = await file.exists() ? await file.readAsString() : null;
      }
      _locked = false;
      if (text == null) return const [];
      final raw = jsonDecode(text) as List<dynamic>;
      return raw
          .map((e) => ExternalStorageLocation.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PrivateRecordUnavailable catch (e) {
      _locked = true;
      VeLog.w(_kLogTag, 'Saved external storages are not readable right now', e);
      return const [];
    } catch (e) {
      VeLog.w(_kLogTag, 'Failed to load external storages', e);
      return const [];
    }
  }

  Future<void> saveAll(List<ExternalStorageLocation> list) async {
    final records = _records;
    // Session-only mode: nothing that identifies a storage location reaches the disk.
    if (records != null && SessionOnlyMode.enabled) return;
    if (_locked) {
      VeLog.w(_kLogTag, 'Not saving external storages: the saved list could not be opened');
      return;
    }
    try {
      final text = jsonEncode(list.map((e) => e.toJson()).toList());
      if (records != null) {
        await records.write(text);
      } else {
        final file = await _dataFile;
        await file.writeAsString(text);
      }
    } on PrivateRecordUnavailable catch (e) {
      _locked = true;
      VeLog.w(_kLogTag, 'Saved external storages are not writable right now', e);
    } catch (e) {
      VeLog.w(_kLogTag, 'Failed to save external storages', e);
    }
  }
}
