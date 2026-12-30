#!/usr/bin/env python3
"""Build assets/quran/{hafs,warsh}.txt, used by the index and the search.

  tool/build_quran_index.py text.warsh.db warshData_v10.json

The Hafs text comes from assets/db/quran.db. For Warsh:
- text.warsh.db, the text.warsh item of github.com/aymendn/quran-data, is the
  text without vowels
- warshData_v10.json, from github.com/thetruetruth/quran-data-kfgqpc, is the
  text of the King Fahd Complex, made for the font in assets/fonts/UthmanicWarsh

One line per verse, separated by tabs:
  surah, ayah, page, quarter that starts here (1-240, or empty), text, search text

Text and search text have the same number of words (split on spaces). Words that
are written together in only one of the two are joined with a no-break space in
the text, or "_" in the search text.
"""
import difflib
import json
import re
import sqlite3
import sys
from bisect import bisect_right
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASMALAH = "بسم الله الرحمن الرحيم "

# Quarters (Hafs) and eighths (Warsh) that start with a surah have no ۞ in the
# text. The Warsh ones were read on the page images, where the circle of the
# verse before is filled in black.
HAFS_SURAHS = [1, 4, 5, 7, 8, 9, 15, 16, 17, 20, 21, 22, 23, 24, 25, 26, 27, 29, 30, 33, 40, 46, 49, 55, 56, 58, 62,
               65, 66, 67, 68, 69, 72, 75, 78, 80, 82, 84, 87, 90, 94]
WARSH_SURAHS = [1, 6, 14, 15, 16, 17, 18, 20, 21, 22, 23, 26, 28, 33, 34, 38, 40, 45, 46, 49, 51, 55, 56, 58, 60, 61,
                62, 63, 65, 66, 67, 70, 72, 75, 76, 78, 79, 81, 82, 87, 90, 92, 94, 98, 106]
# Printed in the Warsh mushaf but missing from the text
WARSH_MISSING = [(15, 22)]


def normalize(text):
    """Must do the same as normalizeArabic in lib/features/search/domain/search_text.dart"""
    text = re.sub("[أإآٱ]", "ا", text)
    text = text.replace("ؤ", "و").replace("ئ", "ي").replace("ة", "ه").replace("ى", "ي")
    return re.sub("[^ا-ي ]", "", text)


def letters(text):
    return normalize(text.replace("ے", "ي"))


def skeleton(text):
    """Letters written the same way in both spellings."""
    return re.sub("[اويه]", "", letters(text))


def read(path):
    db = sqlite3.connect(path)
    text = {(s, a): t for s, a, t in db.execute("select sura, ayah, text from arabic_text")}
    search = {(int(s), int(a)): t for s, a, t in db.execute("select c0sura, c1ayah, c2text from verses_content")}
    db.close()
    if len(search[1, 1]) == len(BASMALAH) - 1:
        first = {(1, 1)}  # the basmalah is a verse
    else:
        first = set()
    for key, value in search.items():
        if key[1] == 1 and key not in first:
            search[key] = value.removeprefix(BASMALAH)
    return text, search


def pair(text, search):
    """Group the words of both spellings so that the groups match one to one."""
    a = [w for w in re.sub("[۞۩\u200f]", " ", text).split() if re.search("[ء-يٱےی]", w)]
    b = search.split()

    def difference(x, y):
        return 1 - difflib.SequenceMatcher(None, x, y, autojunk=False).ratio()

    def cost(x, y):
        x, y = "".join(x), "".join(y)
        return difference(skeleton(x), skeleton(y)) + difference(letters(x), letters(y)) / 2

    best = {(0, 0): (0, None)}
    for i in range(len(a) + 1):
        for j in range(len(b) + 1):
            if (i, j) not in best:
                continue
            for di, dj in ((1, 1), (1, 2), (1, 3), (2, 1), (3, 1)):
                x, y = i + di, j + dj
                if x > len(a) or y > len(b):
                    continue
                c = best[i, j][0] + cost(a[i:x], b[j:y]) + (di + dj - 2) * 0.05
                if (x, y) not in best or c < best[x, y][0]:
                    best[x, y] = (c, (i, j))
    at = (len(a), len(b))
    total, groups = best[at][0], []
    while at != (0, 0):
        i, j = best[at][1]
        groups.append(("\u00a0".join(a[i:at[0]]), "_".join(normalize(w) for w in b[j:at[1]])))
        at = (i, j)
    groups.reverse()
    return total, " ".join(g[0] for g in groups), " ".join(g[1] for g in groups)


def pages():
    source = (ROOT / "lib/features/home/data/quran_data.dart").read_text("utf-8")
    table = re.search(r"pageChapterVerse = \[(.*?)\n  \];", source, re.S)[1]
    starts = [(int(s), int(a)) for s, a in re.findall(r"\[(\d+), (\d+)\]", table)]
    assert len(starts) == 604
    return lambda verse: bisect_right(starts, verse)


def to_hafs(search, hafs):
    """The Hafs verse in which each verse starts. Both mushafs have the same words on every page."""
    result = {}
    for surah in range(1, 115):
        def words(verses):
            return [(skeleton(w) or normalize(w), k) for k in sorted(verses) if k[0] == surah
                    for w in verses[k].split()]
        a, b = words(hafs), words(search)
        matcher = difflib.SequenceMatcher(None, [w for w, _ in a], [w for w, _ in b], False)
        for _, i, i_end, j, j_end in matcher.get_opcodes():
            for z in range(j, j_end):
                result.setdefault(b[z][1], a[min(i + z - j, max(i, i_end - 1), len(a) - 1)][1])
    return result


def write(name, text, search, page, quarters):
    assert len(quarters) == 240 and quarters == sorted(quarters)
    quarter = {verse: i + 1 for i, verse in enumerate(quarters)}
    lines, last, doubtful = [], 0, []
    for key in sorted(text):
        total, shown, plain = pair(text[key], search[key])
        assert len(shown.split(" ")) == len(plain.split(" "))
        if total > 2:
            doubtful.append((round(total, 2), key))
        assert page(key) in (last, last + 1), key
        last = page(key)
        lines.append("\t".join(map(str, (*key, last, quarter.get(key, ""), shown, plain))))
    assert last == 604
    (ROOT / f"assets/quran/{name}.txt").write_text("\n".join(lines) + "\n", "utf-8")
    print(name, len(lines), "verses; check by hand:", sorted(doubtful, reverse=True)[:12])


def main():
    page = pages()
    text, plain = read(ROOT / "assets/db/quran.db")
    marks = {k for k in text if "۞" in text[k]}
    write("hafs", text, plain, page, sorted(marks | {(s, 1) for s in HAFS_SURAHS}))

    _, warsh_plain = read(sys.argv[1])
    warsh = {}
    for verse in json.loads(Path(sys.argv[2]).read_text("utf-8")):
        # the number of the verse comes last
        text = re.sub("[\u00a0\u200f]", " ", verse["aya_text"]).rstrip(" 0123456789٠١٢٣٤٥٦٧٨٩")
        warsh[verse["sura_no"], verse["aya_no"]] = text
    assert warsh.keys() == warsh_plain.keys()
    # swapped in the source
    warsh_plain[39, 4], warsh_plain[39, 5] = warsh_plain[39, 5], warsh_plain[39, 4]
    marks = {k for k in warsh if "۞" in warsh[k]}
    eighths = sorted(marks | set(WARSH_MISSING) | {(s, 1) for s in WARSH_SURAHS})
    assert len(eighths) == 480
    same = to_hafs(warsh_plain, plain)
    write("warsh", warsh, warsh_plain, lambda k: page(same[k]) if k != (1, 1) else 1, eighths[::2])


if __name__ == "__main__":
    main()
