/// Glob patterns for batch import and export: a port of the Android automation's GlobMatcher.kt, so a pattern
/// selects the same files on every platform. Change the two together (tool/check_glob.dart mirrors its tests).
///
///  * `*` any run of characters within one folder level, `**` across levels, `?` one character;
///  * `[abc]`, `[a-z]`, `[!abc]`, `[^abc]` character classes, `{jpg,png}` alternatives;
///  * a top-level comma separates whole patterns (`Android,Download`).
library;

class GlobPattern {
  GlobPattern._(this.rawPattern, this._regex, [this._alternatives = const []]);

  /// Compiles [pattern]; a null or blank one matches everything. Throws [FormatException] for a bad class.
  factory GlobPattern.compile(String? pattern, {bool caseSensitive = false}) {
    final matchAll = GlobPattern._('', RegExp(r'^.*$', dotAll: true));
    if (pattern == null || pattern.trim().isEmpty) return matchAll;
    final clean = _trimSlashes(pattern.trim().replaceAll('\\', '/'));
    if (clean.isEmpty) return matchAll;

    final parts = _splitTopLevel(clean);
    if (parts.length > 1) {
      return GlobPattern._(pattern, matchAll._regex,
          [for (final part in parts) GlobPattern.compile(part, caseSensitive: caseSensitive)]);
    }

    final out = StringBuffer('^');
    var i = 0;
    while (i < clean.length) {
      final c = clean[i];
      switch (c) {
        case '*':
          if (i + 1 < clean.length && clean[i + 1] == '*') {
            if (i + 2 < clean.length && clean[i + 2] == '/') {
              out.write('(?:.*/)?');
              i += 3;
            } else {
              out.write('.*');
              i += 2;
            }
            continue;
          }
          out.write('[^/]*');
        case '?':
          out.write('[^/]');
        case '[':
          final close = clean.indexOf(']', i + 1);
          if (close > i + 1) {
            final inner = clean.substring(i + 1, close);
            if (inner.startsWith('!') || inner.startsWith('^')) {
              out.write('[^${inner.substring(1)}]');
            } else {
              out.write('[$inner]');
            }
            i = close + 1;
            continue;
          }
          out.write(r'\[');
        case '{':
          final close = clean.indexOf('}', i + 1);
          if (close > i + 1) {
            final choices = clean.substring(i + 1, close).split(',').map((s) => RegExp.escape(s.trim()));
            out.write('(?:${choices.join('|')})');
            i = close + 1;
            continue;
          }
          out.write(r'\{');
        case '.' || '(' || ')' || '+' || '|' || '^' || r'$' || '@' || '%':
          out.write('\\$c');
        default:
          out.write(c);
      }
      i++;
    }
    out.write(r'$');
    return GlobPattern._(pattern, RegExp(out.toString(), caseSensitive: caseSensitive));
  }

  final String rawPattern;
  final RegExp _regex;
  final List<GlobPattern> _alternatives;

  static String _normalize(String path) => _trimSlashes(path.trim().replaceAll('\\', '/'));

  static String _trimSlashes(String s) {
    var start = 0, end = s.length;
    while (start < end && s[start] == '/') {
      start++;
    }
    while (end > start && s[end - 1] == '/') {
      end--;
    }
    return s.substring(start, end);
  }

  bool _full(String s) {
    final match = _regex.firstMatch(s);
    return match != null && match.start == 0 && match.end == s.length;
  }

  bool matches(String relativePath) {
    final normalized = _normalize(relativePath);
    if (_alternatives.isNotEmpty) return _alternatives.any((a) => a.matches(normalized));
    return _full(normalized);
  }

  /// Exclusion matching: a matching folder excludes everything below it. A pattern without `/` matches any path
  /// segment; one with `/` matches from the selected folder's root.
  bool matchesPathOrAncestor(String relativePath) {
    final normalized = _normalize(relativePath);
    if (normalized.isEmpty) return false;
    if (_alternatives.isNotEmpty) return _alternatives.any((a) => a.matchesPathOrAncestor(normalized));
    if (!_normalize(rawPattern).contains('/')) return normalized.split('/').any(_full);
    if (_full(normalized)) return true;
    var separator = normalized.lastIndexOf('/');
    while (separator > 0) {
      if (_full(normalized.substring(0, separator))) return true;
      separator = normalized.lastIndexOf('/', separator - 1);
    }
    return false;
  }

  /// Splits comma-separated patterns without splitting inside `{}` or `[]`.
  static List<String> _splitTopLevel(String pattern) {
    final result = <String>[];
    var braces = 0, brackets = 0, start = 0;
    void add(int end) {
      final part = pattern.substring(start, end).trim();
      if (part.isNotEmpty) result.add(part);
    }

    for (var i = 0; i < pattern.length; i++) {
      switch (pattern[i]) {
        case '{':
          braces++;
        case '}':
          if (braces > 0) braces--;
        case '[':
          brackets++;
        case ']':
          if (brackets > 0) brackets--;
        case ',':
          if (braces == 0 && brackets == 0) {
            add(i);
            start = i + 1;
          }
      }
    }
    add(pattern.length);
    return result;
  }
}
