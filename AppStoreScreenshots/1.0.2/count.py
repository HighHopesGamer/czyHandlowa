#!/usr/bin/env python3
"""Liczy znaki w polach metadata.md (bloki ``` pod nagłówkami ###) i sprawdza limity App Store."""
import re, sys
LIMITS = [30, 30, 170, 100, 4000, 4000]  # nazwa, podtytuł, promo, słowa kluczowe, opis, what's new
text = open("metadata.md", encoding="utf-8").read()
ok = True
for lang in re.split(r"\n## ", text)[1:]:
    title = lang.splitlines()[0]
    blocks = re.findall(r"### (.+?)\n```\n(.*?)\n```", lang, re.S)
    print(f"== {title}")
    for (field, body), limit in zip(blocks, LIMITS):
        n = len(body)
        flag = "OK" if n <= limit else "ZA DŁUGIE"
        if n > limit: ok = False
        extra = ""
        if limit == 100:
            if " " in body: flag, ok = "SPACJE!", False
        print(f"   {field:<22} {n:>5} / {limit:<5} {flag}{extra}")
    for alt in re.findall(r"Wariant z marką: `(.+?)`", lang):
        print(f"   {'wariant z marką':<22} {len(alt):>5} / 30    {'OK' if len(alt) <= 30 else 'ZA DŁUGIE'}")
sys.exit(0 if ok else 1)
