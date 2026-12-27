import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vaultexplorer/core/api/vault_pdf_api.dart';
import 'package:vaultexplorer/core/widgets/pdf_page_text.dart';

typedef PdfMatch = ({int page, int start, int end});

/// The text side of the desktop PDF viewer for one open document: what is read from the renderer, what is selected and
/// what was searched for. Holds document text, so it lives no longer than the viewer.
class PdfDesktopTextController extends ChangeNotifier {
  PdfDesktopTextController({
    required this._api,
    required this.handle,
    required this.pageCount,
    this.onError,
  });

  /// The end of a page, whatever its length.
  static const int endOfPage = 0x7FFFFFFF;
  static const int maxMatches = 5000;

  // Pages kept with their character boxes (those looked at lately), and without (those searched or copied).
  static const int _maxPlaced = 96;
  static const int _maxPlain = 1500;

  final VaultPdfApi _api;
  final int handle;
  final int pageCount;
  final void Function(Object error)? onError;

  final Map<int, PdfPageText> _placed = {};
  final Map<int, PdfPageText> _plain = {};
  final Map<int, Future<PdfPageText>> _loading = {};
  final Map<int, List<PdfPageLink>> _links = {};
  final Set<int> _loadingLinks = {};
  bool _disposed = false;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  // ── pages ─────────────────────────────────────────────────────────────────

  /// The page's text with its boxes, if it has been read.
  PdfPageText? placed(int page) => _placed[page];

  List<PdfPageLink> linksOn(int page) => _links[page] ?? const [];

  /// Reads what pointing at and highlighting [page] needs, for a page that is on screen.
  void ensure(int page) {
    unawaited(loadPlaced(page));
    unawaited(_loadLinks(page));
  }

  Future<PdfPageText> loadPlaced(int page) {
    final known = _placed.remove(page);
    if (known != null) {
      _placed[page] = known; // now the newest
      return Future.value(known);
    }
    return _loading[page] ??= _read(page);
  }

  Future<PdfPageText> _read(int page) async {
    PdfPageText text;
    try {
      final data = await _api.getPdfPageText(handle, page, boxes: true);
      text = PdfPageText(data.chars, data.boxes);
    } catch (e) {
      if (!_disposed) onError?.call(e);
      text = PdfPageText.empty();
    }
    unawaited(_loading.remove(page));
    if (!_disposed) {
      _placed[page] = text;
      if (_placed.length > _maxPlaced) _placed.remove(_placed.keys.first);
      _changed();
    }
    return text;
  }

  Future<void> _loadLinks(int page) async {
    if (_links.containsKey(page) || !_loadingLinks.add(page)) return;
    try {
      final links = await _api.getPdfPageLinks(handle, page);
      if (!_disposed) _links[page] = links;
    } catch (e) {
      if (!_disposed) onError?.call(e);
    } finally {
      _loadingLinks.remove(page);
    }
  }

  /// The page's text for searching and copying, which needs no boxes.
  Future<PdfPageText> _textOf(int page) async {
    final known = _placed[page] ?? _plain[page];
    if (known != null) return known;
    try {
      final data = await _api.getPdfPageText(handle, page, boxes: false);
      final text = PdfPageText(data.chars);
      if (!_disposed) {
        _plain[page] = text;
        if (_plain.length > _maxPlain) _plain.remove(_plain.keys.first);
      }
      return text;
    } catch (e) {
      if (!_disposed) onError?.call(e);
      return PdfPageText.empty();
    }
  }

  // ── selection ─────────────────────────────────────────────────────────────

  PdfTextPosition? _anchor;
  PdfTextPosition? _focus;

  /// Where the selection started, which Shift+click extends from.
  PdfTextPosition? get anchor => _anchor;

  bool get hasSelection =>
      _anchor != null && _focus != null && _anchor != _focus;

  (PdfTextPosition, PdfTextPosition)? get _ordered {
    if (!hasSelection) return null;
    final a = _anchor!;
    final b = _focus!;
    return a.compareTo(b) <= 0 ? (a, b) : (b, a);
  }

  void select(PdfTextPosition anchor, PdfTextPosition focus) {
    if (anchor == _anchor && focus == _focus) return;
    _anchor = anchor;
    _focus = focus;
    _changed();
  }

  void clearSelection() {
    if (_anchor == null && _focus == null) return;
    _anchor = _focus = null;
    _changed();
  }

  void selectAll() {
    if (pageCount <= 0) return;
    select(
      const PdfTextPosition(0, 0),
      PdfTextPosition(pageCount - 1, endOfPage),
    );
  }

  /// The selected part of [page], if any of it is selected.
  PdfTextRange? selectedRange(int page) {
    final ends = _ordered;
    if (ends == null) return null;
    final (from, to) = ends;
    if (page < from.page || page > to.page) return null;
    return (
      start: page == from.page ? from.offset : 0,
      end: page == to.page ? to.offset : endOfPage,
    );
  }

  Future<String> selectedText() async {
    final ends = _ordered;
    if (ends == null) return '';
    final (from, to) = ends;
    final pages = <String>[];
    for (var page = from.page; page <= to.page; page++) {
      final text = await _textOf(page);
      if (_disposed) return '';
      pages.add(
        text.textBetween(
          page == from.page ? from.offset : 0,
          page == to.page ? to.offset : endOfPage,
        ),
      );
    }
    return pages.join('\n');
  }

  // ── search ────────────────────────────────────────────────────────────────

  final List<PdfMatch> _matches = [];
  PdfMatch? _current;
  String _query = '';
  bool _searching = false;
  int _generation = 0;
  int _reveals = 0;

  String get query => _query;
  bool get isSearching => _searching;
  int get matchCount => _matches.length;
  PdfMatch? get currentMatch => _current;

  /// The current match's place among them, from 1; 0 when there is none.
  int get currentNumber =>
      _current == null ? 0 : _matches.indexOf(_current!) + 1;

  /// Goes up each time the current match should be brought into view.
  int get reveals => _reveals;

  Iterable<PdfMatch> matchesOn(int page) =>
      _matches.where((m) => m.page == page);

  /// Searches the whole document, starting at [fromPage] so the nearest match is found first.
  Future<void> search(String query, {required int fromPage}) async {
    final generation = ++_generation;
    final folded = PdfPageText.foldQuery(query);
    _query = query;
    _matches.clear();
    _current = null;
    _searching = folded.trim().isNotEmpty;
    _changed();
    if (!_searching) return;

    for (var n = 0; n < pageCount && _matches.length < maxMatches; n++) {
      final page = (fromPage + n) % pageCount;
      final text = await _textOf(page);
      if (_disposed || generation != _generation) return;
      final found = [
        for (final r in text.find(folded))
          (page: page, start: r.start, end: r.end),
      ];
      if (found.isEmpty) continue;
      var at = _matches.length;
      while (at > 0 && _matches[at - 1].page > page) {
        at--;
      }
      _matches.insertAll(at, found);
      if (_current == null) {
        _current = found.first;
        _reveals++;
      }
      _changed();
    }
    _searching = false;
    _changed();
  }

  void next() => _step(1);

  void previous() => _step(-1);

  void _step(int by) {
    if (_matches.isEmpty) return;
    final at = _current == null ? 0 : _matches.indexOf(_current!);
    _current = _matches[(at + by) % _matches.length];
    _reveals++;
    _changed();
  }

  void clearSearch() {
    _generation++;
    _query = '';
    _matches.clear();
    _current = null;
    _searching = false;
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    _placed.clear();
    _plain.clear();
    _links.clear();
    _matches.clear();
    super.dispose();
  }
}
