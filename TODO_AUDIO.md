# Audio TODO

v0.2.0 ships thirteen clips of authentic spoken Simlish (plus two UI stings), but only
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

1. **Record where `dag-dag.mp3` came from.** It was supplied directly rather than through the
   audition downloader, so `SOURCES.md` has an empty provenance row: game, rip, and source page
   are all unknown, and the "Dag Dag" identification is the contributor's. This is the one
   outstanding blocker on publishing the pack anywhere public. A second farewell voice would
   also be welcome — `session.end` has only one clip.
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
4. **Widen the irritated categories.** `task.error`, `resource.limit`, and `user.spam` have only
   two choices each, because `female1-angry0` and `male1-angry0` are the pack's entire irritated
   inventory. `input.required` and `task.acknowledge` are likewise capped at the two
   conversational clips. More angry/attention-getting spoken Simlish is the single highest-value
   addition after the phrase list above.
5. **Source new audio, do not recycle the earlier passes.** `simlish-peon-source/` and
   `simlish-peon-source-v2/` are abandoned earlier attempts built from The Sims: Bustin' Out
   grunts and situational barks. They are kept only as history and are **out of scope** for this
   pack — v0.1.0 draws exclusively from the v3.2 audition batch, and future versions should
   extend it with a fresh curated download of real spoken Simlish, not by dredging those.
   (One useful note salvaged from that pass: its `hiya` clips are **not** greetings — they
   turned out to be karate/action sounds.)
