# Shipping this pack to the OpenPeon registry

Status: **not submitted.** The pack is installed locally and under trial. This file is the
runbook for when the trial ends, plus the one unresolved blocker.

## Blocker: the registry requires a license, and we do not have one to give

CESP v1.0 §10 lists the extra requirements for registry submission:

| Requirement | Status |
|---|---|
| `sha256` for every sound entry | ✅ all 15 |
| `author.github` | ✅ `pwillia7` |
| All audio passes format validation | ✅ 15/15 `audio/mpeg`, each ≤1 MB, 247 KB total |
| `license` | ❌ **not provided** |

Every clip is commercial game audio from The Sims. We cannot substantiate a license for it, so
`openpeon.json` deliberately has no `license` field and the repo has no `LICENSE` file — stating
one would be a claim we cannot back. The registry entry format also has a required `license`
field.

This is a decision for a human, not something to paper over. The options:

1. **Ask the registry maintainers** what they expect for fan packs built on game audio. Several
   packs already in the registry (`glados`, `sc_kerrigan`) declare `CC-BY-NC-4.0` over Valve and
   Blizzard audio, which is the same unsubstantiated claim — so there may be an established
   convention worth following, or at least a maintainer opinion.
2. **Follow that convention** and declare `CC-BY-NC-4.0`, understanding it describes our
   curation work rather than any right to the underlying recordings.
3. **Don't submit.** The pack works perfectly as a local/manual install from this repo; the
   registry is optional distribution, not a requirement.

Do not pick one of these on the pack author's behalf.

## Second gap: `dag-dag.mp3` has no provenance

`SOURCES.md` has an empty row for it — game, rip, and source page are all unknown, and the
"Dag Dag" identification came from the contributor rather than from us. It is the only clip in
the pack labelled with a phrase we did not verify. Fill that row in before submitting; a public
registry entry invites exactly the question we can't currently answer.

## Also unresolved: `language`

The registry entry format has a `language` field. Simlish is a constructed language with no
BCP-47 tag, and the CESP schema's pattern (`^[a-z]{2,3}(-[A-Z][a-z]{3})?(-[A-Z]{2})?$`) admits
no private-use value, so our manifest omits it. Ask the maintainers what belongs there — do not
set `en`, because the pack contains no English.

## Runbook, once the above are settled

```sh
./scripts/validate-pack.sh              # must be green
git tag v0.2.0 && git push origin v0.2.0   # registry pins an immutable tag
```

Then fork <https://github.com/PeonPing/registry>, add `packs/simlish/registry.json`, and open a
PR. Registry CI clones this repo at the pinned tag, re-validates the manifest against the schema,
re-checks every file's magic bytes and size, and recomputes all SHA-256s — so re-run
`validate-pack.sh` first and expect no surprises.

Draft entry (regenerate `manifest_sha256`, `total_size_bytes`, and `sound_count` if anything in
the pack changes during the trial — the current values are for the working tree as committed):

```json
{
  "name": "simlish",
  "display_name": "Simlish",
  "version": "0.2.0",
  "description": "An unofficial fan-made Simlish sound pack for coding events.",
  "author": { "name": "pwillia7", "github": "pwillia7" },
  "source": { "type": "github", "repo": "pwillia7/openpeon-simlish", "ref": "v0.2.0" },
  "manifest_sha256": "8064d3c38a13dd95e99169432b883f037bf7e90709d2a1fe89235dafbbc3bdef",
  "trust_tier": "community",
  "categories": [
    "session.start", "task.acknowledge", "task.progress", "task.complete",
    "task.error", "input.required", "resource.limit", "user.spam", "session.end"
  ],
  "license": "TODO — see the blocker above",
  "language": "TODO — see above",
  "total_size_bytes": 253248,
  "sound_count": 15,
  "tags": ["gaming", "the-sims", "simlish", "voice", "fan-made"],
  "added": "TODO",
  "updated": "TODO"
}
```

`trust_tier` is a CI recommendation, not something we assert — the pipeline computes it from the
GitHub account and a maintainer reviews regardless.

## What to watch for during the trial

- Whether `session.start`'s six Sul Sul voices feel varied or repetitive in practice.
- Whether the two UI stings in `task.complete` wear out next to the spoken clips.
- Whether the irritated pair is grating at `task.error` + `resource.limit` + `user.spam`
  frequency — it is the same two files across three categories.
- Relative loudness: `dag-dag.mp3` is 48 kHz stereo while everything else is 22–32 kHz mono.
