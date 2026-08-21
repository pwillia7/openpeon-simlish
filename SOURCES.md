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

### Weaker provenance — the farewell

| Final file | Original | Game / source | Source page | Phrase identified? |
|---|---|---|---|---|
| `sounds/dag-dag.mp3` | `dag-dag.mp3` | **The Sims 4**, captured from gameplay footage — not a direct asset rip | https://www.youtube.com/watch?v=QZNBgpNbvG4 — *"Sims 4 funny moment: Dag Dag... Uh Uh"* | **Partly.** "Dag Dag" is a documented Simlish farewell and the uploader names it in the video title, but we did not verify it against a game asset the way we did Sul Sul. |

This is the one clip that does not come from the v3.2 audition batch, and its provenance is
materially weaker than everything else here. Three caveats worth stating plainly:

- **It is a screen capture, not an extracted asset.** Every other clip comes from a game-file rip
  (ModTheSims) or an asset-hosting site (101soundboards). This one is audio lifted from a YouTube
  video of someone playing, so it carries whatever the recording and YouTube's encoding added.
  That is the source of the background noise discussed below, and why no filter removes it.
- **It is Sims 4.** Everything else is Sims 3 or Sims 3 Mobile, so this is a different voice cast
  from the rest of the pack.
- **The phrase rests on the uploader's title**, not on our own identification.

Extracted with `yt-dlp` from 3.25–6.25 s of that video, then silence-trimmed and normalised to
−18 LUFS at capture time; this pack applied a further −1.5 dB of linear gain to bring it to the
pack target, so it has been through two normalisation passes (both linear — no compression).

A cleaner `Dag Dag` from a direct asset rip would improve the pack and is tracked in
`TODO_AUDIO.md`.

Labels follow the same rule as filenames: only the Sul Sul clips carry a Simlish phrase, and
`dag-dag` carries one on the contributor's word. Everything else is labelled by register —
never invented as "Vadish", "Yibs", or similar.

## Processing

Raw downloads live in `simlish-audition-v3_2/` (git-ignored, never published). Every clip derives
from that batch except `dag-dag.mp3`, which was captured separately (see above).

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
  `dag-dag` at 128 kbps, 48 kHz, downmixed from stereo to mono for consistency with the rest (it
  had already been encoded once at capture, so it is the pack's one two-generation file).
  Every clip is a single lossy generation from the original download — never a re-encode of a
  re-encode. 96 kbps clears the registry quality gate's 64 kbps floor and exceeds every source's
  own bitrate, so the container is not the limiting factor.
- **No denoising.** `dag-dag` carries audible background noise. Five filter chains were
  auditioned (band-limiting, two FFT denoise strengths, non-local-means); none improved it,
  because the noise sits inside the speech band and the clip has no noise-only region to profile.
  It ships unprocessed rather than damaged.

Acquisition is reproducible via `download_simlish_phrase_candidates_v3_2.sh`, which records the
exact URLs above. `dag-dag.mp3` is the exception: it was captured separately with `yt-dlp` from
the YouTube source listed above.
