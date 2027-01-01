# page_flip_view 0.5.3, patched

A copy of [page_flip_view](https://pub.dev/packages/page_flip_view) 0.5.3 (MIT
license, see `LICENSE`) without its PDF reader, zoom, examples and tests.

**Why:** the original always brings `pdfrx`, a whole PDF engine, into the app.
It also cuts the paper at the edge of the book, and has no way to hold a page
by its edge, as a long press belongs to the page.

**What changed:**

- `lib/src/page_flip_view.dart` is mostly rewritten. It fills its space and puts
  the book in the middle, so a swipe works beside the book and the paper can
  rise above it. Holding the outer edge lifts the page. A turn counts once it is
  let go, not when the paper lands. Taps are left to the app.
- The painters have `isDark`, as the light on the paper was too bright there.
- `PageFold` has a `radius`, for paper with round corners.
- `lib/src/page_spread.dart` has no `PageSpreadMode`.

The geometry of the fold is the original one.
