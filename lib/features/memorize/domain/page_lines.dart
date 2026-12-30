import 'dart:math';
import 'dart:ui';

/// Where the lines and the verses are on the pages of a riwayah.
class MushafLines {
  /// Takes a file made by `tool/build_page_lines.py`. [scaleX] and [shiftX] are
  /// for page images with other borders than those it was made from.
  MushafLines.parse(String source, {this._scaleX = 1, this._shiftX = 0})
      : _rows = source.trimRight().split('\n');

  final List<String> _rows;
  final double _scaleX;
  final double _shiftX;
  final _pages = <int, PageLines>{};

  int get pageCount => _rows.length;

  /// Pages count from 1.
  PageLines page(int page) => _pages[page] ??= PageLines._parse(
        _rows[page - 1],
        (x) => x / _units * _scaleX + _shiftX,
      );

  static const _units = 2000;
}

/// Everything here goes from 0 to 1 over the width and the height of the page.
class PageLines {
  PageLines._(this.verses, this.lines);

  factory PageLines._parse(String row, double Function(int x) toX) {
    final [types, spans, cuts, markers] = row.split('\t');
    List<int> numbers(String text) => text.split(',').map(int.parse).toList();

    final edges = [
      for (final cut in cuts.split(';')) _parseCut(cut, toX),
    ];
    final inks = [for (final span in spans.split(' ')) numbers(span)];
    final markersOn = <int, List<Rect>>{};
    for (final marker in markers.split(' ')) {
      if (marker.isEmpty) continue;
      final [line, left, right, top, bottom] = numbers(marker);
      (markersOn[line] ??= []).add(Rect.fromLTRB(
        toX(left - _markerMargin),
        (top - _markerMargin) / MushafLines._units,
        toX(right + _markerMargin),
        (bottom + _markerMargin) / MushafLines._units,
      ));
    }

    final verses = <PagePart>[];
    final lines = <PagePart>[];
    // Of the verse that goes on
    var open = <LinePiece>[];

    for (var line = 0; line < types.length; line++) {
      // The names of the surahs and the basmalahs are never hidden
      if (types[line] != 't') continue;
      final onLine = <LinePiece>[];
      final [inkLeft, inkRight] = inks[line];

      final end = toX(max(inkLeft - _margin, 0));
      final start = toX(min(inkRight + _margin, MushafLines._units));

      // The text after the marker [previous] and before the marker [next]
      void add(Rect? previous, Rect? next) {
        final left = next?.right ?? end;
        final right = previous?.left ?? start;
        // The gap between a marker and the end of the line
        if (right - left < _minWidth) return;
        final piece = LinePiece(
          left: left,
          right: right,
          leftMarker: next,
          rightMarker: previous,
          top: edges[line],
          bottom: edges[line + 1],
        );
        open.add(piece);
        onLine.add(piece);
      }

      Rect? previous;
      for (final marker in markersOn[line] ?? const <Rect>[]) {
        add(previous, marker);
        if (open.isNotEmpty) verses.add(PagePart(open));
        open = [];
        previous = marker;
      }
      add(previous, null);
      if (onLine.isNotEmpty) lines.add(PagePart(onLine));
    }
    // A few verses go on to the next page
    if (open.isNotEmpty) verses.add(PagePart(open));
    return PageLines._(verses, lines);
  }

  static List<Offset> _parseCut(String cut, double Function(int x) toX) {
    final [start, ...steps] = cut.split(' ');
    var x = 0;
    var y = int.parse(start);
    final points = [Offset(toX(x), y / MushafLines._units)];
    for (final step in steps) {
      final [dx, dy] = step.split(',');
      x += int.parse(dx);
      y += int.parse(dy);
      points.add(Offset(toX(x), y / MushafLines._units));
    }
    return points;
  }

  static const _minWidth = .015;

  /// Around the ink, whose edges are soft.
  static const _margin = 6;
  static const _markerMargin = 3;

  /// In reading order. The marker at the end of a verse is not part of it.
  final List<PagePart> verses;
  final List<PagePart> lines;
}

/// What is hidden or shown at once: a verse or a line.
class PagePart {
  PagePart(this.pieces);

  /// One for each line it is on, in reading order. A line may have several, with
  /// verse markers between them.
  final List<LinePiece> pieces;

  late final Rect bounds =
      pieces.map((piece) => piece.bounds).reduce((a, b) => a.expandToInclude(b));

  bool contains(Offset point) =>
      pieces.any((piece) => piece.bounds.contains(point));
}

/// A part of a line of text.
class LinePiece {
  const LinePiece({
    required this.left,
    required this.right,
    required this._top,
    required this._bottom,
    this._leftMarker,
    this._rightMarker,
  });

  final double left;
  final double right;

  /// They go around the letters of the lines above and below, over the full
  /// width of the page.
  final List<Offset> _top;
  final List<Offset> _bottom;

  /// The verse markers beside it.
  final Rect? _leftMarker;
  final Rect? _rightMarker;

  double get width => right - left;
  Rect get bounds =>
      Rect.fromLTRB(left, _top.first.dy, right, _bottom.first.dy);

  /// Its outline on a page of this [size]. It goes up to the shape of the
  /// markers, as there may be small signs in their corners.
  Path outline(Size size) {
    final left = _leftMarker?.center.dx ?? this.left;
    final right = _rightMarker?.center.dx ?? this.right;
    return Path()
      ..addPolygon([
        for (final point in [
          ..._clip(_top, left, right),
          if (_rightMarker case final marker?) ..._side(marker, marker.left),
          ..._clip(_bottom, left, right).reversed,
          if (_leftMarker case final marker?)
            ..._side(marker, marker.right).reversed,
        ])
          point.scale(size.width, size.height),
      ], true);
  }

  /// Half of the outline of a marker, which has six corners, from its top to
  /// its bottom.
  static List<Offset> _side(Rect marker, double x) => [
        marker.topCenter,
        Offset(x, marker.top + marker.height * _markerCorner),
        Offset(x, marker.bottom - marker.height * _markerCorner),
        marker.bottomCenter,
      ];

  static const _markerCorner = .27;

  /// The part of [line] from [left] to [right].
  static List<Offset> _clip(List<Offset> line, double left, double right) {
    double heightAt(double x) {
      for (var i = 1; i < line.length; i++) {
        final (a, b) = (line[i - 1], line[i]);
        if (x > b.dx) continue;
        final t = b.dx == a.dx ? 0.0 : (x - a.dx) / (b.dx - a.dx);
        return lerpDouble(a.dy, b.dy, t.clamp(0, 1))!;
      }
      return line.last.dy;
    }

    return [
      Offset(left, heightAt(left)),
      ...line.where((point) => point.dx > left && point.dx < right),
      Offset(right, heightAt(right)),
    ];
  }
}
