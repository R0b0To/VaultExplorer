/// The client's connection to the agent, starting one when needed.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:ve_engine/ve_native.dart';

import 'protocol.dart';
import 'transport.dart';

class AgentClient {
  AgentClient._(this._channel);

  final MessageChannel _channel;
  int _nextId = 1;

  /// The running agent, or null when there is none.
  static Future<AgentClient?> connect(Endpoint endpoint) async {
    endpoint.prepare();
    final socket = await endpoint.connect();
    if (socket == null) return null;
    final channel = MessageChannel(socket, maxLineBytes: 256 << 20);
    try {
      await authenticateAgent(channel, endpoint).timeout(const Duration(seconds: 5));
      return AgentClient._(channel);
    } on TimeoutException {
      await channel.close();
      throw ApiError(ResultCode.error, 'The agent does not answer');
    } on ApiError {
      await channel.close();
      rethrow;
    }
  }

  /// The running agent, started first if there is none.
  static Future<AgentClient> connectOrStart(Endpoint endpoint) async {
    ApiError? problem;
    var started = DateTime(0);
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(deadline)) {
      try {
        final client = await connect(endpoint);
        if (client != null) return client;
      } on ApiError catch (error) {
        problem = error; // an agent that is starting up or shutting down; try again
      }
      // Again now and then: the one just started may have met an old one on its way out.
      if (DateTime.now().difference(started) > const Duration(seconds: 2)) {
        started = DateTime.now();
        await _start(endpoint);
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    throw problem ?? ApiError(ResultCode.error, 'The agent did not start. "vaultexplorer-cli agent run" shows why.');
  }

  static Future<void> _start(Endpoint endpoint) async {
    final script = Platform.script.toFilePath();
    // Under `dart run` the program is a script the VM has to be given again.
    final viaVm = const ['.dart', '.dill', '.snapshot'].any(script.endsWith);
    final enginePath = VeNative.resolveExistingLibraryPath();
    await Process.start(
      Platform.resolvedExecutable,
      [if (viaVm) script, 'agent', 'run'],
      mode: ProcessStartMode.detached,
      // Not the caller's directory: the agent must not keep a drive busy.
      workingDirectory: endpoint.directory,
      environment: {
        'VE_CLI_RUNTIME_DIR': endpoint.directory,
        if (enginePath != null) 'VE_ENGINE_LIBRARY': p.absolute(enginePath),
      },
    );
  }

  /// Sends one command and waits for its reply; progress events go to [onEvent].
  Future<Map<String, Object?>> request(
    String command, [
    Map<String, Object?> args = const {},
    void Function(Map<String, Object?> event)? onEvent,
  ]) async {
    final id = _nextId++;
    _channel.send({'id': id, 'command': command, 'args': args});
    while (true) {
      final message = await _channel.next();
      if (message == null) throw ApiError(ResultCode.error, 'The agent went away');
      if (message.containsKey('event')) {
        onEvent?.call(message);
      } else {
        return message..remove('id');
      }
    }
  }

  /// Streams a file with `READ_FILE` `raw: true`, calling [onChunk] for each binary slice and returning
  /// the final JSON reply (or the immediate error reply if streaming could not start).
  Future<Map<String, Object?>> readFileRaw(
    Map<String, Object?> args,
    Future<void> Function(Uint8List chunk) onChunk,
  ) async {
    final id = _nextId++;
    _channel.expectRawAfterNextLine();
    _channel.send({'id': id, 'command': Commands.readFile, 'args': {...args, 'raw': true}});
    final header = await _channel.next();
    if (header == null) throw ApiError(ResultCode.error, 'The agent went away');
    if (header['raw'] != true) return header..remove('id');
    await _channel.readRawStream(onChunk);
    final trailing = await _channel.next();
    if (trailing == null) throw ApiError(ResultCode.error, 'The agent went away');
    return trailing..remove('id');
  }

  /// Streams [input] into the vault via `WRITE_FILE` `raw: true`, returning the final JSON reply
  /// (or an immediate error/skip reply if uploading was declined).
  Future<Map<String, Object?>> writeFileRaw(
    Map<String, Object?> args,
    Stream<List<int>> input,
  ) async {
    final id = _nextId++;
    _channel.send({'id': id, 'command': Commands.writeFile, 'args': {...args, 'raw': true}});
    final header = await _channel.next();
    if (header == null) throw ApiError(ResultCode.error, 'The agent went away');
    if (header['raw_upload'] != true) return header..remove('id');
    await for (final chunk in input) {
      var offset = 0;
      while (offset < chunk.length) {
        final end = offset + maxReadLength < chunk.length ? offset + maxReadLength : chunk.length;
        final slice = chunk is Uint8List
            ? Uint8List.sublistView(chunk, offset, end)
            : Uint8List.fromList(chunk.sublist(offset, end));
        await _channel.sendRawChunk(slice);
        offset = end;
      }
    }
    await _channel.sendRawEnd();
    final trailing = await _channel.next();
    if (trailing == null) throw ApiError(ResultCode.error, 'The agent went away');
    return trailing..remove('id');
  }

  Future<void> close() => _channel.close();
}
