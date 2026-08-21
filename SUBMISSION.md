# Submitting this pack to the PeonPing registry

Status: **not submitted.** The pack is installed locally and on trial. Everything below is
prepared; when the trial ends it is roughly ten minutes of work.

Sources of truth, in precedence order (they disagree with each other in places, and the registry
repo wins):

- <https://github.com/PeonPing/registry> — `CONTRIBUTING.md`, `schema/registry-v1.schema.json`,
  `.github/scripts/quality-check.py`. **Authoritative.**
- <https://openpeon.com/create> — the guided walkthrough. Correct on audio guidance; its
  registry-entry shape is less current than the registry's own docs.
- `PeonPing/openpeon` `docs/registry-design.md` — **stale.** Describes `packs/<name>/registry.json`
  and a nested `source` object. The live registry uses a flat entry in `index.json`. Ignore it.

## Where we stand against the guidance

| Requirement | Source | Status |
|---|---|---|
| Format `.wav` / `.mp3` / `.ogg` | create | ✅ 15/15 MP3, all `audio/mpeg` under `file --mime-type` |
| ≤1 MB per file, ≤50 MB total | create + spec | ✅ largest 48.6 KB, 366 KB total |
| Filename charset | create + spec | ✅ |
| Clips 1–5 s | create | ⚠️ 13/15 in band; `dag-dag.mp3` 0.72 s and `sfx-minigame-success.mp3` 0.83 s sit just under. Both well clear of the 0.1 s block. |
| 2–3 sounds per category | create | ⚠️ met everywhere except `session.end`, which has **one** clip |
| `sha256` on every sound | spec §10 | ✅ 15/15 |
| `author.github` | spec §10 | ✅ `pwillia7` |
| `license` | spec §10 | ✅ `fair-use` — see below |
| Repo named `openpeon-*` | create | ✅ `pwillia7/openpeon-simlish` |
| `LICENSE` file in repo | registry CONTRIBUTING ("recommended") | ❌ deliberately absent — see below |
| Audio quality gate | registry CI | ✅ **GOLD**, 0 blocks, 0 warnings |

### On `license: "fair-use"`

Earlier this was the blocker: declaring an SPDX license over commercial Sims audio would be a
claim we cannot back. Checking the 350 live registry entries resolved it — `fair-use` is the
second most common value in the registry (104 packs), behind `CC-BY-NC-4.0` (191). It is not an
SPDX identifier, and the registry schema does not require one; it accepts any string.

So the manifest now says `fair-use`, which is an honest description of the situation rather than
a licence grant. There is still **no `LICENSE` file**, because there is no licence to reproduce.
If you would rather match the larger `CC-BY-NC-4.0` cohort, that is a one-line change — but note
those packs are making a claim over Valve and Blizzard audio that is no better supported than
ours would be.

### The one thing still unresolved: `language`

`language` is **required** by `schema/registry-v1.schema.json`, with pattern
`^[a-z]{2}(-[A-Z]{2})?$`. Simlish is a constructed language with no ISO 639-1 code, so **no
valid value describes this pack.** The manifest omits the field (CESP allows that); the registry
entry cannot.

The registry is entirely `en`/`ja`/`zh`/`ru`/etc. — no constructed-language precedent. Options:

1. **Ask the maintainers** in the PR, or open an issue first. Best path: it is their schema, a
   fan-Simlish pack is a reasonable edge case, and the answer becomes precedent.
2. **Put `en`** — defensible on the grounds that every *label* and all metadata are English even
   though no clip is. This contradicts the original instruction for this pack ("do not set
   language to en, Simlish is not English"), so it needs an explicit decision, not a default.
3. **Don't submit.** The pack installs fine from this repo via `peon packs install-local`.

Leave `language` as `TODO` in the draft below until this is settled.

## Execute: the submission runbook

**1. Re-verify** (both must be clean; the second is the registry's own gate, run against the
same thresholds CI uses):

```sh
./scripts/validate-pack.sh
curl -sO https://raw.githubusercontent.com/PeonPing/registry/main/.github/scripts/quality-check.py
python3 quality-check.py .          # expect: Blocks 0 | Warnings 0 | Verdict GOLD
```

**2. Settle `language`**, and re-confirm `license` is still what you want.

**3. Fill the `dag-dag.mp3` provenance row in `SOURCES.md`** — it is still blank, and a public
registry listing invites exactly that question.

**4. Tag and push.** The registry pins an immutable ref, so tag only the tested tree:

```sh
git tag v0.2.1 && git push origin v0.2.1
```

**5. Recompute the entry values** — any audio or manifest change invalidates all three:

```sh
sha256sum openpeon.json                      # -> manifest_sha256
python3 -c "import json,os;m=json.load(open('openpeon.json'));f={s['file'] for c in m['categories'].values() for s in c['sounds']};print('sounds',len(f),'bytes',sum(os.path.getsize(x) for x in f)+os.path.getsize('openpeon.json'))"
```

**6. Fork `PeonPing/registry`**, add the entry to the `packs` array in `index.json`,
**in alphabetical order by `name`** (between the existing entries either side of `simlish`), and
open a PR. CI clones this repo at the tag, revalidates the manifest against the CESP schema,
re-checks magic bytes and sizes, recomputes every SHA-256, verifies `manifest_sha256`, checks
name uniqueness, and runs the audio quality gate. Then a maintainer reviews.

### Draft entry

Values current as of pack v0.2.1. `trust_tier` is `community` per CONTRIBUTING — CI recomputes
it from the GitHub account anyway, and it is a recommendation to the reviewer, not a claim.
`quality` is assigned by the gate; do not set it yourself.

```json
{
  "name": "simlish",
  "display_name": "Simlish",
  "version": "0.2.1",
  "description": "An unofficial fan-made Simlish sound pack for coding events.",
  "author": { "name": "pwillia7", "github": "pwillia7" },
  "trust_tier": "community",
  "categories": [
    "session.start", "task.acknowledge", "task.progress", "task.complete",
    "task.error", "input.required", "resource.limit", "user.spam", "session.end"
  ],
  "language": "TODO — see above, this is the open decision",
  "license": "fair-use",
  "sound_count": 15,
  "total_size_bytes": 365765,
  "source_repo": "pwillia7/openpeon-simlish",
  "source_ref": "v0.2.1",
  "source_path": ".",
  "manifest_sha256": "16a1d2739d261af81537d4f36c0796590cdd739fd13754573fd10ecf467db41b",
  "tags": ["gaming", "the-sims", "simlish", "voice", "fan-made"],
  "preview_sounds": ["sul-sul-female.mp3", "simlish-happy-male.mp3"],
  "added": "TODO — submission date, YYYY-MM-DD",
  "updated": "TODO — same"
}
```

## Updating later

Push changes, tag a new version, bump `version`/`source_ref`/`manifest_sha256`/`updated` in the
registry entry, open another PR. Registry entries are immutable per version.

## What to watch during the trial

- Whether `session.start`'s six Sul Sul voices feel varied or repetitive in practice.
- Whether the two UI stings in `task.complete` wear out next to the spoken clips.
- Whether the irritated pair grates at `task.error` + `resource.limit` + `user.spam` frequency —
  it is the same two files across three categories.
- Relative loudness of `dag-dag.mp3` (48 kHz stereo) against the rest (22–32 kHz mono). The gate
  measures pack spread at 9.4 LU, inside the 15 LU GOLD bar, but ears beat meters.
- Whether `session.end`'s single clip needs a second voice to meet the 2–3 per category guidance.
