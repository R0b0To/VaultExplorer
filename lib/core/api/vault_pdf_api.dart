import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

typedef OpenPdfResult = ({int handle, int pageCount});

typedef PdfPageSize = ({int width, int height});

/// A page's characters (one code point each) and, when asked for, four numbers per character saying where it is on the
/// page: left, top, right, bottom as fractions of the page.
typedef PdfPageTextData = ({Int32List chars, Float32List? boxes});

/// A link on a page: a box as fractions of the page, and either the page index it goes to or an address.
typedef PdfPageLink = ({
  double left,
  double top,
  double right,
  double bottom,
  int? page,
  String? uri,
});

typedef JetpackPdfSession = ({String contentUri, String? token});

class VaultPdfApi {
  final MethodChannel _channel;
  const VaultPdfApi(this._channel);

  /// [password] is for an encrypted document; only the desktop renderer takes one.
  Future<OpenPdfResult> openPdf(
    MountedContainer container,
    String fileName, {
    String? password,
  }) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.openPdf,
      {'filePath': container.uri, 'fileName': fileName, 'password': ?password},
    );
    if (result == null) {
      throw StateError('openPdf returned no result');
    }
    return (
      handle: result['handle'] as int,
      pageCount: result['pageCount'] as int,
    );
  }

  Future<OpenPdfResult> openLocalPdf(String uri, {String? password}) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.openPdf,
      {'localUri': uri, 'password': ?password},
    );
    if (result == null) {
      throw StateError('openPdf (local) returned no result');
    }
    return (
      handle: result['handle'] as int,
      pageCount: result['pageCount'] as int,
    );
  }

  Future<PdfPageSize> getPdfPageSize(int handle, int pageIndex) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.getPdfPageSize,
      {'handle': handle, 'pageIndex': pageIndex},
    );
    if (result == null) {
      throw StateError('getPdfPageSize returned no result');
    }
    return (width: result['width'] as int, height: result['height'] as int);
  }

  Future<Uint8List> renderPdfPage(
    int handle,
    int pageIndex,
    int width,
    int height, {
    bool forPrint = false,
    bool turned = false,
  }) async {
    final result = await _channel.invokeMethod<Uint8List>(
      ChannelMethods.renderPdfPage,
      {
        'handle': handle,
        'pageIndex': pageIndex,
        'width': width,
        'height': height,
        if (forPrint) 'forPrint': true,
        if (turned) 'turned': true,
      },
    );
    if (result == null) {
      throw StateError('renderPdfPage returned no result');
    }
    return result;
  }

  /// Desktop only.
  Future<PdfPageTextData> getPdfPageText(int handle, int pageIndex, {required bool boxes}) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.getPdfPageText,
      {'handle': handle, 'pageIndex': pageIndex, 'boxes': boxes},
    );
    if (result == null) {
      throw StateError('getPdfPageText returned no result');
    }
    return (chars: result['chars'] as Int32List, boxes: result['boxes'] as Float32List?);
  }

  /// Desktop only.
  Future<List<PdfPageLink>> getPdfPageLinks(int handle, int pageIndex) async {
    final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
      ChannelMethods.getPdfPageLinks,
      {'handle': handle, 'pageIndex': pageIndex},
    );
    return [
      for (final link in result ?? const <Map<Object?, Object?>>[])
        (
          left: (link['left'] as num).toDouble(),
          top: (link['top'] as num).toDouble(),
          right: (link['right'] as num).toDouble(),
          bottom: (link['bottom'] as num).toDouble(),
          page: link['page'] as int?,
          uri: link['uri'] as String?,
        ),
    ];
  }

  Future<void> closePdf(int handle) async {
    await _channel.invokeMethod(ChannelMethods.closePdf, {'handle': handle});
  }

  /// Page 1 as a JPEG whose long edge is at most [targetSize]. Only where
  /// [isJetpackPdfViewerSupported]: it renders in the same sandbox as that
  /// viewer. Elsewhere use [openPdf] and [renderPdfPage].
  ///
  /// Pass [localUri], or [container] and [fileName] for a vault file.
  Future<Uint8List> renderPdfThumbnail({
    MountedContainer? container,
    String? fileName,
    String? localUri,
    required int targetSize,
    required int quality,
  }) async {
    final result = await _channel
        .invokeMethod<Uint8List>(ChannelMethods.renderPdfThumbnail, {
          'filePath': ?container?.uri,
          'fileName': ?fileName,
          'localUri': ?localUri,
          'targetSize': targetSize,
          'quality': quality,
        });
    if (result == null) {
      throw StateError('renderPdfThumbnail returned no result');
    }
    return result;
  }

  Future<bool> isJetpackPdfViewerSupported() async {
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.isJetpackPdfViewerSupported,
    );
    return result ?? false;
  }

  Future<JetpackPdfSession> registerVaultJetpackPdfSession(
    MountedContainer container,
    String fileName,
  ) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.registerJetpackPdfSession,
      {'filePath': container.uri, 'fileName': fileName},
    );
    if (result == null) {
      throw StateError('registerJetpackPdfSession returned no result');
    }
    return (
      contentUri: result['contentUri'] as String,
      token: result['token'] as String?,
    );
  }

  Future<JetpackPdfSession> registerLocalJetpackPdfSession(String uri) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.registerJetpackPdfSession,
      {'localUri': uri},
    );
    if (result == null) {
      throw StateError('registerJetpackPdfSession (local) returned no result');
    }
    return (contentUri: result['contentUri'] as String, token: null);
  }

  Future<void> revokeJetpackPdfSession(String? token) async {
    if (token == null) return;
    await _channel.invokeMethod(ChannelMethods.revokeJetpackPdfSession, {
      'token': token,
    });
  }

  Future<bool> printPdf({
  MountedContainer? container,
  String? fileName,
  String? localUri,
}) async {
  try {
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.printPdf,
      {
        if (container != null) 'filePath': container.uri,
        'fileName': ?fileName,
        'localUri': ?localUri,
      },
    );
    return result ?? false;
  } catch (e) {
    return false;
  }
}
}
