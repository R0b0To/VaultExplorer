
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';

/// Why reading a QR code out of a picture did or did not work.
enum QrImageStatus {
  /// [QrImageResult.text] is the code's text.
  ok,

  /// The picture was read, and there is no QR code in it.
  noCode,

  /// Not a JPEG, PNG or WebP, or an engine built without QR support.
  unsupported,

  /// The picture is too big to decode.
  tooLarge,

  /// Missing, unreadable or corrupt.
  failed,
}

class QrImageResult {
  const QrImageResult(this.status, [this.text]);

  final QrImageStatus status;

  /// The code's text. It can be a secret (a TOTP seed): use it, do not keep it.
  final String? text;
}

/// Reads QR codes out of pictures on the desktop (the engine decodes with the same scaled decoders as its
/// thumbnails, then ZXing). Android scans live through the camera instead and never calls this.
class VaultQrApi {
  final MethodChannel _channel;
  const VaultQrApi(this._channel);

  /// Whether this engine can read a QR code from a picture at all.
  Future<bool> isImageImportAvailable() async {
    try {
      return await _channel.invokeMethod<bool>(ChannelMethods.isQrImageImportAvailable) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// The modules of a QR code holding [text] (ASCII): side × side bytes, 1 for
  /// dark, without the quiet zone. Null if it can't be drawn.
  Future<Uint8List?> encode(String text) async {
    try {
      return await _channel.invokeMethod<Uint8List>(
        ChannelMethods.encodeQrCode,
        {'text': utf8.encode(text)},
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Reads the first QR code of the picture file at [path] (a file on this machine).
  Future<QrImageResult> decodeFile(String path) => _decode({'path': path});

  /// Reads the first QR code of a picture held in memory (JPEG, PNG or WebP bytes: the clipboard).
  Future<QrImageResult> decodeBytes(Uint8List bytes) => _decode({'bytes': bytes});

  Future<QrImageResult> _decode(Map<String, Object?> args) async {
    final Map<String, dynamic>? raw;
    try {
      raw = await _channel.invokeMapMethod<String, dynamic>(ChannelMethods.decodeQrImage, args);
    } on MissingPluginException {
      return const QrImageResult(QrImageStatus.unsupported);
    }
    if (raw == null) return const QrImageResult(QrImageStatus.failed);
    final status = switch (raw['status']) {
      'ok' => QrImageStatus.ok,
      'noCode' => QrImageStatus.noCode,
      'unsupported' => QrImageStatus.unsupported,
      'tooLarge' => QrImageStatus.tooLarge,
      _ => QrImageStatus.failed,
    };
    final text = raw['text'] as String?;
    return status == QrImageStatus.ok && text != null && text.isNotEmpty
        ? QrImageResult(status, text)
        : QrImageResult(status == QrImageStatus.ok ? QrImageStatus.failed : status);
  }
}
