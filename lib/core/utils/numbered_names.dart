/// [name], then "name (1)", "name (2)" and so on, for saving an output without
/// replacing an existing file. The number goes before the last extension
/// ("backup (1).kdbx"). [appended] is an extension the writer added, such as
/// ".age": it stays last, so "a.txt.age" becomes "a (1).txt.age" and decrypting
/// that still gives a name with its own extension.
Iterable<String> numberedNames(String name, {String appended = ''}) sync* {
  yield name;
  final base = name.substring(0, name.length - appended.length);
  final dot = base.lastIndexOf('.');
  final stem = dot > 0 ? base.substring(0, dot) : base;
  final ext = dot > 0 ? base.substring(dot) : '';
  for (var i = 1; i < 10000; i++) {
    yield '$stem ($i)$ext$appended';
  }
}
