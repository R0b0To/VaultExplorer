// The engine bindings live in packages/ve_engine so that the command-line tool
// (packages/ve_cli) can use them without pulling in Flutter. App code keeps
// importing this path.
export 'package:ve_engine/ve_native.dart';
