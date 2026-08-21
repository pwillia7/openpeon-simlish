# Sources & Provenance

This pack is an **unofficial, fan-made** collection. It is **not affiliated with, endorsed by,
or sponsored by Electronic Arts or Maxis**. *The Sims* and Simlish are properties of their
respective owners.

The audio in `sounds/` originates from commercial Sims game assets that were redistributed by
third-party community sites. We make **no claim of ownership** over that audio and we make **no
claim about its licensing status** — we cannot substantiate one, so we do not assert one. The
manifest therefore carries no `license` field. Treat this pack as personal, non-commercial fan
use; do not redistribute it as if it were licensed material. This is why `openpeon.json` carries
no `license` field and the repository has no `LICENSE` file — see `SUBMISSION.md`, where that
omission is the open blocker on registry submission.

If you hold rights in any of this audio and want it taken down, open an issue on the repository
and it will be removed.

## Final files

Every file below is mono MP3. "Phrase identified?" states whether we actually know what is
being said, as opposed to knowing only the emotional/contextual function of the clip. The two
`sfx-` files are non-verbal UI stings and have nothing to transcribe.

| Final file | Original filename | Game / source | Source page | Phrase identified? |
|---|---|---|---|---|
| `sounds/sul-sul-female.mp3` | `sulsul_af1.mp3` | The Sims 3 (extracted greeting assets) | ModTheSims attachment `https://chii.modthesims.info/getfile.php?file=2130342` | **Yes** — "Sul Sul" (hello), a standard, documented Simlish greeting. The upload is a set of directly-extracted Sul Sul greetings. |
| `sounds/sul-sul-female-2.mp3` | `sulsul_af2.mp3` | The Sims 3 (extracted greeting assets) | (same attachment) | **Yes** — "Sul Sul", different female voice. |
| `sounds/sul-sul-female-3.mp3` | `sulsul_af3.mp3` | The Sims 3 (extracted greeting assets) | (same attachment) | **Yes** — "Sul Sul", different female voice. |
| `sounds/sul-sul-male.mp3` | `sulsul_am1.mp3` | The Sims 3 (extracted greeting assets) | ModTheSims attachment `https://chii.modthesims.info/getfile.php?file=2130342` | **Yes** — "Sul Sul" (hello). |
| `sounds/sul-sul-male-2.mp3` | `sulsul_am2.mp3` | The Sims 3 (extracted greeting assets) | (same attachment) | **Yes** — "Sul Sul", different male voice. |
| `sounds/sul-sul-male-3.mp3` | `sulsul_am3.mp3` | The Sims 3 (extracted greeting assets) | (same attachment) | **Yes** — "Sul Sul", different male voice. |
| `sounds/simlish-convo-female.mp3` | `female0-convo0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932785-49-sfx-female0-convo0 | No — contextual only. Authentic spoken Simlish; the asset name says "conversation", not which words. |
| `sounds/simlish-convo-male.mp3` | `male0-convo0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932742-60-sfx-male0-convo0 | No — contextual only. |
| `sounds/simlish-happy-female.mp3` | `female0-happy0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932759-53-sfx-female0-happy0 | No — contextual only ("happy"). |
| `sounds/simlish-happy-male.mp3` | `male0-happy0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932772-64-sfx-male0-happy0 | No — contextual only ("happy"). |
| `sounds/simlish-angry-female.mp3` | `female1-angry0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932786-57-sfx-female1-angry0 | No — contextual only ("angry"). |
| `sounds/simlish-angry-male.mp3` | `male1-angry0.mp3` | The Sims 3 Mobile (voice asset) | https://www.101soundboards.com/sounds/32932789-68-sfx-male1-angry0 | No — contextual only ("angry"). |
| `sounds/sfx-minigame-success.mp3` | `minigame-success.mp3` | The Sims 3 Mobile (UI sound) | https://www.101soundboards.com/sounds/32932791-24-minigame-success | N/A — non-verbal UI sting. |
| `sounds/sfx-wish-fulfilled.mp3` | `wish-fulfilled.mp3` | The Sims 3 Mobile (UI sound) | https://www.101soundboards.com/sounds/32932729-46-wish-fufilled | N/A — non-verbal UI sting. |
| `sounds/dag-dag.mp3` | `dag-dag.mp3` | **⚠️ Unrecorded.** Supplied directly by the pack author rather than through the audition downloader. | **⚠️ Unknown — must be filled in before submission** | **Claimed, not verified.** "Dag Dag" (goodbye) is the contributor's identification; we did not confirm it the way we confirmed Sul Sul. |

Labels in `openpeon.json` follow the same rule: only the two Sul Sul clips are labelled with a
Simlish phrase. The other six voice clips are labelled by voice and register
("Conversational / Happy / Irritated Simlish"), never invented as "Vadish", "Yibs", etc. The two
UI stings are labelled as such so they are never mistaken for speech.

## Processing applied

Raw downloads live in `simlish-audition-v3_2/` (git-ignored, never published).

- **Sul Sul clips** — byte-for-byte copies of the extracted assets, renamed only. No edit. All
  six are distinct recordings (verified by SHA-256 and by differing duration/peak level), so
  `session.start` rotates through six voices rather than repeating one take.
- **The six Sims 3 Mobile clips** — the 101soundboards downloads carried an embedded cover-art
  image stream; that stream was dropped, and genuine leading (and, for two files, trailing)
  silence was trimmed with a ~40 ms pre-roll before the first speech onset. Peak level is
  unchanged from the source in every case, so no speech onset was clipped. Nothing was cut
  from the middle of an utterance, and no clip was shortened to hit a duration target. Files
  were re-encoded (LAME 96 kbps CBR, 22.05 kHz mono, matching the source rate) so the trim
  points are sample-accurate rather than MP3-frame-rounded. Each is a single lossy generation
  from the original download, not a re-encode of a re-encode. 96 kbps is comfortably above the
  registry quality gate's 64 kbps floor and above every source's own bitrate, so the container
  is not the limiting factor.
- The most significant trim is `simlish-angry-male.mp3`, whose source began with 1.39 s of
  digital silence — unacceptable lead-in for a notification.
- **The two UI stings** — cover-art stream dropped, audio stream copied byte-for-byte, no
  re-encode. `wish-fulfilled` is otherwise untouched. `minigame-success` had 663 ms of trailing
  dead air, which the registry quality gate flags above 500 ms, so its tail was frame-copied off
  at 0.80 s; the audible content ends at 0.64 s and is untouched.
- **`dag-dag.mp3`** — copied byte-for-byte as supplied (0.72 s, 48 kHz stereo; the rest of the
  pack is mono, which players handle fine). No trim, no re-encode. It has no leading or trailing
  silence and its level sits inside the pack's existing range. **Its provenance is a gap:** the
  game, rip, and source page are unknown to us, and the "Dag Dag" identification is the
  contributor's, not something we verified. Fill this row in before the pack goes anywhere
  public.

## Downloaded but deliberately excluded

| Source file | Source page | Why excluded |
|---|---|---|
| `bustin-out-angry-05-bye-TRIM-ME.mp3` | https://www.101soundboards.com/sounds/54149831-speech-part-1-a-h-angry-05-bye | The Sims: Bustin' Out. This is the game's **angry** speech bank (11.67 s, a concatenation of ~10 separate assets separated by silence). Every goodbye in it is delivered in an angry register, which is wrong for a session farewell — so no trim of it was used. `session.end` is omitted in v0.1.0. |

Acquisition is reproducible via `download_simlish_phrase_candidates_v3_2.sh`, which records the
exact URLs above.
