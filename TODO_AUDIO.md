# Audio TODO

v0.3.0 ships nineteen clips of authentic spoken Simlish (plus two UI stings), but only
**"Sul Sul"** is a phrase we independently verified — "Dag Dag" is taken on the contributor's
word. Everything else is honest-but-generic conversational, happy, or irritated speech.
The next revision should close that gap.

## Phrase hit list

Clean, short (1–3 s) examples of these are the highest-value additions:

| Phrase | Meaning | Best fit |
|---|---|---|
| Yibs / Yibsy | yes / yep | `task.acknowledge` |
| Vadish / Badeesh | thanks | `task.acknowledge` |
| Ooh Be Gah | very good | `task.complete` |
| Whippna Choba Dog | this is cool | `task.complete` |
| Choo / Chee wagga choo choo | obstruction, something is in the way | `task.error` |
| Sass Awrful | that's awful | `task.error` |
| Gerb Woof Em | come here | `input.required` |
| Plerg Majah Bliff | can I do something else? | `input.required` |
| Oh Feebee Lay | hunger | `resource.limit` |
| Blursh / Meshaloob | excuse me / get out of my way | `user.spam` |
| Nooboo | baby | — |

Naming rule stays in force: a clip only gets a phrase label once someone has actually heard the
phrase in it. Contextual asset names ("happy0", "angry0") are not evidence of specific words.

## Known work items

1. **Replace `dag-dag.mp3` with a direct asset rip.** Provenance is now recorded (a YouTube
   capture of Sims 4 gameplay — see `SOURCES.md`), but it remains the weakest source in the pack:
   a screen capture rather than an extracted asset, from a different game and voice cast than
   everything else. It carries audible background noise that survives filtering — five chains
   were auditioned (band-limit, two FFT denoise strengths, non-local-means) and none helped,
   because the noise is baked into the recording and sits inside the speech band. A "Dag Dag"
   pulled from Sims 3 game files would fix the noise, match the rest of the cast, and let
   `session.end` carry more than one clip.
2. **The Bustin' Out source is a dead end for goodbyes.**
   `simlish-audition-v3_2/03-goodbye-needs-trim/bustin-out-angry-05-bye-TRIM-ME.mp3` is the
   game's *angry* speech bank: 11.67 s holding roughly ten separate assets separated by silence,
   every one of them delivered angrily. Auditioned and rejected — an angry farewell is wrong for
   signing off a session, no matter which chunk gets trimmed out. Find a neutral or warm goodbye
   instead — which `dag-dag.mp3` now supplies. (The 9–11 s region holds the clearest utterances,
   if it is ever revisited: a strong one at 9.94–10.42 s and the file's loudest at
   11.21–11.67 s.)
3. **Prefer speech over SFX.** The two UI stings in `task.complete` are the pack's whole
   non-verbal budget. Future versions should grow by adding recognizable spoken Simlish, not
   more grunts, stings, and UI blips.
4. **Widen the irritated pool.** `task.error`, `resource.limit`, and `user.spam` share four
   clips, all split from `female1-angry0` and `male1-angry0` — the pack's entire irritated
   inventory. Splitting bought variety but not new material; more angry and attention-getting
   spoken Simlish is the highest-value addition after the phrase list above.
5. **Source new audio, do not recycle the earlier passes.** `simlish-peon-source/` and
   `simlish-peon-source-v2/` are abandoned earlier attempts built from The Sims: Bustin' Out
   grunts and situational barks. They are kept only as history and are **out of scope** for this
   pack — v0.1.0 draws exclusively from the v3.2 audition batch, and future versions should
   extend it with a fresh curated download of real spoken Simlish, not by dredging those.
   (One useful note salvaged from that pass: its `hiya` clips are **not** greetings — they
   turned out to be karate/action sounds.)

## Splitting

The six Sims 3 Mobile assets each held several separate utterances, and splitting them at the
gaps took the pack from 6 speech clips to 13 (see `SOURCES.md` → Processing). That lever is now
spent: `simlish-happy-male` and `simlish-angry-female` have no interior silence left to split on,
and every other source is already fully divided. Further variety has to come from new audio.
