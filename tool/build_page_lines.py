#!/usr/bin/env python3
"""Build assets/quran/{hafs,warsh}_lines.txt: where the lines and verses are on
the page images. The memorization mode uses it to hide them.

  uv run --with numpy,opencv-python-headless,pillow,scipy \\
    tool/build_page_lines.py hafs FOLDER_OF_quran.hafs.high
  uv run --with ... tool/build_page_lines.py warsh FOLDER_OF_quran.warsh.high

Everything is read from the images of github.com/aymendn/quran-data. The other
sizes of a riwayah show the same pages, see `PageLines` in the app.

The verse markers all look the same, so they are found by comparing with a
typical one. assets/quran/{hafs,warsh}.txt says how many there are on a page. The
script fails if a marker is not clearly better than the next best place.

The letters of a line reach into the lines around it, so lines are not cut
straight. Each stroke belongs to a line, and a cut goes where the fewest are on
the wrong side.

One row per page. Values are in 1/2000 of the width (x) or height (y):
  types <tab> spans <tab> cuts <tab> markers
- types: a letter per line, h for a surah name, b for a basmalah, t for text
- spans: "left,right" of the ink on each line, separated by spaces
- cuts: separated by ";", one more than there are lines, from the top. Each has
  the y of its first point, then "dx,dy" steps separated by spaces, from left to
  right. The first point is at the left of the page.
- markers: "line,left,right,top,bottom" in reading order, separated by spaces.
  Each ends a verse.
"""
import collections
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
W = 1080
UNITS = 2000
MIN_SCORE = .5
MIN_GAP = .02

# The space for text inside the frame, on images as wide as W: left, top, right,
# bottom
FRAMES = {"hafs": (25, 36, 1055, 1556), "warsh": (0, 53, 1080, 1662)}
LINES = 15

# The first two pages have a frame of their own, 8 lines and golden markers. Here
# are left, right, about where the lines end, and a marker that touches nothing.
FIRST_FRAMES = {
    ("hafs", 1): (244, 838),
    ("hafs", 2): (232, 830),
    ("warsh", 1): (184, 902),
    ("warsh", 2): (184, 902),
}
FIRST_EDGES = {
    "hafs": [313, 402, 505, 620, 733, 842, 950, 1062, 1168],
    "warsh": [280, 410, 577, 706, 832, 957, 1086, 1216, 1350],
}
FIRST_MARKERS = {
    ("hafs", 1): (257, 636, 46, 60),
    ("hafs", 2): (713, 540, 53, 68),
    ("warsh", 1): (645, 742, 51, 64),
    ("warsh", 2): (692, 725, 51, 63),
}

# These start on a page and end on the next one
SPLIT = {"hafs": set(), "warsh": {(4, 44), (20, 86), (24, 36), (24, 42)}}


def load(folder, page):
    path = next(p for p in (folder / f"{page}.jpg", folder / f"page{page:03}.png") if p.exists())
    image = Image.open(path).convert("RGBA")
    paper = Image.new("RGBA", image.size, "white")
    paper.alpha_composite(image)
    height = round(image.height * W / image.width)
    return np.asarray(paper.convert("RGB").resize((W, height), Image.LANCZOS)).astype(np.float32)


def gray(image):
    return image @ np.array([.299, .587, .114], np.float32)


def verse_ends(numbering):
    pages = collections.defaultdict(list)
    for row in (ROOT / f"assets/quran/{numbering}.txt").read_text("utf8").splitlines():
        surah, ayah, page = map(int, row.split("\t")[:3])
        pages[page + ((surah, ayah) in SPLIT[numbering])].append((surah, ayah))
    return pages


def blur(image):
    return cv2.GaussianBlur(image.astype(np.float32), (0, 0), 2.5)


def typical_marker(folder):
    """From the markers that touch nothing."""
    found = []
    for page in range(3, 60):
        g = gray(load(folder, page))
        labels, _ = ndimage.label(g < 140)
        for y, x in ndimage.find_objects(labels):
            h, w = y.stop - y.start, x.stop - x.start
            if 70 < h < 95 and .74 < w / h < .82:
                found.append((w, h, g[y.start - 3:y.stop + 3, x.start - 3:x.stop + 3]))
    w, h = collections.Counter(f[:2] for f in found).most_common(1)[0][0]
    same = np.array([f[2] for f in found if f[:2] == (w, h) and f[2].shape == (h + 6, w + 6)])
    # The number inside is different in each
    return blur(np.median(same, 0)), (same.std(0) < 60).astype(np.float32)


def find_markers(g, marker, count):
    typical, mask = marker
    score = cv2.matchTemplate(blur(g), typical, cv2.TM_CCOEFF_NORMED, mask=mask)
    score[~np.isfinite(score)] = -1
    h, w = typical.shape
    found = []
    for _ in range(count + 1):
        y, x = np.unravel_index(score.argmax(), score.shape)
        found.append((float(score[y, x]), x + 3, y + 3, w - 6, h - 6))
        score[max(0, y - h // 2):y + h // 2, max(0, x - w // 2):x + w // 2] = -1
    if count and (found[count - 1][0] < MIN_SCORE or found[count - 1][0] - found[count][0] < MIN_GAP):
        raise ValueError(f"unclear markers: {[round(f[0], 2) for f in found[-3:]]}")
    return [f[1:] for f in found[:count]]


def golden_marker(g, box):
    x, y, w, h = box
    mask = np.ones((h + 6, w + 6), np.float32)
    mask[h // 4:-h // 4, w // 4:-w // 4] = 0
    return blur(g[y - 3:y + h + 3, x - 3:x + w + 3]), mask


def find_names(image, left, top, right, bottom):
    """The green boxes with the surah names, as (top, bottom)."""
    r, g, b = image[top:bottom, left:right].transpose(2, 0, 1)
    green = ((g > r + 50) & (g > b + 30)).mean(1) > .12
    labels, _ = ndimage.label(ndimage.binary_closing(green, iterations=12))
    return [(rows.start + top - 3, rows.stop + top + 3)
            for rows, in ndimage.find_objects(labels) if rows.stop - rows.start > 50]


def split_page(names, top, bottom):
    """About where the lines end. The boxes are higher than a line of text."""
    lines = LINES - len(names)
    height = (bottom - top - sum(b - a for a, b in names)) / lines
    edges = [top]
    for a, b in [*names, (bottom, None)]:
        start = edges[-1]
        count = round((a - start) / height)
        edges += [round(start + (a - start) * i / count) for i in range(1, count + 1)]
        if b is not None:
            # The first box may touch the top
            edges = edges[:-1] + [a, b] if count else [*edges, b]
    if len(edges) != LINES + 1:
        raise ValueError(f"{len(edges) - 1} lines")
    return edges


def simplify(points, tolerance):
    points = np.array(points, np.float32).reshape(-1, 1, 2)
    return cv2.approxPolyDP(points, tolerance, False).reshape(-1, 2)


def find_owners(ink, markers, middles, exact):
    """The line that each inked pixel belongs to, or -1.

    Nothing crosses the [exact] middles, which are edges of a surah name.
    """
    def line_at(y):
        return int(np.searchsorted(middles, y))

    solid = ink > .2
    # Letters may touch a marker
    placed = np.full(ink.shape, -1, np.int32)
    for x, y, w, h in markers:
        cv2.ellipse(placed, (x + w // 2, y + h // 2), (w // 2, h // 2), 0, 0, 360,
                    line_at(y + h / 2), -1)
        solid[max(0, y):y + h, max(0, x):x + w] &= placed[max(0, y):y + h, max(0, x):x + w] < 0
    labels, count = ndimage.label(solid, np.ones((3, 3)))
    owners = np.full(count + 1, -1)
    large = np.zeros(count + 1, bool)
    boxes = ndimage.find_objects(labels)
    middle_y = ndimage.center_of_mass(solid, labels, range(1, count + 1))
    sizes = ndimage.sum(solid, labels, range(1, count + 1))
    pitch = np.median(np.diff(middles))
    for i, (y, x) in enumerate(boxes, 1):
        center = middle_y[i - 1][0]
        # Letters, and anything else well inside a line
        if (sizes[i - 1] > 260 and y.stop - y.start > 22
                or np.abs(np.array(middles) - center).min() > pitch * .27):
            large[i] = True
            owners[i] = line_at(center)
    # Dots and vowels near the edge of a line go with the nearest letter
    # of the two lines, or the one they are on when both are about as near
    letters = np.where(large[labels], owners[labels], -1)
    small = {}
    for i in np.flatnonzero(~large[1:]) + 1:
        small.setdefault(int(np.abs(np.array(middles) - middle_y[i - 1][0]).argmin()), []).append(i)
    for line, parts in small.items():
        top = max(0, round(middles[line] - pitch))
        band = letters[top:round(middles[line] + pitch)]
        above, below = (ndimage.distance_transform_edt(band != n) for n in (line, line + 1))
        for i in parts:
            y, x = (round(v) for v in middle_y[i - 1])
            if middles[line] in exact:
                owners[i] = line_at(y)
                continue
            side = (y - middles[line]) * .5
            owners[i] = line if above[y - top, x] + side < below[y - top, x] - side else line + 1
    result = owners[labels]
    # Words of two lines that touch
    for i, (y, x) in enumerate(boxes, 1):
        if any(min(m - y.start, y.stop - m) > pitch * .5 for m in middles):
            rows = np.searchsorted(middles, np.arange(y.start, y.stop))
            part = labels[y, x] == i
            result[y, x][part] = np.broadcast_to(rows[:, None], part.shape)[part]
    return np.where(placed >= 0, placed, result)


def cut(owners, line, y, reach):
    """The way from left to right near y that best parts a line from the next."""
    top = max(0, round(y - reach))
    band = owners[top:round(y + reach)]
    height, width = band.shape
    # With a little room around the strokes
    room = np.ones((5, 5), np.uint8)
    above = cv2.dilate(((band >= 0) & (band <= line)).astype(np.uint8), room).astype(np.float32)
    below = cv2.dilate((band > line).astype(np.uint8), room).astype(np.float32)
    wrong = above[::-1].cumsum(0)[::-1] + below.cumsum(0) - below
    drift = np.abs(np.arange(height) - (y - top)) / reach
    cost = wrong + (.02 + .1 * drift ** 2)[:, None]
    total = cost[:, 0].copy()
    steps = np.zeros((height, width), np.int8)
    moves = np.arange(-6, 7)
    for x in range(1, width):
        options = np.full((len(moves), height), np.inf, np.float32)
        for i, move in enumerate(moves):
            source = total[max(0, move):height + min(0, move)]
            options[i, max(0, -move):height - max(0, move)] = source + abs(move) * .03
        best = options.argmin(0)
        steps[:, x] = moves[best]
        total = options[best, np.arange(height)] + cost[:, x]
    row = int(total.argmin())
    points = []
    for x in range(width - 1, -1, -1):
        points.append((x, row + top))
        row += int(steps[row, x])
    return points[::-1]


def read_page(job):
    folder, numbering, page, ends, marker = job
    try:
        image = load(folder, page)
        g = gray(image)
        if page <= 2:
            left, right = FIRST_FRAMES[numbering, page]
            edges = FIRST_EDGES[numbering]
            marker = golden_marker(g, FIRST_MARKERS[numbering, page])
        else:
            left, top, right, bottom = FRAMES[numbering]
            edges = split_page(find_names(image, left, top, right, bottom), top, bottom)
        top, bottom = edges[0], edges[-1]
        names = find_names(image, left, top, right, bottom)
        markers = find_markers(g, marker, len(ends))

        ink = np.clip((235 - g) / 150, 0, 1)
        ink[:, :left] = ink[:, right:] = 0
        for x, y, w, h in markers:
            ink[max(0, y):y + h, max(0, x):x + w] = 1
        rows = ndimage.gaussian_filter1d(ink.sum(1), 5)
        pitch = (bottom - top) / (len(edges) - 1)
        reach = round(pitch * .3)
        fixed = {y for name in names for y in name}
        middles = [m if m in fixed else m - reach + int(rows[m - reach:m + reach].argmin())
                   for m in edges[1:-1]]

        owners = find_owners(ink, markers, middles, fixed)
        cuts = [[(left, top), (right, top)]]
        cuts += [simplify(cut(owners, line, m, pitch * .5), 1.2) for line, m in enumerate(middles)]
        cuts += [[(left, bottom), (right, bottom)]]

        edges = [top, *middles, bottom]
        types = "".join(
            "h" if any(a < (y + end) / 2 < b for a, b in names) else "t"
            for y, end in zip(edges, edges[1:])
        )

        spans = []
        for y, end in zip(edges, edges[1:]):
            inset = (end - y) // 6
            columns = np.flatnonzero(ink[y + inset:end - inset].max(0) > .5)
            spans.append((int(columns[0]), int(columns[-1]) + 1))

        placed = []
        for x, y, w, h in markers:
            line = int(np.searchsorted(edges, y + h / 2)) - 1
            # The boxes of the golden ones are a bit small
            pad = 3 if page <= 2 else 0
            placed.append((line, x - pad, x + w + pad, y - pad, y + h + pad))
        placed.sort(key=lambda m: (m[0], -m[1]))
        return page, image.shape[0], types, spans, cuts, placed
    except ValueError as error:
        return page, str(error)


def main():
    numbering, folder = sys.argv[1], Path(sys.argv[2])
    ends = verse_ends(numbering)
    marker = typical_marker(folder)
    jobs = [(folder, numbering, page, ends[page], marker) for page in range(1, 605)]
    with ProcessPoolExecutor() as pool:
        pages = list(pool.map(read_page, jobs, chunksize=8))
    errors = [p for p in pages if len(p) == 2]
    if errors:
        sys.exit("\n".join(f"page {p}: {e}" for p, e in errors))

    surah = 0
    rows = []
    last = ""
    for page, height, types, spans, cuts, markers in pages:
        final = ""
        for kind in types:
            if kind == "h":
                surah += 1
            # Every surah but At-Tawbah has a basmalah below its name. It is the
            # first verse of Al-Fatihah in Hafs.
            elif last == "h" and surah != 9 and (surah, numbering) != (1, "hafs"):
                kind = "b"
            final += kind
            last = kind
        x = lambda value: round(value * UNITS / W)
        y = lambda value: round(value * UNITS / height)
        encoded = []
        for points in cuts:
            # Over the full width, so they all start at the same place
            points = [(0, points[0][1]), *points, (W, points[-1][1])]
            points = [(x(a), y(b)) for a, b in points]
            points = [b for a, b in zip([None, *points], points) if a != b]
            steps = [f"{b[0] - a[0]},{b[1] - a[1]}" for a, b in zip(points, points[1:])]
            encoded.append(" ".join([str(points[0][1]), *steps]))
        for line, *_ in markers:
            if final[line] != "t":
                sys.exit(f"page {page}: a marker on line {line + 1}, which is not text: {final}")
        rows.append("\t".join([
            final, " ".join(f"{x(a)},{x(b)}" for a, b in spans), ";".join(encoded),
            " ".join(f"{line},{x(a)},{x(b)},{y(c)},{y(d)}" for line, a, b, c, d in markers),
        ]))
    if surah != 114:
        sys.exit(f"{surah} surah names")
    out = ROOT / f"assets/quran/{numbering}_lines.txt"
    out.write_text("\n".join(rows) + "\n")
    print(out.name, f"{out.stat().st_size / 1e6:.2f} MB")


if __name__ == "__main__":
    main()
