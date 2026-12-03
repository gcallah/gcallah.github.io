#!/usr/bin/env python3
"""Fill "[IMAGE FROM INTERNET ...]" placeholders in a post with free images.

For each such placeholder, search Wikimedia Commons using the words of the
description, take the first reasonably large, landscape image whose licence
allows reuse (public domain, CC0, CC BY, CC BY-SA), save it in graphics/, and
replace the placeholder with the image and a credit caption.

Usage: fetch_image.py POST.md   (edits POST.md in place; prints each image
file it adds, one per line, so the caller can commit or remove them)
"""
import html
import json
import os
import re
import ssl
import sys
import urllib.parse
import urllib.request

API = "https://commons.wikimedia.org/w/api.php"
UA = "gcallah-blog-image-fetch/1.0"
WIDTH = 1200
# python.org builds of Python don't trust the Mac's certificates until their
# "Install Certificates" step is run, so use the system bundle directly.
SYSTEM_CERTS = "/etc/ssl/cert.pem"
CTX = ssl.create_default_context(
    cafile=SYSTEM_CERTS if os.path.exists(SYSTEM_CERTS) else None)
PLACEHOLDER = re.compile(r"\[IMAGE\s+FROM\s+(?:THE\s+)?INTERNET\b([^\]]*)\]", re.I)
STOP = set("""a an the of in on at to for from with and or that which who shows
showing show some way ways kind sort image picture photo photograph is are be
being something someone thing things""".split())
SYNONYMS = {"ai": "robot", "a.i.": "robot"}
FREE = re.compile(r"^(public domain|pd|cc0|cc by(-sa)? [\d.]+( \w+)?)$", re.I)


def get(params):
    url = API + "?" + urllib.parse.urlencode(dict(params, format="json"))
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30, context=CTX) as r:
        return json.load(r)


def keywords(desc):
    words = re.findall(r"[A-Za-z0-9.'-]+", desc.lower())
    return [SYNONYMS.get(w, w) for w in words if w not in STOP]


def candidates(words):
    """Search with all keywords, then drop trailing ones until something turns up."""
    for n in range(len(words), 0, -1):
        q = " ".join(words[:n]) + " filetype:bitmap"
        data = get({"action": "query", "generator": "search", "gsrnamespace": 6,
                    "gsrsearch": q, "gsrlimit": 20, "prop": "imageinfo",
                    "iiprop": "url|extmetadata|size|mime", "iiurlwidth": WIDTH})
        pages = data.get("query", {}).get("pages", {})
        if pages:
            yield from sorted(pages.values(), key=lambda p: p["index"])


def acceptable(page):
    ii = page["imageinfo"][0]
    lic = ii["extmetadata"].get("LicenseShortName", {}).get("value", "")
    return (ii.get("mime") in ("image/jpeg", "image/png")
            and ii["width"] >= 800 and ii["width"] >= ii["height"]
            and FREE.match(lic.strip()))


def text(meta, key):
    raw = meta.get(key, {}).get("value", "")
    return html.unescape(re.sub(r"<[^>]+>", "", raw)).strip()


def camel(title):
    stem = re.sub(r"\.\w+$", "", title.split(":", 1)[1])
    parts = re.findall(r"[A-Za-z0-9]+", stem)[:5]
    return "".join(p[:1].upper() + p[1:] for p in parts) or "WebImage"


def fill(desc):
    words = keywords(desc)
    if not words:
        sys.exit(f"Can't tell what image to look for: [IMAGE FROM INTERNET{desc}]")
    for page in candidates(words):
        if not acceptable(page):
            continue
        ii = page["imageinfo"][0]
        meta = ii["extmetadata"]
        ext = ".png" if ii["mime"] == "image/png" else ".jpg"
        path = "graphics/" + camel(page["title"]) + ext
        req = urllib.request.Request(ii.get("thumburl") or ii["url"],
                                     headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=60, context=CTX) as r, open(path, "wb") as f:
            f.write(r.read())
        title = text(meta, "ObjectName") or re.sub(r"\.\w+$", "", page["title"][5:])
        artist = text(meta, "Artist")
        lic = text(meta, "LicenseShortName")
        credit = title + (f", by {artist}" if artist else "")
        md = (f'![{credit}](/{path}){{: style="width: 67%; display: block; margin: 0 auto"}}\n\n'
              f"*{credit}. [{lic}, via Wikimedia Commons]({ii['descriptionurl']}).*\n"
              '{: style="text-align: center; margin-top: -1rem"}')
        return path, md
    sys.exit(f"No free image found on Wikimedia Commons for: {' '.join(words)}")


def main(post):
    src = open(post, encoding="utf-8").read()
    added = []

    def repl(m):
        path, md = fill(m.group(1))
        added.append(path)
        return md

    try:
        out = PLACEHOLDER.sub(repl, src)
    except BaseException:
        for path in added:            # don't leave half the images behind
            os.remove(path)
        raise
    if added:
        open(post, "w", encoding="utf-8").write(out)
    print("\n".join(added))


if __name__ == "__main__":
    main(sys.argv[1])
