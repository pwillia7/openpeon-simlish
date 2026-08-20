#!/usr/bin/env bash
# Local CESP v1.0 sanity checks for this pack.
# Pure shell + python3 stdlib: no project dependencies.
#
# Checks (spec sections in brackets):
#   - manifest parses, required fields present, cesp_version is "1.0"   [2.1]
#   - every referenced file exists                                      [3.1]
#   - no unreferenced files left in sounds/
#   - each audio file <= 1 MB, total pack <= 50 MB                      [4.2]
#   - filenames match [a-zA-Z0-9._-]+                                   [4.3]
#   - audio magic bytes are MP3 / WAV / OGG                             [4.4]
#   - declared sha256 matches the file on disk                          [2.3]
#   - all six core categories are populated                             [1.1]
#
# Optional: schema validation, if `jsonschema` is importable and
# spec/openpeon.schema.json (or $CESP_SCHEMA) is available.

set -euo pipefail
cd "$(dirname "$0")/.."
exec python3 - "$@" <<'PY'
import hashlib, json, os, re, sys

FAIL = []
OK = []
def ok(m): OK.append(m); print(f"  ok    {m}")
def bad(m): FAIL.append(m); print(f"  FAIL  {m}")

root = os.getcwd()
man_path = os.path.join(root, "openpeon.json")
print(f"CESP v1.0 pack check: {root}\n")

try:
    manifest = json.load(open(man_path, encoding="utf-8"))
except Exception as e:
    print(f"  FAIL  openpeon.json does not parse: {e}")
    sys.exit(1)
ok("openpeon.json parses")

REQUIRED = ["cesp_version", "name", "display_name", "version", "categories"]
missing = [f for f in REQUIRED if f not in manifest]
(ok if not missing else bad)(
    "required manifest fields present" if not missing else f"missing required fields: {missing}")
(ok if manifest.get("cesp_version") == "1.0" else bad)(f'cesp_version == "1.0" (got {manifest.get("cesp_version")!r})')
(ok if re.fullmatch(r"[a-z0-9][a-z0-9_-]*", manifest.get("name", "")) else bad)(f'name is a valid identifier: {manifest.get("name")!r}')
(ok if re.fullmatch(r"\d+\.\d+\.\d+", manifest.get("version", "")) else bad)(f'version is semver: {manifest.get("version")!r}')

CORE = ["session.start", "task.acknowledge", "task.complete",
        "task.error", "input.required", "resource.limit"]
VALID_CATS = set(CORE) | {"session.end", "task.progress", "user.spam"}
cats = manifest.get("categories", {})

for c in sorted(set(cats) - VALID_CATS):
    bad(f"unknown category name: {c}")
for c in CORE:
    n = len(cats.get(c, {}).get("sounds", []))
    (ok if n else bad)(f"core category {c}: {n} sound(s)")
for c in sorted(set(cats) & {"session.end", "task.progress", "user.spam"}):
    ok(f"extended category {c}: {len(cats[c]['sounds'])} sound(s)")

MAGIC = [(b"ID3", "mp3"), (b"\xff\xfb", "mp3"), (b"\xff\xf3", "mp3"),
         (b"\xff\xf2", "mp3"), (b"RIFF", "wav"), (b"OggS", "ogg")]
referenced, total = {}, 0
for cat, body in cats.items():
    for entry in body.get("sounds", []):
        for field in ("file", "label"):
            if field not in entry:
                bad(f"{cat}: sound entry missing required '{field}'")
        rel = entry.get("file", "")
        referenced.setdefault(rel, []).append(cat)

print()
for rel, used_in in sorted(referenced.items()):
    path = os.path.join(root, rel)
    if ".." in rel.split("/") or rel.startswith("/"):
        bad(f"{rel}: path escapes pack root"); continue
    if not re.fullmatch(r"[a-zA-Z0-9._/-]+", rel):
        bad(f"{rel}: illegal characters in path")
    if not re.fullmatch(r"[a-zA-Z0-9._-]+", os.path.basename(rel)):
        bad(f"{rel}: illegal characters in filename")
    if not os.path.isfile(path):
        bad(f"{rel}: referenced file does not exist"); continue
    size = os.path.getsize(path)
    total += size
    (ok if size <= 1024 * 1024 else bad)(f"{rel}: {size/1024:.1f} KB (limit 1 MB), used by {len(used_in)} categor{'y' if len(used_in)==1 else 'ies'}")
    head = open(path, "rb").read(4)
    if not any(head.startswith(sig) for sig, _ in MAGIC):
        bad(f"{rel}: not a valid MP3/WAV/OGG header ({head.hex()})")
    digest = hashlib.sha256(open(path, "rb").read()).hexdigest()
    for cat in used_in:
        for entry in cats[cat]["sounds"]:
            if entry.get("file") == rel and "sha256" in entry and entry["sha256"] != digest:
                bad(f"{rel}: sha256 mismatch in {cat}")

print()
(ok if total <= 50 * 1024 * 1024 else bad)(f"total referenced audio: {total/1024:.1f} KB (limit 50 MB)")

sounds_dir = os.path.join(root, "sounds")
on_disk = {f"sounds/{f}" for f in os.listdir(sounds_dir)} if os.path.isdir(sounds_dir) else set()
orphans = sorted(on_disk - set(referenced))
(ok if not orphans else bad)("no unreferenced files in sounds/" if not orphans else f"unreferenced files in sounds/: {orphans}")
ok(f"{len(referenced)} unique audio files across {len(cats)} categories")

schema_path = os.environ.get("CESP_SCHEMA", os.path.join(root, "spec", "openpeon.schema.json"))
print()
if os.path.isfile(schema_path):
    try:
        import jsonschema
        jsonschema.validate(manifest, json.load(open(schema_path, encoding="utf-8")))
        ok(f"manifest validates against {schema_path}")
    except ImportError:
        print(f"  skip  jsonschema not installed; schema validation skipped")
    except Exception as e:
        bad(f"schema validation: {str(e).splitlines()[0]}")
else:
    print(f"  skip  no schema at {schema_path} (set CESP_SCHEMA to validate against the CESP v1.0 schema)")

print(f"\n{len(OK)} passed, {len(FAIL)} failed")
sys.exit(1 if FAIL else 0)
PY
