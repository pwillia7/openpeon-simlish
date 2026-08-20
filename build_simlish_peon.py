#!/usr/bin/env python3
"""
Build a compact Simlish OpenPeon/CESP sound pack from The Sims: Bustin' Out
(PS2) Sounds Resource asset #479824.

Usage:
    python build_simlish_peon.py
or, if The Sounds Resource blocks scripted downloads:
    python build_simlish_peon.py --archive ~/Downloads/your-downloaded.zip

Output:
    simlish-peon/
      openpeon.json
      selection_report.json
      REVIEW.html
      sounds/

The review page matters: the original game-rip filenames often describe speech
situations rather than canonical Simlish spelling. This script never silently
pretends that a semantic fallback definitely says "Sul Sul", "Dag Dag", etc.
"""

from __future__ import annotations

import argparse
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.parse
import urllib.request
import zipfile
from dataclasses import dataclass, asdict
from difflib import SequenceMatcher
from pathlib import Path

ASSET_ID = "479824"
ASSET_PAGE = (
    "https://sounds.spriters-resource.com/"
    "playstation_2/thesimsbustinout/asset/479824/"
)
AUDIO_EXTS = {".wav", ".mp3", ".ogg"}

# 15 unique target clips. CESP categories below reuse a few of them so that
# all nine hooks get ~2 choices without bloating the pack.
TARGETS = [
    {
        "id": "sul-sul-01",
        "phrase": "Sul Sul",
        "meaning": "Hello",
        "stem": "greeting-01",
        "exact": ["sul sul", "sulsul"],
        "fallback": ["hiya 01", "hey 01"],
    },
    {
        "id": "sul-sul-02",
        "phrase": "Sul Sul",
        "meaning": "Hello",
        "stem": "greeting-02",
        "exact": ["sul sul 02", "sul sul 2", "sulsul 02", "sulsul 2", "sul sul"],
        "fallback": ["hiya 05", "hey hey hey 01"],
    },
    {
        "id": "vadish",
        "phrase": "Badeesh / Vadish",
        "meaning": "Thanks",
        "stem": "thanks",
        "exact": ["badeesh", "vadish"],
        "fallback": ["heeeeey yup 10"],
    },
    {
        "id": "ooh-be-gah",
        "phrase": "Ooh Be Gah",
        "meaning": "Very good!",
        "stem": "very-good",
        "exact": ["ooh be gah", "ooh begah", "oohbe gah"],
        "fallback": ["heeeeey yup 11", "ahah 02"],
    },
    {
        "id": "checkmar",
        "phrase": "Checkmar",
        "meaning": "Checkmate",
        "stem": "checkmate",
        "exact": ["checkmar", "checkmate"],
        "fallback": ["ahah 02", "rah 01"],
    },
    {
        "id": "whippna-choba-dog",
        "phrase": "Whippna Choba Dog!",
        "meaning": "This is cool!",
        "stem": "this-is-cool",
        "exact": ["whippna choba dog", "whippna choba", "whippna"],
        "fallback": ["going to work 02", "heeeeey yup 14"],
    },
    {
        "id": "choo-wagga",
        "phrase": "Choo wagga choo choo!",
        "meaning": "Something is in the way!",
        "stem": "blocked",
        "exact": ["choo wagga choo choo", "choo wagga", "wagga choo"],
        "fallback": ["aggravated 04"],
    },
    {
        "id": "sass-awrful",
        "phrase": "Sass Awrful",
        "meaning": "That's awful!",
        "stem": "thats-awful",
        "exact": ["sass awrful", "sass awful"],
        "fallback": ["angry cursing 08"],
    },
    {
        "id": "gerb-woof-em",
        "phrase": "Gerb Woof Em",
        "meaning": "Come here",
        "stem": "come-here",
        "exact": ["gerb woof em", "gerb woof"],
        "fallback": ["hey hey hey 01"],
    },
    {
        "id": "plerg-majah-bliff",
        "phrase": "Sulsul! Plerg Majah Bliff?",
        "meaning": "Hello! Can I do something else?",
        "stem": "need-input",
        "exact": ["plerg majah bliff", "majah bliff", "plerg majah"],
        "fallback": ["pardon e 01"],
    },
    {
        "id": "feebee-lay-01",
        "phrase": "Oh Feebee Lay!",
        "meaning": "I'm hungry!",
        "stem": "resource-low-01",
        "exact": ["oh feebee lay", "feebee lay", "feebeelay"],
        "fallback": ["hmph 02", "huff 01"],
    },
    {
        "id": "feebee-lay-02",
        "phrase": "Oh Feebee Lay!",
        "meaning": "I'm hungry!",
        "stem": "resource-low-02",
        "exact": ["oh feebee lay 02", "feebee lay 02", "feebee lay 2", "feebee lay"],
        "fallback": ["hmph 01", "phew 01"],
    },
    {
        "id": "blursh-meshaloob",
        "phrase": "Blursh! Meshaloob! Blursh!",
        "meaning": "Excuse me! Get out of my way!",
        "stem": "back-off",
        "exact": ["blursh meshaloob blursh", "meshaloob", "blursh"],
        "fallback": ["angry cursing 07", "angry 01"],
    },
    {
        "id": "dag-dag-01",
        "phrase": "Dag Dag",
        "meaning": "Goodbye",
        "stem": "goodbye-01",
        "exact": ["dag dag", "dagdag"],
        "fallback": ["angry 05"],
    },
    {
        "id": "dag-dag-02",
        "phrase": "Dag Dag",
        "meaning": "Goodbye",
        "stem": "goodbye-02",
        "exact": [
            "dag dag 02", "dag dag 2", "dagdag 02", "dagdag 2",
            "goodbye", "bye bye", "dag dag"
        ],
        "fallback": [],
    },
]

CATEGORY_TARGETS = {
    "session.start":       ["sul-sul-01", "sul-sul-02"],
    "task.acknowledge":    ["vadish", "ooh-be-gah"],
    "task.complete":       ["checkmar", "whippna-choba-dog"],
    "task.error":          ["choo-wagga", "sass-awrful"],
    "input.required":      ["gerb-woof-em", "plerg-majah-bliff"],
    "resource.limit":      ["feebee-lay-01", "feebee-lay-02"],
    "user.spam":           ["blursh-meshaloob", "sass-awrful"],
    "session.end":         ["dag-dag-01", "dag-dag-02"],
    "task.progress":       ["whippna-choba-dog", "ooh-be-gah"],
}

CATEGORY_DESCRIPTIONS = {
    "session.start": "Session/workspace opens",
    "task.acknowledge": "Agent accepted work and is processing",
    "task.complete": "Work finished successfully",
    "task.error": "Something failed",
    "input.required": "Waiting for user input/approval",
    "resource.limit": "Rate/token/quota limit reached",
    "user.spam": "Commands are arriving too quickly",
    "session.end": "Session closes gracefully",
    "task.progress": "Long task is still running",
}


def normalize(s: str) -> str:
    s = s.lower()
    s = re.sub(r"[_\-]+", " ", s)
    s = re.sub(r"[^a-z0-9]+", " ", s)
    return re.sub(r"\s+", " ", s).strip()


def safe_extract(zf: zipfile.ZipFile, dest: Path) -> None:
    root = dest.resolve()
    for member in zf.infolist():
        out = (dest / member.filename).resolve()
        if os.path.commonpath([str(root), str(out)]) != str(root):
            raise RuntimeError(f"Unsafe ZIP member path: {member.filename}")
    zf.extractall(dest)


def is_zip_bytes(data: bytes) -> bool:
    return len(data) >= 4 and data[:4] == b"PK\x03\x04"


def fetch(url: str, referer: str | None = None) -> tuple[bytes, str, str]:
    headers = {
        "User-Agent": (
            "Mozilla/5.0 (X11; Linux x86_64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/151 Safari/537.36"
        ),
        "Accept": "*/*",
    }
    if referer:
        headers["Referer"] = referer
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read(), r.geturl(), r.headers.get("Content-Type", "")


def html_unescape(s: str) -> str:
    return (
        s.replace("&amp;", "&")
         .replace("&quot;", '"')
         .replace("&#39;", "'")
    )


def download_asset(dest_zip: Path) -> Path:
    discovered = []
    try:
        page, final_url, _ = fetch(ASSET_PAGE)
        text = page.decode("utf-8", errors="ignore")
        for href in re.findall(r"href=[\"']([^\"']+)[\"']", text, re.I):
            if "/download/" in href.lower() or href.lower().endswith(".zip"):
                discovered.append(
                    urllib.parse.urljoin(final_url, html_unescape(href))
                )
    except Exception as exc:
        print(f"[info] Asset page could not be fetched automatically: {exc}")

    # Fallback patterns for current/legacy Resource hosts.
    candidates = discovered + [
        f"https://sounds.spriters-resource.com/download/{ASSET_ID}/",
        f"https://www.sounds-resource.com/download/{ASSET_ID}/",
        f"https://sounds-resource.com/download/{ASSET_ID}/",
        f"https://www.spriters-resource.com/download/{ASSET_ID}/",
    ]

    seen = set()
    for url in candidates:
        if url in seen:
            continue
        seen.add(url)
        try:
            print(f"[download] Trying {url}")
            data, _, ctype = fetch(url, referer=ASSET_PAGE)
            if is_zip_bytes(data):
                dest_zip.write_bytes(data)
                print(
                    f"[download] Saved {len(data)/1024/1024:.1f} MiB "
                    f"-> {dest_zip}"
                )
                return dest_zip
            print(
                f"[skip] Not a ZIP "
                f"({ctype or 'unknown content type'}, {len(data)} bytes)"
            )
        except Exception as exc:
            print(f"[skip] {exc}")

    raise RuntimeError(
        "\nThe Sounds Resource blocked or changed its scripted download endpoint.\n"
        "Download the asset once in your browser from:\n"
        f"  {ASSET_PAGE}\n\n"
        "Then rerun:\n"
        "  python build_simlish_peon.py --archive /path/to/downloaded.zip\n"
    )


def gather_audio(root: Path) -> list[Path]:
    return sorted(
        p for p in root.rglob("*")
        if p.is_file() and p.suffix.lower() in AUDIO_EXTS
    )


def alias_score(path: Path, alias: str) -> float:
    alias_n = normalize(alias)
    full_n = normalize(str(path))
    base_n = normalize(path.stem)

    if alias_n and alias_n in full_n:
        return 1000.0 + len(alias_n)

    seq = max(
        SequenceMatcher(None, alias_n, base_n).ratio(),
        SequenceMatcher(None, alias_n, full_n).ratio(),
    )
    at = set(alias_n.split())
    pt = set(full_n.split())
    overlap = len(at & pt) / max(1, len(at))
    return seq * 100.0 + overlap * 40.0


def choose_candidate(
    audio_files: list[Path],
    aliases: list[str],
    used: set[Path],
    *,
    min_score: float,
) -> tuple[Path | None, float, str | None]:
    best = None
    for p in audio_files:
        if p in used:
            continue
        for alias in aliases:
            score = alias_score(p, alias)
            if best is None or score > best[0]:
                best = (score, p, alias)
    if not best or best[0] < min_score:
        return None, (best[0] if best else 0.0), (best[2] if best else None)
    return best[1], best[0], best[2]


def top_candidates(
    audio_files: list[Path], aliases: list[str], used: set[Path], n: int = 5
):
    scored = []
    for p in audio_files:
        if p in used:
            continue
        score = max((alias_score(p, a) for a in aliases), default=0.0)
        scored.append((score, p))
    return sorted(scored, key=lambda x: x[0], reverse=True)[:n]


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def ffprobe_duration(path: Path) -> float | None:
    if not shutil.which("ffprobe"):
        return None
    try:
        out = subprocess.check_output(
            [
                "ffprobe", "-v", "error",
                "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1",
                str(path),
            ],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=10,
        ).strip()
        return float(out)
    except Exception:
        return None


@dataclass
class Selection:
    target_id: str
    phrase: str
    meaning: str
    source_file: str | None
    output_file: str | None
    match_type: str
    matched_alias: str | None
    match_score: float
    exact_phrase_name_match: bool
    bytes: int | None
    seconds: float | None
    warning: str | None


def build(archive: Path, out: Path, exact_only: bool = False) -> None:
    out = out.resolve()
    sounds_dir = out / "sounds"
    source_dir = out / "_source_extracted"

    if out.exists():
        shutil.rmtree(out)
    sounds_dir.mkdir(parents=True)
    source_dir.mkdir(parents=True)

    if archive.is_dir():
        shutil.copytree(archive, source_dir, dirs_exist_ok=True)
    else:
        if not zipfile.is_zipfile(archive):
            raise RuntimeError(f"Not a ZIP archive: {archive}")
        with zipfile.ZipFile(archive) as zf:
            safe_extract(zf, source_dir)

    audio_files = gather_audio(source_dir)
    if not audio_files:
        raise RuntimeError("No .wav/.mp3/.ogg files found in archive.")

    print(f"[scan] Found {len(audio_files)} audio files.")

    used: set[Path] = set()
    selections: dict[str, Selection] = {}

    for t in TARGETS:
        chosen = None
        score = 0.0
        alias = None
        match_type = "missing"

        chosen, score, alias = choose_candidate(
            audio_files, t["exact"], used, min_score=1000.0
        )
        if chosen:
            match_type = "exact-name"
        elif not exact_only and t["fallback"]:
            chosen, score, alias = choose_candidate(
                audio_files, t["fallback"], used, min_score=92.0
            )
            if chosen:
                match_type = "semantic-fallback"

        warning = None
        output_rel = None
        nbytes = None
        duration = None

        if chosen:
            used.add(chosen)
            ext = chosen.suffix.lower()
            output_name = f"{t['stem']}{ext}"
            output_path = sounds_dir / output_name
            shutil.copy2(chosen, output_path)
            output_rel = f"sounds/{output_name}"
            nbytes = output_path.stat().st_size
            duration = ffprobe_duration(output_path)

            warnings = []
            if nbytes > 1_000_000:
                warnings.append("OVER 1 MB CESP LIMIT")
            if duration is not None and not (0.7 <= duration <= 5.5):
                warnings.append(
                    f"duration {duration:.2f}s is outside preferred ~1-5s"
                )
            if match_type == "semantic-fallback":
                warnings.append(
                    "LISTEN: fallback is not proven to be the canonical phrase"
                )
            warning = "; ".join(warnings) or None

            print(
                f"[pick] {t['phrase']:<28} <- {chosen.name} "
                f"({match_type}, score {score:.1f})"
            )
        else:
            print(f"[MISS] {t['phrase']} ({t['id']})")
            aliases = t["exact"] + ([] if exact_only else t["fallback"])
            for cand_score, cand in top_candidates(
                audio_files, aliases, used, n=5
            ):
                print(
                    f"       {cand_score:6.1f}  "
                    f"{cand.relative_to(source_dir)}"
                )

        selections[t["id"]] = Selection(
            target_id=t["id"],
            phrase=t["phrase"],
            meaning=t["meaning"],
            source_file=(
                str(chosen.relative_to(source_dir)) if chosen else None
            ),
            output_file=output_rel,
            match_type=match_type,
            matched_alias=alias,
            match_score=round(score, 2),
            exact_phrase_name_match=(match_type == "exact-name"),
            bytes=nbytes,
            seconds=round(duration, 3) if duration is not None else None,
            warning=warning,
        )

    categories = {}
    for category, target_ids in CATEGORY_TARGETS.items():
        sounds = []
        seen_files = set()
        for target_id in target_ids:
            s = selections[target_id]
            if not s.output_file or s.output_file in seen_files:
                continue
            seen_files.add(s.output_file)
            fpath = out / s.output_file

            if s.exact_phrase_name_match:
                label = f"{s.phrase} — {s.meaning}"
            else:
                label = f"{s.meaning} (reviewed Bustin' Out speech clip)"

            sounds.append(
                {
                    "file": s.output_file,
                    "label": label,
                    "sha256": sha256(fpath),
                }
            )
        if sounds:
            categories[category] = {"sounds": sounds}

    manifest = {
        "cesp_version": "1.0",
        "name": "simlish-bustin-out",
        "display_name": "Simlish — Bustin' Out",
        "version": "0.1.0",
        "description": (
            "Compact fan sound pack using short voice clips from "
            "The Sims: Bustin' Out (PS2). Review selections before use."
        ),
        # No license field on purpose. These are copyrighted game assets;
        # do not invent an open-content license for them.
        "categories": categories,
    }
    (out / "openpeon.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    report_obj = {
        "source_asset": ASSET_PAGE,
        "source_asset_id": ASSET_ID,
        "note": (
            "exact-name = source filename/path itself contains the canonical "
            "phrase spelling. semantic-fallback = useful Bustin' Out speech "
            "event label; listen before assigning the canonical phrase name."
        ),
        "category_plan": CATEGORY_TARGETS,
        "category_descriptions": CATEGORY_DESCRIPTIONS,
        "selections": [asdict(selections[t["id"]]) for t in TARGETS],
    }
    (out / "selection_report.json").write_text(
        json.dumps(report_obj, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    rows = []
    for t in TARGETS:
        s = selections[t["id"]]
        status = (
            "✅ exact filename match"
            if s.match_type == "exact-name"
            else "🟡 REVIEW fallback"
            if s.match_type == "semantic-fallback"
            else "❌ missing"
        )
        audio = (
            f'<audio controls preload="none" '
            f'src="{html.escape(s.output_file)}"></audio>'
            if s.output_file
            else ""
        )
        rows.append(
            "<tr>"
            f"<td><strong>{html.escape(s.phrase)}</strong><br>"
            f"<small>{html.escape(s.meaning)}</small></td>"
            f"<td>{html.escape(status)}</td>"
            f"<td><code>{html.escape(s.source_file or '')}</code></td>"
            f"<td>{audio}</td>"
            f"<td>{html.escape(s.warning or '')}</td>"
            "</tr>"
        )

    review = """<!doctype html>
<meta charset="utf-8">
<title>Simlish Peon Pack Review</title>
<style>
body { font-family: system-ui,sans-serif; margin: 2rem; max-width: 1300px; }
table { border-collapse: collapse; width: 100%; }
td,th { border:1px solid #ccc; padding:.65rem; vertical-align:top; text-align:left; }
code { overflow-wrap:anywhere; }
small { color:#555; }
.notice { padding:1rem; background:#fff7d6; border:1px solid #ddc86a; }
</style>
<h1>Simlish Peon Pack Review</h1>
<p class="notice"><strong>Listen before publishing.</strong>
An “exact filename match” means the source path contained the canonical phrase
name. A yellow fallback only means its Bustin’ Out speech-event label fits the
hook; it does <em>not</em> prove the actor literally says the canonical phrase.</p>
<p>Source: <a href="{source}">{source}</a></p>
<table>
<thead><tr>
<th>Intended phrase</th><th>Match</th><th>Original source file</th>
<th>Listen</th><th>Warning</th>
</tr></thead>
<tbody>
{rows}
</tbody>
</table>
""".format(
        source=html.escape(ASSET_PAGE),
        rows="".join(rows),
    )
    (out / "REVIEW.html").write_text(review, encoding="utf-8")

    # Don't leave thousands of source files inside the finished pack.
    shutil.rmtree(source_dir)

    found = sum(1 for s in selections.values() if s.output_file)
    exact = sum(
        1 for s in selections.values() if s.exact_phrase_name_match
    )
    fallback = sum(
        1 for s in selections.values()
        if s.match_type == "semantic-fallback"
    )
    total_bytes = sum(
        (out / s.output_file).stat().st_size
        for s in selections.values()
        if s.output_file
    )

    print()
    print(f"[done] {out}")
    print(f"       selected: {found}/{len(TARGETS)} unique targets")
    print(f"       exact-name matches: {exact}")
    print(f"       fallbacks requiring listening: {fallback}")
    print(f"       audio total: {total_bytes/1024/1024:.2f} MiB")
    print(f"       review: {out / 'REVIEW.html'}")
    print(f"       manifest: {out / 'openpeon.json'}")
    if total_bytes > 50_000_000:
        print("[WARN] Pack exceeds CESP 50 MB total limit.")


def list_archive(archive: Path) -> None:
    with tempfile.TemporaryDirectory(prefix="simlish-list-") as td:
        root = Path(td)
        if archive.is_dir():
            audio = gather_audio(archive)
            base = archive
        else:
            with zipfile.ZipFile(archive) as zf:
                safe_extract(zf, root)
            audio = gather_audio(root)
            base = root

        for p in audio:
            print(p.relative_to(base))
        print(f"\n{len(audio)} audio files")


def main() -> int:
    ap = argparse.ArgumentParser(
        description=(
            "Build a compact Simlish OpenPeon pack from "
            "The Sims: Bustin' Out PS2 audio."
        )
    )
    ap.add_argument(
        "--archive",
        type=Path,
        help=(
            "Already-downloaded ZIP (or extracted directory). "
            "Use this if scripted download is blocked."
        ),
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=Path("simlish-peon"),
        help="Output pack directory (default: simlish-peon)",
    )
    ap.add_argument(
        "--exact-only",
        action="store_true",
        help=(
            "Only accept canonical phrase names found in source filenames; "
            "do not use semantic fallbacks."
        ),
    )
    ap.add_argument(
        "--list",
        action="store_true",
        help="List audio filenames in --archive and exit.",
    )
    args = ap.parse_args()

    try:
        if args.list:
            if not args.archive:
                ap.error("--list requires --archive")
            list_archive(args.archive.expanduser().resolve())
            return 0

        if args.archive:
            archive = args.archive.expanduser().resolve()
        else:
            cache = Path(".simlish-cache")
            cache.mkdir(exist_ok=True)
            archive = download_asset(
                cache / f"bustin-out-{ASSET_ID}.zip"
            )

        build(archive, args.out, exact_only=args.exact_only)
        return 0
    except KeyboardInterrupt:
        print("\nCancelled.", file=sys.stderr)
        return 130
    except Exception as exc:
        print(f"\nERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
