# Simlish — a CESP / OpenPeon sound pack

An unofficial fan-made Simlish sound pack for coding events: a Sim reacting to your session
while you work. **Unofficial and not affiliated with or endorsed by Electronic Arts or Maxis.**

It follows the [CESP v1.0](https://github.com/PeonPing/openpeon) sound pack specification
(`openpeon.json` + `sounds/`) and works with any CESP player, including
[peon-ping](https://github.com/PeonPing/openpeon) for Claude Code.

## What's in it

Fifteen clips, thirteen of them **spoken Simlish**: six directly-extracted Sims 3 "Sul Sul"
greetings (three female voices, three male), six authentic Sims 3 Mobile voice assets in
conversational, happy, and irritated registers, each with a female and a male voice, and a
"Dag Dag" farewell. Two Sims 3 Mobile UI stings round out `task.complete`. Clips run 0.7–4.0 s.
The pack scores **GOLD** on the OpenPeon registry's audio quality gate (0 blocks, 0 warnings).

Only the Sul Sul clips are labelled with an actual Simlish phrase, because that is the only
phrase we can verify. The other voice clips are labelled by register rather than given invented
transcriptions, and the two stings are labelled as non-verbal. Provenance for every file is in
[`SOURCES.md`](SOURCES.md).

## Event coverage

Sounds are reused across categories rather than duplicated on disk, which is why fifteen files
cover all nine categories.

| Category | Sounds |
|---|---|
| `session.start` | Sul Sul — three female voices, three male |
| `task.acknowledge` | Conversational — female, male |
| `task.progress` | Conversational — female, male; happy female |
| `task.complete` | Happy — female, male; minigame success, wish fulfilled |
| `task.error` | Irritated — female, male |
| `input.required` | Conversational — female, male |
| `resource.limit` | Irritated — female, male |
| `user.spam` | Irritated — female, male |
| `session.end` | Dag Dag |

**All nine CESP categories are covered** — the six core ones plus the extended `task.progress`,
`user.spam`, and `session.end`.

`task.error`, `resource.limit`, and `user.spam` sit at two choices each because the irritated
register is the only one that fits them and we have exactly two irritated clips; `session.end`
has a single farewell. Widening those needs new source audio from a future audition batch, not a
remapping — see [`TODO_AUDIO.md`](TODO_AUDIO.md).

## Validate

```sh
./scripts/validate-pack.sh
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

v0.2.1, on local trial, not yet submitted to the PeonPing registry. It clears every registry
requirement I can check locally — schema, file limits, magic bytes, hashes, and the audio
quality gate at GOLD. One decision is outstanding: the registry entry requires a BCP-47
`language`, and Simlish has no valid code. The runbook, the draft registry entry, and that
decision are in [`SUBMISSION.md`](SUBMISSION.md).

## Not in the pack

`simlish-audition-v3_2/` holds the raw, uncurated downloads (including the 11.7-second angry
speech bank). It is git-ignored and is not part of the published pack.
