import 'package:path/path.dart' as p;
import 'package:vaultexplorer/data/models/container_format.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

const int kDecoyLocalVolId = -1;
const int kExternalStorageBaseVolId = -100;

MountedContainer buildLocalStorageContainer({
  required String rootPath,
  required String displayName,
  bool readOnly = false,
}) {
  return MountedContainer(
    uri: rootPath,
    displayName: displayName,
    volId: kDecoyLocalVolId,
    rootFiles: const [],
    mountedAt: DateTime.now(),
    totalSpace: 0,
    freeSpace: 0,
    containerFormat: ContainerFormat.localStorage.wire,
    readOnly: readOnly,
  );
}

MountedContainer buildExternalStorageContainer({
  required String rootPath,
  required String displayName,
  required int volId,
}) {
  return MountedContainer(
    uri: rootPath,
    displayName: displayName,
    volId: volId,
    rootFiles: const [],
    mountedAt: DateTime.now(),
    totalSpace: 0,
    freeSpace: 0,
    containerFormat: ContainerFormat.localStorage.wire,
    readOnly: false,
  );
}

/// Any negative volId is local/external phone storage rather than a native vault
extension LocalStorageContainerX on MountedContainer {
  bool get isLocalStorage => volId < 0;
  bool get isPrimaryLocalStorage => volId == kDecoyLocalVolId;
  bool get isExternalStorage => volId <= kExternalStorageBaseVolId;
  bool get isSafStorage => volId < 0 && uri.startsWith('content://');
  bool get isRawLocal => volId < 0 && !uri.startsWith('content://');

  /// What the platform layer is given to open [relativePath] (a path inside
  /// this local storage): the device path for raw storage, or, for a SAF
  /// storage location (a URI, not a joinable path), the tree URI with the
  /// path appended as percent-encoded segments.
  ///
  /// The encoding is what keeps a `#`, `%` or `?` in a name from being read as
  /// URI syntax on the other side. One function for every caller, so an
  /// archive, a book and a cover all resolve the same file.
  String localPathOrUri(String relativePath) {
    if (isSafStorage) {
      final root = Uri.parse(uri);
      final childSegments = relativePath
          .split('/')
          .where((segment) => segment.isNotEmpty);
      return root
          .replace(pathSegments: [...root.pathSegments, ...childSegments])
          .toString();
    }

    // Local Storage paths describe the device filesystem, whose separator is
    // independent of the OS running a Dart test or desktop build.
    final isWindowsPath = RegExp(r'^(?:[A-Za-z]:[\\/]|\\\\)').hasMatch(uri);
    final context = isWindowsPath ? p.windows : p.posix;
    return context.join(uri, relativePath);
  }
}
