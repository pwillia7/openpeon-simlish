# Sources & Provenance

This pack is an **unofficial, fan-made** collection distributed from
<https://github.com/pwillia7/openpeon-simlish>. It is **not affiliated with, endorsed by, or
sponsored by Electronic Arts or Maxis.** *The Sims* and Simlish are properties of their
respective owners.

The audio originates from commercial Sims game assets redistributed by third-party community
sites. We make **no claim of ownership** over that audio and **no claim about its licensing
status** — we cannot substantiate one, so we do not assert one. The manifest declares
`"license": "fair-use"`, which describes the situation rather than granting anything, and there
is no `LICENSE` file because there is no licence to reproduce. Treat this as personal,
non-commercial fan use.

If you hold rights in any of this audio and want it taken down, open an issue and it will be
removed.

## Final files

All 22 files are mono MP3, loudness-matched to −20.4 LUFS. "Phrase identified?" states whether
we know what is actually being said, as opposed to knowing only the clip's emotional or
contextual function.

### Verified phrase — Sims 3 "Sul Sul" greetings

Six distinct recordings (confirmed distinct by SHA-256, duration, and level), all from the same
ModTheSims attachment: `https://chii.modthesims.info/getfile.php?file=2130342`, a set of
directly-extracted Sims 3 Sul Sul greetings. **Yes** — "Sul Sul" (hello) is a standard,
documented Simlish greeting.

| Final file | Original |
|---|---|
| `sounds/sul-sul-female.mp3` | `sulsul_af1.mp3` |
| `sounds/sul-sul-female-2.mp3` | `sulsul_af2.mp3` |
| `sounds/sul-sul-female-3.mp3` | `sulsul_af3.mp3` |
| `sounds/sul-sul-male.mp3` | `sulsul_am1.mp3` |
| `sounds/sul-sul-male-2.mp3` | `sulsul_am2.mp3` |
| `sounds/sul-sul-male-3.mp3` | `sulsul_am3.mp3` |

### Contextual only — Sims 3 Mobile voice assets

Authentic spoken Simlish. The asset names describe the *situation* ("convo", "happy", "angry"),
not the words, so **no phrase is identified** for any of these. Each source contained several
distinct utterances separated by measured silence; the numbered files below are those
utterances, split apart (see Processing).

| Final file | Original | Source page |
|---|---|---|
| `sounds/simlish-convo-female-1.mp3` (+`-2`, `-3`) | `female0-convo0.mp3` | https://www.101soundboards.com/sounds/32932785-49-sfx-female0-convo0 |
| `sounds/simlish-convo-male-1.mp3` (+`-2`, `-3`) | `male0-convo0.mp3` | https://www.101soundboards.com/sounds/32932742-60-sfx-male0-convo0 |
| `sounds/simlish-happy-female-1.mp3` (+`-2`) | `female0-happy0.mp3` | https://www.101soundboards.com/sounds/32932759-53-sfx-female0-happy0 |
| `sounds/simlish-happy-male.mp3` | `male0-happy0.mp3` | https://www.101soundboards.com/sounds/32932772-64-sfx-male0-happy0 |
| `sounds/simlish-angry-female.mp3` | `female1-angry0.mp3` | https://www.101soundboards.com/sounds/32932786-57-sfx-female1-angry0 |
| `sounds/simlish-angry-male-1.mp3` (+`-2`, `-3`) | `male1-angry0.mp3` | https://www.101soundboards.com/sounds/32932789-68-sfx-male1-angry0 |

### Non-verbal — Sims 3 Mobile UI stings

| Final file | Original | Source page |
|---|---|---|
| `sounds/sfx-minigame-success.mp3` | `minigame-success.mp3` | https://www.101soundboards.com/sounds/32932791-24-minigame-success |
| `sounds/sfx-wish-fulfilled.mp3` | `wish-fulfilled.mp3` | https://www.101soundboards.com/sounds/32932729-46-wish-fufilled |

### ⚠️ Provenance gap

| Final file | Original | Source | Phrase identified? |
|---|---|---|---|
| `sounds/dag-dag.mp3` | `dag-dag.mp3` | **Unrecorded.** Supplied directly by the pack author, not by the audition downloader. Game, rip, and source page all unknown. | **Claimed, not verified.** "Dag Dag" (goodbye) is the contributor's identification. |

This row must be filled in before the pack is submitted to the registry.

Labels follow the same rule as filenames: only the Sul Sul clips carry a Simlish phrase, and
`dag-dag` carries one on the contributor's word. Everything else is labelled by register —
never invented as "Vadish", "Yibs", or similar.

## Processing

Raw downloads live in `simlish-audition-v3_2/` (git-ignored, never published). Every clip in the
pack derives from that batch and nothing else.

- **Splitting.** Six of the Sims 3 Mobile assets each contained several separate Simlish
  utterances with genuine gaps between them (0.22–0.64 s of silence at −45 dB). Those were split
  into 13 individual clips of 0.63–1.84 s, which both suits notification use better than the
  original ~4 s files and gives each category more choices. Splits fall inside measured silence
  with 40 ms of pre-roll and 60 ms of tail, so no attack or decay is clipped, and no cut lands
  mid-utterance.
- **Trimming.** Genuine leading and trailing silence removed, same padding. The largest was
  `male1-angry0`'s 1.39 s of leading digital silence. `minigame-success` had 663 ms of trailing
  dead air, above the registry gate's 500 ms threshold; its audible content ends at 0.64 s and is
  untouched.
- **Loudness.** Every clip is gain-matched to **−20.4 LUFS** with a −1.5 dBTP ceiling. This is
  linear gain only — no compression, limiting, or EQ. Pack loudness spread went from 9.4 LU to
  0.1 LU, which stops any one clip jumping out. `dag-dag` came down 1.5 dB; the Sul Suls came up
  3–6 dB.
- **Encoding.** LAME 96 kbps CBR mono at each source's native rate (22.05 or 32 kHz);
  `dag-dag` at 128 kbps, 48 kHz, downmixed from stereo to mono for consistency with the rest.
  Every clip is a single lossy generation from the original download — never a re-encode of a
  re-encode. 96 kbps clears the registry quality gate's 64 kbps floor and exceeds every source's
  own bitrate, so the container is not the limiting factor.
- **No denoising.** `dag-dag` carries audible background noise. Five filter chains were
  auditioned (band-limiting, two FFT denoise strengths, non-local-means); none improved it,
  because the noise sits inside the speech band and the clip has no noise-only region to profile.
  It ships unprocessed rather than damaged.

Acquisition is reproducible via `download_simlish_phrase_candidates_v3_2.sh`, which records the
exact URLs above. `dag-dag.mp3` is the exception — it was not downloaded by that script.
