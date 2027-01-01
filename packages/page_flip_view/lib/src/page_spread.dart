/// Which pages lie side by side. Left and right are those of a book that is read
/// from left to right.
class PageSpread {
  const PageSpread({required this.coverAlone});

  final bool coverAlone;

  int spreadOf(int page) => coverAlone ? (page + 1) ~/ 2 : page ~/ 2;

  int leftOf(int spread) => coverAlone ? 2 * spread - 1 : 2 * spread;

  int rightOf(int spread) => leftOf(spread) + 1;
}
