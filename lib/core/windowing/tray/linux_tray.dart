import 'dart:io' show pid;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dbus/dbus.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/windowing/tray/tray_models.dart';

const String _kLogTag = 'LinuxTray';

const String _watcherName = 'org.kde.StatusNotifierWatcher';
const String _watcherPath = '/StatusNotifierWatcher';
const String _itemInterface = 'org.kde.StatusNotifierItem';
const String _itemPath = '/StatusNotifierItem';
const String _menuInterface = 'com.canonical.dbusmenu';
const String _menuPath = '/MenuBar';

// The ids of the menu's entries (0 is the menu itself).
const int _showItemId = 1;
const int _separatorItemId = 2;
const int _quitItemId = 3;
const int _newWindowItemId = 4;

/// The app icon as the sizes the tray is given, in the byte order the
/// StatusNotifierItem specification asks for.
const List<int> _kIconSizes = <int>[24, 32, 48, 64];
const String _kIconAsset = 'assets/images/app_icon.png';

/// The tray on Linux: a StatusNotifierItem (the protocol KDE Plasma, XFCE,
/// Cinnamon, and GNOME with the AppIndicator extension all show) with its menu
/// served as `com.canonical.dbusmenu`. All of it is plain D-Bus from Dart, the
/// same way the media controls are (MPRIS), so there is nothing to install and
/// nothing native.
///
/// A tray only counts when something on the session is listening for items:
/// [start] returns false when no StatusNotifierWatcher with a host is there
/// (GNOME without the extension). That matters more than it looks: closing the
/// window would otherwise hide the app behind an icon nobody can see.
class LinuxTray implements TrayPlatform {
  DBusClient? _client;
  _ItemObject? _item;
  _MenuObject? _menu;
  String? _busName;

  @override
  Future<bool> start(
    TrayLabels labels,
    void Function(TrayAction) onAction,
  ) async {
    final DBusClient client = DBusClient.session();
    _client = client;
    try {
      if (!await _hostIsListening(client)) {
        VeLog.w(_kLogTag, 'No system tray is listening on this session');
        await _discard();
        return false;
      }
      final List<_Pixmap> icon = await _loadIcon();
      final _MenuObject menu = _menu = _MenuObject(labels, onAction);
      final _ItemObject item = _item = _ItemObject(labels, icon, onAction);
      await client.registerObject(menu);
      await client.registerObject(item);
      final String busName = 'org.kde.StatusNotifierItem-$pid-1';
      final DBusRequestNameReply reply = await client.requestName(
        busName,
        flags: <DBusRequestNameFlag>{DBusRequestNameFlag.doNotQueue},
      );
      if (reply != DBusRequestNameReply.primaryOwner) {
        throw StateError('Could not own $busName ($reply)');
      }
      _busName = busName;
      await client.callMethod(
        destination: _watcherName,
        path: DBusObjectPath(_watcherPath),
        interface: _watcherName,
        name: 'RegisterStatusNotifierItem',
        values: <DBusValue>[DBusString(busName)],
      );
      return true;
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not put the icon in the tray', error);
      await _discard();
      return false;
    }
  }

  @override
  Future<void> updateLabels(TrayLabels labels) async {
    _menu?.labels = labels;
    _item?.labels = labels;
    try {
      await _menu?.announceLayoutChanged();
      await _item?.announceTitleChanged();
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not announce the new tray words', error);
    }
  }

  @override
  Future<void> stop() => _discard();

  Future<bool> _hostIsListening(DBusClient client) async {
    try {
      final DBusRemoteObject watcher = DBusRemoteObject(
        client,
        name: _watcherName,
        path: DBusObjectPath(_watcherPath),
      );
      final DBusValue registered = await watcher.getProperty(
        _watcherName,
        'IsStatusNotifierHostRegistered',
      );
      return registered.asBoolean();
    } on DBusServiceUnknownException {
      // Nobody owns the watcher's name: no tray on this session.
      return false;
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not ask the tray watcher', error);
      return false;
    }
  }

  Future<void> _discard() async {
    final DBusClient? client = _client;
    final _ItemObject? item = _item;
    final _MenuObject? menu = _menu;
    final String? busName = _busName;
    _client = null;
    _item = null;
    _menu = null;
    _busName = null;
    if (client == null) return;
    try {
      if (busName != null) await client.releaseName(busName);
      if (item != null && item.client != null) {
        await client.unregisterObject(item);
      }
      if (menu != null && menu.client != null) {
        await client.unregisterObject(menu);
      }
      await client.close();
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not close the tray connection', error);
    }
  }
}

/// One size of the icon: ARGB32 pixels in network byte order.
class _Pixmap {
  const _Pixmap(this.size, this.argb);

  final int size;
  final Uint8List argb;

  DBusValue toDBus() => DBusStruct(<DBusValue>[
    DBusInt32(size),
    DBusInt32(size),
    DBusArray.byte(argb),
  ]);
}

Future<List<_Pixmap>> _loadIcon() async {
  final List<_Pixmap> pixmaps = <_Pixmap>[];
  try {
    final data = await rootBundle.load(_kIconAsset);
    final Uint8List bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    for (final int size in _kIconSizes) {
      final ui.Codec codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: size,
        targetHeight: size,
      );
      try {
        final ui.FrameInfo frame = await codec.getNextFrame();
        final byteData = await frame.image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        frame.image.dispose();
        if (byteData == null) continue;
        pixmaps.add(
          _Pixmap(
            size,
            argbFromRgba(
              byteData.buffer.asUint8List(
                byteData.offsetInBytes,
                byteData.lengthInBytes,
              ),
            ),
          ),
        );
      } finally {
        codec.dispose();
      }
    }
  } catch (error) {
    // The tray still works with the themed icon of the app's name.
    VeLog.w(_kLogTag, 'Could not prepare the tray icon', error);
  }
  return pixmaps;
}

/// Turns straight-alpha RGBA pixels (what `dart:ui` gives) into ARGB32 in
/// network byte order (what a StatusNotifierItem pixmap carries: the bytes
/// A, R, G, B of each pixel).
Uint8List argbFromRgba(Uint8List rgba) {
  final Uint8List argb = Uint8List(rgba.length);
  for (int i = 0; i + 3 < rgba.length; i += 4) {
    argb[i] = rgba[i + 3];
    argb[i + 1] = rgba[i];
    argb[i + 2] = rgba[i + 1];
    argb[i + 3] = rgba[i + 2];
  }
  return argb;
}

DBusArray _emptyPixmaps() => DBusArray(DBusSignature('(iiay)'));

/// `/StatusNotifierItem`: the icon.
class _ItemObject extends DBusObject {
  _ItemObject(this.labels, this._icon, this._onAction)
    : super(DBusObjectPath(_itemPath));

  TrayLabels labels;
  final List<_Pixmap> _icon;
  final void Function(TrayAction) _onAction;

  Future<void> announceTitleChanged() async {
    await emitSignal(_itemInterface, 'NewTitle');
    await emitSignal(_itemInterface, 'NewToolTip');
  }

  Map<String, DBusValue> _properties() => <String, DBusValue>{
    'Category': const DBusString('ApplicationStatus'),
    'Id': const DBusString('vaultexplorer'),
    'Title': DBusString(labels.tooltip),
    'Status': const DBusString('Active'),
    'WindowId': const DBusUint32(0),
    // With no pixmap (the asset could not be read) the host looks the app's
    // name up in the icon theme.
    'IconName': DBusString(_icon.isEmpty ? 'vaultexplorer' : ''),
    'IconPixmap': _icon.isEmpty
        ? _emptyPixmaps()
        : DBusArray(
            DBusSignature('(iiay)'),
            _icon.map((_Pixmap pixmap) => pixmap.toDBus()),
          ),
    'OverlayIconName': const DBusString(''),
    'OverlayIconPixmap': _emptyPixmaps(),
    'AttentionIconName': const DBusString(''),
    'AttentionIconPixmap': _emptyPixmaps(),
    'AttentionMovieName': const DBusString(''),
    'ToolTip': DBusStruct(<DBusValue>[
      const DBusString(''),
      _emptyPixmaps(),
      DBusString(labels.tooltip),
      const DBusString(''),
    ]),
    // The host shows the menu below on its own (right click); a left click
    // calls Activate.
    'ItemIsMenu': const DBusBoolean(false),
    'Menu': DBusObjectPath(_menuPath),
  };

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    if (interface != _itemInterface) {
      return DBusMethodErrorResponse.unknownProperty();
    }
    final DBusValue? value = _properties()[name];
    if (value == null) return DBusMethodErrorResponse.unknownProperty();
    return DBusGetPropertyResponse(value);
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async =>
      DBusGetAllPropertiesResponse(
        interface == _itemInterface
            ? _properties()
            : const <String, DBusValue>{},
      );

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall methodCall) async {
    if (methodCall.interface == _itemInterface) {
      switch (methodCall.name) {
        case 'Activate':
          _onAction(TrayAction.show);
          return DBusMethodSuccessResponse();
        case 'SecondaryActivate':
        case 'ContextMenu':
        case 'Scroll':
          return DBusMethodSuccessResponse();
      }
    }
    return DBusMethodErrorResponse.unknownMethod();
  }
}

/// `/MenuBar`: the menu, as `com.canonical.dbusmenu`. Three entries and a
/// separator, so the layout is the same node every time.
class _MenuObject extends DBusObject {
  _MenuObject(this.labels, this._onAction) : super(DBusObjectPath(_menuPath));

  TrayLabels labels;
  final void Function(TrayAction) _onAction;
  int _revision = 1;

  Future<void> announceLayoutChanged() async {
    _revision++;
    await emitSignal(_menuInterface, 'LayoutUpdated', <DBusValue>[
      DBusUint32(_revision),
      const DBusInt32(0),
    ]);
  }

  Map<String, DBusValue>? _propertiesOfItem(int id) => switch (id) {
    0 => <String, DBusValue>{'children-display': const DBusString('submenu')},
    _showItemId => <String, DBusValue>{
      'label': DBusString(labels.show),
      'enabled': const DBusBoolean(true),
      'visible': const DBusBoolean(true),
    },
    _newWindowItemId => <String, DBusValue>{
      'label': DBusString(labels.newWindow),
      'enabled': const DBusBoolean(true),
      'visible': const DBusBoolean(true),
    },
    _separatorItemId => <String, DBusValue>{
      'type': const DBusString('separator'),
      'visible': const DBusBoolean(true),
    },
    _quitItemId => <String, DBusValue>{
      'label': DBusString(labels.quit),
      'enabled': const DBusBoolean(true),
      'visible': const DBusBoolean(true),
    },
    _ => null,
  };

  static const List<int> _childIds = <int>[
    _showItemId,
    _newWindowItemId,
    _separatorItemId,
    _quitItemId,
  ];

  DBusStruct _node(int id, {required bool withChildren}) {
    final List<DBusValue> children = <DBusValue>[
      if (withChildren && id == 0)
        for (final int childId in _childIds)
          _node(childId, withChildren: false),
    ];
    return DBusStruct(<DBusValue>[
      DBusInt32(id),
      DBusDict.stringVariant(_propertiesOfItem(id) ?? const {}),
      DBusArray.variant(children),
    ]);
  }

  Map<String, DBusValue> get _menuProperties => <String, DBusValue>{
    'Version': const DBusUint32(3),
    'TextDirection': const DBusString('ltr'),
    'Status': const DBusString('normal'),
    'IconThemePath': DBusArray.string(const <String>[]),
  };

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    final DBusValue? value = interface == _menuInterface
        ? _menuProperties[name]
        : null;
    if (value == null) return DBusMethodErrorResponse.unknownProperty();
    return DBusGetPropertyResponse(value);
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async =>
      DBusGetAllPropertiesResponse(
        interface == _menuInterface
            ? _menuProperties
            : const <String, DBusValue>{},
      );

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall methodCall) async {
    if (methodCall.interface != _menuInterface) {
      return DBusMethodErrorResponse.unknownMethod();
    }
    final List<DBusValue> values = methodCall.values;
    switch (methodCall.name) {
      case 'GetLayout':
        {
          // (parentId, recursionDepth, propertyNames) -> (revision, layout)
          final int parentId = values.isNotEmpty ? values[0].asInt32() : 0;
          if (_propertiesOfItem(parentId) == null) {
            return DBusMethodErrorResponse.invalidArgs(
              'No menu item $parentId',
            );
          }
          return DBusMethodSuccessResponse(<DBusValue>[
            DBusUint32(_revision),
            _node(parentId, withChildren: true),
          ]);
        }
      case 'GetGroupProperties':
        {
          // (ids, propertyNames) -> [(id, properties)]
          final List<int> asked = values.isNotEmpty
              ? values[0].asInt32Array().toList()
              : const <int>[];
          final List<int> ids = asked.isEmpty ? <int>[0, ..._childIds] : asked;
          return DBusMethodSuccessResponse(<DBusValue>[
            DBusArray(DBusSignature('(ia{sv})'), <DBusValue>[
              for (final int id in ids)
                if (_propertiesOfItem(id) != null)
                  DBusStruct(<DBusValue>[
                    DBusInt32(id),
                    DBusDict.stringVariant(_propertiesOfItem(id)!),
                  ]),
            ]),
          ]);
        }
      case 'GetProperty':
        {
          // (id, name) -> value
          final int id = values.isNotEmpty ? values[0].asInt32() : -1;
          final String name = values.length > 1 ? values[1].asString() : '';
          final DBusValue? value = _propertiesOfItem(id)?[name];
          if (value == null) {
            return DBusMethodErrorResponse.invalidArgs('No property $name');
          }
          return DBusMethodSuccessResponse(<DBusValue>[DBusVariant(value)]);
        }
      case 'Event':
        {
          // (id, eventId, data, timestamp)
          final int id = values.isNotEmpty ? values[0].asInt32() : -1;
          final String event = values.length > 1 ? values[1].asString() : '';
          _handleEvent(id, event);
          return DBusMethodSuccessResponse();
        }
      case 'EventGroup':
        {
          // [(id, eventId, data, timestamp)] -> ids that were not found
          if (values.isNotEmpty) {
            for (final DBusValue entry in values[0].asArray()) {
              final List<DBusValue> parts = entry.asStruct().toList();
              if (parts.length >= 2) {
                _handleEvent(parts[0].asInt32(), parts[1].asString());
              }
            }
          }
          return DBusMethodSuccessResponse(<DBusValue>[
            DBusArray.int32(const <int>[]),
          ]);
        }
      case 'AboutToShow':
        // The menu never changes while it is open.
        return DBusMethodSuccessResponse(<DBusValue>[const DBusBoolean(false)]);
      case 'AboutToShowGroup':
        return DBusMethodSuccessResponse(<DBusValue>[
          DBusArray.int32(const <int>[]),
          DBusArray.int32(const <int>[]),
        ]);
    }
    return DBusMethodErrorResponse.unknownMethod();
  }

  void _handleEvent(int id, String event) {
    if (event != 'clicked') return;
    switch (id) {
      case _showItemId:
        _onAction(TrayAction.show);
      case _newWindowItemId:
        _onAction(TrayAction.newWindow);
      case _quitItemId:
        _onAction(TrayAction.quit);
    }
  }
}
