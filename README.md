# Simlish — a CESP / OpenPeon sound pack

An unofficial fan-made Simlish sound pack for coding events: a Sim reacting to your session
while you work. **Unofficial and not affiliated with or endorsed by Electronic Arts or Maxis.**

It follows the [CESP v1.0](https://github.com/PeonPing/openpeon) sound pack specification
(`openpeon.json` + `sounds/`) and works with any CESP player, including
[peon-ping](https://github.com/PeonPing/openpeon) for Claude Code.

## What's in it

Twenty-two clips, nineteen of them **spoken Simlish**: six directly-extracted Sims 3 "Sul Sul"
greetings (three female voices, three male), twelve authentic Sims 3 Mobile voice clips in
conversational, happy, and irritated registers across both voices, and a "Dag Dag" farewell. Two
Sims 3 Mobile UI stings round out `task.complete`. Clips run 0.6–4.0 s and are loudness-matched
to −20.4 LUFS, so nothing jumps out mid-session.

The pack scores **GOLD** on the OpenPeon registry's audio quality gate (0 blocks, 0 warnings).

Only the Sul Sul clips carry a verified Simlish phrase; the other voice clips are labelled by
register rather than given invented transcriptions, and the stings are labelled as non-verbal.
Provenance for every file is in [`SOURCES.md`](SOURCES.md).

## Event coverage

Sounds are reused across categories rather than duplicated on disk. Every category offers at
least three choices except `session.end`, which has the single farewell clip.

| Category | Sounds |
|---|---|
| `session.start` | Sul Sul ×6 — three female voices, three male |
| `task.acknowledge` | Conversational ×2 + Sul Sul ×2 — the greetings double as short upbeat acknowledgements |
| `task.progress` | Conversational ×2 + happy female |
| `task.complete` | Happy ×2 + minigame success, wish fulfilled |
| `task.error` | Irritated ×3 |
| `input.required` | Conversational ×2 + Sul Sul |
| `resource.limit` | Irritated ×3 |
| `user.spam` | Irritated ×3 |
| `session.end` | Dag Dag |

**All nine CESP categories are covered** — the six core ones plus the extended `task.progress`,
`user.spam`, and `session.end`.

The three irritated categories share a pool of four clips, since that register is the only one
that fits them. `session.end` has one clip. Widening either needs new source audio, not a
remapping — see [`TODO_AUDIO.md`](TODO_AUDIO.md).

## Validate

```sh
./scripts/validate-pack.sh        # structure, sizes, hashes, coverage
./scripts/preview-session.sh      # hear it as a simulated Claude Code session
```

Checks file existence, per-file (1 MB) and total (50 MB) size limits, audio magic bytes,
filename characters, SHA-256 agreement with the manifest, category coverage, and that no
unreferenced audio is sitting in `sounds/`. To also validate the manifest against the upstream
JSON Schema, point it at a copy of `spec/openpeon.schema.json` from `PeonPing/openpeon` (needs
`jsonschema`):

```sh
CESP_SCHEMA=/path/to/openpeon.schema.json ./scripts/validate-pack.sh
```

## Install and use

With peon-ping installed:

```sh
peon packs install-local .     # install this directory as a pack
peon packs use simlish         # make it the active pack
peon preview session.start     # hear a category
```

Any other CESP v1.0 player can consume the pack directly — it is just `openpeon.json` plus
`sounds/`.

## Status

v0.3.0, on local trial, not yet submitted to the PeonPing registry. It clears every registry
requirement I can check locally — schema, file limits, magic bytes, hashes, and the audio
quality gate at GOLD. The runbook and a filled-in draft registry entry are in
[`SUBMISSION.md`](SUBMISSION.md); what remains is the trial itself.

## Not in the pack

`simlish-audition-v3_2/` holds the raw, uncurated downloads (including the 11.7-second angry
speech bank). It is git-ignored and is not part of the published pack.
