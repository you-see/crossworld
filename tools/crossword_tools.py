#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ابزار ساخت مرحله‌های جدول متقاطع برای بازی Crossworld

دو حالت:
  1) solve    : قالب جدول (. = خانه‌ی سفید، X = خانه‌ی سیاه) + کلمه‌ها و توضیح‌ها
                -> جای کلمه‌ها را در قالب پیدا می‌کند (backtracking)
  2) generate : فقط فهرست کلمه‌ها -> خودش یک جدول فشرده می‌سازد

فرمت فایل کلمه‌ها (UTF-8)، هر خط:   کلمه|توضیح
فرمت فایل قالب: هر خط یک ردیف، مثل
    .....
    ...X.
خروجی: JSON مرحله که مستقیم در levels.json (داخل stages) قرار می‌گیرد.

مثال:
  python crossword_tools.py solve template.txt words.txt --out stage.json
  python crossword_tools.py generate words.txt --count 8 --out stage.json
"""
import argparse
import json
import random
import sys

ZWNJ = "\u200c"


def normalize(w: str) -> str:
    """یکسان‌سازی حروف (ي→ی ، ك→ک) و حذف فاصله/نیم‌فاصله"""
    w = w.replace("ي", "ی").replace("ك", "ک").replace("ە", "ه")
    for ch in (" ", ZWNJ, "\u200f", "\u200e"):
        w = w.replace(ch, "")
    return w


def read_words(path):
    items = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if "|" in line:
                w, c = line.split("|", 1)
            else:
                w, c = line, ""
            items.append((normalize(w.strip()), c.strip()))
    return items


# ---------------------------------------------------------------- utilities
def runs_of(cells):
    """همه‌ی دنباله‌های افقی/عمودی به طول >= 2 از مجموعه خانه‌های سفید.
    خروجی: لیست (r, c, dir, length)"""
    res = []
    for (r, c) in cells:
        if (r, c - 1) not in cells and (r, c + 1) in cells:
            n = 1
            while (r, c + n) in cells:
                n += 1
            res.append((r, c, "h", n))
        if (r - 1, c) not in cells and (r + 1, c) in cells:
            n = 1
            while (r + n, c) in cells:
                n += 1
            res.append((r, c, "v", n))
    return res


def cells_of(r, c, d, n):
    return [(r, c + i) if d == "h" else (r + i, c) for i in range(n)]


def template_cells(rows):
    cells = set()
    for r, row in enumerate(rows):
        for c, ch in enumerate(row):
            if ch == ".":
                cells.add((r, c))
    return cells


def is_connected(cells):
    if not cells:
        return False
    start = next(iter(cells))
    seen, stack = {start}, [start]
    while stack:
        r, c = stack.pop()
        for n in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
            if n in cells and n not in seen:
                seen.add(n)
                stack.append(n)
    return len(seen) == len(cells)


def build_level(rows, placed):
    """placed: list of dict(w, c, r, col, d)"""
    return {"grid": rows, "words": placed}


def validate_level(level):
    """بررسی کامل یک مرحله؛ در صورت مشکل Exception می‌دهد"""
    rows = level["grid"]
    cells = template_cells(rows)
    w = max(len(r) for r in rows)
    h = len(rows)
    assert 4 <= w <= 15 and 4 <= h <= 15, f"ابعاد {w}x{h} خارج از 4..15 است"
    assert all(len(r) == w for r in rows), "ردیف‌ها هم‌اندازه نیستند"
    assert is_connected(cells), "خانه‌های سفید به هم متصل نیستند"
    letters = {}
    covered = set()
    for e in level["words"]:
        word = e["w"]
        assert 2 <= len(word) <= 8, f"طول کلمه‌ی «{word}» باید 2 تا 8 باشد"
        for ch, pos in zip(word, cells_of(e["r"], e["col"], e["d"], len(word))):
            assert pos in cells, f"کلمه‌ی «{word}» از خانه‌ی سفید بیرون می‌زند"
            assert letters.setdefault(pos, ch) == ch, f"ناسازگاری حرف در {pos}"
            covered.add(pos)
    assert covered == cells, "بعضی خانه‌های سفید در هیچ کلمه‌ای نیستند"
    expected = sorted((r, c, d, n) for (r, c, d, n) in runs_of(cells))
    got = sorted((e["r"], e["col"], e["d"], len(e["w"])) for e in level["words"])
    assert expected == got, "تعداد/محل کلمه‌ها با ساختار قالب نمی‌خواند"
    assert 6 <= len(level["words"]) <= 16, "تعداد کلمه‌ها باید 6 تا 16 باشد"
    return True


# ------------------------------------------------------------------- solver
def solve(rows, items, limit=2_000_000):
    cells = template_cells(rows)
    slots = runs_of(cells)
    if len(slots) != len(items):
        raise SystemExit(f"قالب {len(slots)} جای کلمه دارد ولی {len(items)} کلمه دادید")
    by_len = {}
    for w, c in items:
        by_len.setdefault(len(w), []).append((w, c))
    slot_cells = {s: cells_of(*s) for s in slots}
    letters = {}
    used = set()
    out = {}
    steps = [0]

    def candidates(slot):
        _, _, _, n = slot
        res = []
        for w, c in by_len.get(n, []):
            if w in used:
                continue
            if all(letters.get(p, ch) == ch for p, ch in zip(slot_cells[slot], w)):
                res.append((w, c))
        return res

    def rec(remaining):
        steps[0] += 1
        if steps[0] > limit:
            return False
        if not remaining:
            return True
        # MRV: جایگاهی که کمترین گزینه را دارد
        best, best_c = None, None
        for s in remaining:
            cs = candidates(s)
            if best is None or len(cs) < len(best_c):
                best, best_c = s, cs
                if not cs:
                    return False
        rest = [s for s in remaining if s != best]
        for w, c in best_c:
            added = []
            for p, ch in zip(slot_cells[best], w):
                if p not in letters:
                    letters[p] = ch
                    added.append(p)
            used.add(w)
            out[best] = (w, c)
            if rec(rest):
                return True
            used.discard(w)
            del out[best]
            for p in added:
                del letters[p]
        return False

    if not rec(slots):
        return None
    placed = [
        {"w": w, "c": c, "r": r, "col": col, "d": d}
        for (r, col, d, _), (w, c) in sorted(out.items())
    ]
    return build_level(rows, placed)


# ---------------------------------------------------------------- generator
def _fits(grid, owner, word, r, c, d):
    dr, dc = (0, 1) if d == "h" else (1, 0)
    pr, pc = dc, dr  # جهت عمود بر امتداد
    if (r - dr, c - dc) in grid or (r + dr * len(word), c + dc * len(word)) in grid:
        return -1
    inter = 0
    for i, ch in enumerate(word):
        pos = (r + dr * i, c + dc * i)
        if pos in grid:
            if grid[pos] != ch or owner[pos] == d or owner[pos] == "x":
                return -1
            inter += 1
        else:
            if (pos[0] + pr, pos[1] + pc) in grid or (pos[0] - pr, pos[1] - pc) in grid:
                return -1
    return inter


def _place(grid, owner, word, r, c, d):
    dr, dc = (0, 1) if d == "h" else (1, 0)
    for i, ch in enumerate(word):
        pos = (r + dr * i, c + dc * i)
        owner[pos] = "x" if pos in grid else d
        grid[pos] = ch


def generate(items, count, rng, tries=3000, max_size=12):
    best = None
    for _ in range(tries):
        pool = items[:]
        rng.shuffle(pool)
        pool.sort(key=lambda x: -len(x[0]) + rng.random() * 3)
        grid, owner, placed = {}, {}, []
        w0, c0 = pool[0]
        _place(grid, owner, w0, 0, 0, "h")
        placed.append((w0, c0, 0, 0, "h"))
        for w, c in pool[1:]:
            if len(placed) >= count:
                break
            options = []
            for (r, cc), ch in list(grid.items()):
                for i, wc in enumerate(w):
                    if wc != ch:
                        continue
                    for d in ("h", "v"):
                        rr, c2 = (r, cc - i) if d == "h" else (r - i, cc)
                        k = _fits(grid, owner, w, rr, c2, d)
                        if k >= 1:
                            options.append((k, rr, c2, d))
            if not options:
                continue
            rng.shuffle(options)
            options.sort(key=lambda o: -o[0])
            _, rr, c2, d = options[0]
            _place(grid, owner, w, rr, c2, d)
            placed.append((w, c, rr, c2, d))
        if len(placed) != count:
            continue
        rs = [p[0] for p in grid]
        cs = [p[1] for p in grid]
        h, wd = max(rs) - min(rs) + 1, max(cs) - min(cs) + 1
        if max(h, wd) > max_size or min(h, wd) < 4:
            continue
        score = h * wd + abs(h - wd)
        if best is None or score < best[0]:
            best = (score, grid, placed, min(rs), min(cs), h, wd)
    if best is None:
        return None
    _, grid, placed, r0, c0, h, wd = best
    rows = [
        "".join("." if (r0 + r, c0 + c) in grid else "X" for c in range(wd))
        for r in range(h)
    ]
    ws = [
        {"w": w, "c": cl, "r": r - r0, "col": c - c0, "d": d}
        for (w, cl, r, c, d) in placed
    ]
    ws.sort(key=lambda e: (e["r"], e["col"], e["d"]))
    return build_level(rows, ws)


# --------------------------------------------------------------------- CLI
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("solve")
    s.add_argument("template")
    s.add_argument("words")
    s.add_argument("--out", default="-")
    g = sub.add_parser("generate")
    g.add_argument("words")
    g.add_argument("--count", type=int, default=8)
    g.add_argument("--seed", type=int, default=None)
    g.add_argument("--out", default="-")
    a = ap.parse_args()

    items = read_words(a.words)
    if a.cmd == "solve":
        with open(a.template, encoding="utf-8") as f:
            rows = [ln.strip() for ln in f if ln.strip()]
        level = solve(rows, items)
        if level is None:
            sys.exit("با این کلمه‌ها قالب پر نمی‌شود. کلمه‌ها یا قالب را تغییر دهید.")
    else:
        level = generate(items, a.count, random.Random(a.seed))
        if level is None:
            sys.exit("ساخت جدول ممکن نشد؛ کلمه‌های بیشتر یا متنوع‌تر بدهید.")
    validate_level(level)
    text = json.dumps(level, ensure_ascii=False, indent=1)
    if a.out == "-":
        print(text)
    else:
        with open(a.out, "w", encoding="utf-8") as f:
            f.write(text)
        print("ok ->", a.out)


if __name__ == "__main__":
    main()
