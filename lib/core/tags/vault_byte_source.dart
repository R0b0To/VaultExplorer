import 'dart:typed_data';

import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/tags/byte_source.dart';

/// Feeds the tag reader byte ranges of one vault file through the engine.
class VaultChunkByteSource implements ByteSource {
  final VaultFileIoApi _fileIo;
  final MountedContainer _container;
  final String _path;
  final int _size;

  VaultChunkByteSource(this._fileIo, this._container, this._path, this._size);

  @override
  int get length => _size;

  @override
  Future<Uint8List?> read(int offset, int count) =>
      _fileIo.readFileChunk(_container, _path, offset, count);
}
