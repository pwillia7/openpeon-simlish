#!/usr/bin/env bash
set -euo pipefail

# Simlish phrase-first audition set (v3.1)
# ----------------------------------
# This is NOT a peon pack builder.
# It only downloads a small, organized source set to audition.
#
# Goal:
#   1) Real, clean named Simlish where we can verify it.
#   2) Authentic spoken game assets for finding the remaining hook sounds.
#   3) A couple optional iconic Sims UI sounds.
#
# Requirements:
#   curl, unzip, yt-dlp, ffmpeg
#
# Install on Debian/Ubuntu:
#   sudo apt install curl unzip ffmpeg
#   pipx install yt-dlp
#
# Run:
#   chmod +x download_simlish_phrase_candidates_v3.sh
#   ./download_simlish_phrase_candidates_v3.sh
#
# Optional output dir:
#   ./download_simlish_phrase_candidates_v3.sh ~/Downloads/simlish-audition

ROOT="${1:-simlish-audition}"
ROOT="$(mkdir -p "$ROOT" && cd "$ROOT" && pwd)"

VERIFIED="$ROOT/01-verified-phrases"
DAG="$ROOT/02-dag-dag-candidates"
SPEECH="$ROOT/03-authentic-spoken-to-audition"
SFX="$ROOT/04-optional-sims-sfx"
TRIM="$ROOT/05-good-but-needs-trim"
TMP="$ROOT/.tmp"

mkdir -p \
  "$VERIFIED/sul-sul" \
  "$DAG" \
  "$SPEECH" \
  "$SFX" \
  "$TRIM" \
  "$TMP"

need () {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

need curl
need unzip
need yt-dlp
need ffmpeg

echo
echo "== 1/5: Clean, directly-extracted Sims 3 'Sul Sul' greetings =="

# ModTheSims attachment from TS3 Sound Tool thread.
# Author explicitly says these are the standard Sul Sul greetings exported
# from the game for Female Voice 1-3 and Male Voice 1-3.
SUL_ZIP="$TMP/ts3-sul-sul.zip"
curl -L --fail --retry 3 \
  -o "$SUL_ZIP" \
  "https://chii.modthesims.info/getfile.php?file=2130342"

# Extract MP3s only. Keep original names (e.g. sulsul_af1.mp3) so provenance
# remains obvious.
unzip -j -o "$SUL_ZIP" '*.mp3' -d "$VERIFIED/sul-sul" >/dev/null

echo "Extracted:"
find "$VERIFIED/sul-sul" -maxdepth 1 -type f -printf '  %f\n' | sort

grab101 () {
  local filename="$1"
  local url="$2"
  local outdir="$3"

  echo "  $filename"
  yt-dlp \
    --no-playlist \
    --quiet \
    --no-warnings \
    -x \
    --audio-format mp3 \
    -o "$outdir/${filename}.%(ext)s" \
    "$url"
}

grab_section () {
  local filename="$1"
  local section="$2"
  local url="$3"

  local start="${section%-*}"
  local end="${section#*-}"
  local fullbase="$TMP/${filename}-full"
  local fullfile="$fullbase.mp3"

  echo "  $filename  [$section]"

  # Download the full audio first. This avoids ffmpeg having to seek directly
  # against YouTube's remote/adaptive stream, which can fail with exit code 8.
  yt-dlp \
    --no-playlist \
    --quiet \
    --no-warnings \
    -x \
    --audio-format mp3 \
    --force-overwrites \
    -o "${fullbase}.%(ext)s" \
    "$url"

  if [[ ! -f "$fullfile" ]]; then
    echo "Expected downloaded audio not found: $fullfile" >&2
    return 1
  fi

  # Then trim from a normal local MP3.
  ffmpeg \
    -hide_banner \
    -loglevel error \
    -y \
    -ss "$start" \
    -to "$end" \
    -i "$fullfile" \
    -vn \
    -codec:a libmp3lame \
    -q:a 2 \
    "$DAG/${filename}.mp3"

  rm -f "$fullfile"
}

echo
echo "== 2/5: Actual 'Dag Dag' candidates from Sims gameplay =="

# These timestamps were identified in Sims community references as audible
# Dag Dag moments. Keep a few seconds around each phrase rather than trying
# to make a frame-perfect cut blindly. After listening, we can trim the best
# one down to ~1-2 sec.
grab_section \
  "dag-dag-ts3-candidate-01" \
  "13-17" \
  "https://www.youtube.com/watch?v=pUw6FnTqP8Q"

grab_section \
  "dag-dag-ts3-candidate-02" \
  "42-47" \
  "https://www.youtube.com/watch?v=c379Giun-Co"

echo
echo "== 3/5: Authentic Sims 3 Mobile SPOKEN Simlish candidates =="

# These are uploaded game assets from EA's 2009 Sims 3 Mobile.
# They are intentionally named by their REAL asset labels, not by guessed
# Simlish translations. Each is about 5 sec and should contain actual speech.
#
# We only grab six: two conversational/positive and two angry voices split
# across male/female, enough to hunt for short 1-3 second clauses without
# downloading a giant corpus.

grab101 \
  "ts3mobile-female0-convo0" \
  "https://www.101soundboards.com/sounds/32932785-49-sfx-female0-convo0" \
  "$SPEECH"

grab101 \
  "ts3mobile-female0-happy0" \
  "https://www.101soundboards.com/sounds/32932759-53-sfx-female0-happy0" \
  "$SPEECH"

grab101 \
  "ts3mobile-female1-angry0" \
  "https://www.101soundboards.com/sounds/32932786-57-sfx-female1-angry0" \
  "$SPEECH"

grab101 \
  "ts3mobile-male0-convo0" \
  "https://www.101soundboards.com/sounds/32932742-60-sfx-male0-convo0" \
  "$SPEECH"

grab101 \
  "ts3mobile-male0-happy0" \
  "https://www.101soundboards.com/sounds/32932772-64-sfx-male0-happy0" \
  "$SPEECH"

grab101 \
  "ts3mobile-male1-angry0" \
  "https://www.101soundboards.com/sounds/32932789-68-sfx-male1-angry0" \
  "$SPEECH"

echo
echo "== 4/5: Two optional, short, authentic Sims UI sounds =="

# These are just fillers if we ultimately want 1-2 non-verbal hooks.
# Do NOT let them dominate the final pack.
grab101 \
  "ts3mobile-minigame-success" \
  "https://www.101soundboards.com/sounds/32932791-24-minigame-success" \
  "$SFX"

grab101 \
  "ts3mobile-wish-fulfilled" \
  "https://www.101soundboards.com/sounds/32932729-46-wish-fufilled" \
  "$SFX"

echo
echo "== 5/5: One known-good goodbye source that needs trimming =="

# You already auditioned this and liked the actual "Bye!" utterance, but the
# full source is ~12 sec. It is isolated here so it cannot accidentally become
# a notification sound before trimming.
grab101 \
  "bustin-out-angry-05-bye-TRIM-ME" \
  "https://www.101soundboards.com/sounds/54149831-speech-part-1-a-h-angry-05-bye" \
  "$TRIM"

cat > "$ROOT/AUDITION.txt" <<'EOF'
SIMLISH PHRASE-FIRST AUDITION SET
=================================

This folder is intentionally NOT a finished peon pack.

The point of this pass is to stop guessing based on labels and listen to a
small number of authentic source files.

1) 01-verified-phrases/sul-sul/
--------------------------------
These are the highest-confidence files in the whole set.

Source:
  ModTheSims TS3 Sound Tool thread, attachment vo_soc_callovera.zip

The tool author says these MP3s are the STANDARD SUL SUL GREETINGS exported
from The Sims 3, covering Female Voice 1-3 and Male Voice 1-3.

AUDITION:
  Pick the best 2 voices.
  We want clear ~1-second "Sul Sul!" clips with no ring/music/noise.

Likely final hook:
  session.start


2) 02-dag-dag-candidates/
-------------------------
These are short excerpts around community-identified "Dag Dag" moments.

AUDITION:
  Find the clearest actual "Dag Dag".
  Note the exact start/end if the excerpt still needs tightening.

Likely final hook:
  session.end


3) 03-authentic-spoken-to-audition/
-----------------------------------
These are REAL Sims 3 Mobile voice assets, not karate grunts mislabeled as
phrases. They are around five seconds each and contain conversational,
happy, or angry Sim speech.

Do NOT assume they say any of the named dictionary phrases below.

Listen for SHORT self-contained clauses (~1-3 sec) that sound great as pings.
If one is good, note:
  filename
  start timestamp
  end timestamp
  emotional meaning (positive / annoyed / attention / etc.)
  what it sounds like phonetically, if obvious

HIGH-VALUE PHRASES WE ARE STILL HUNTING
---------------------------------------
From the supplied Simlish phrase list:

  Yibs
    commonly "yes"
    great for task.acknowledge / task.progress

  Badeesh / Vadish
    commonly "thanks"
    great for task.acknowledge or task.complete

  Ooh Be Gah
    "very good!"
    great for task.complete

  Whippna Choba Dog!
    "this is cool!"
    great for task.complete / task.progress

  Choo wagga choo choo! / Chee waga choochoo!
    route-blocked complaint / "something is in the way"
    almost perfect for task.error

  Sass Awrful
    "that's awful!"
    good for task.error

  Gerb Woof Em
    "come here"
    good for input.required

  Sul Sul! Plerg Majah Bliff?
    "hello! can I do something else?"
    potentially excellent for input.required

  Oh Feebee Lay!
    hunger phrase
    perfect joke for resource.limit

  Blursh! Meshaloob! Blursh!
    "excuse me / get out of my way"
    good for user.spam

  Dag Dag
    goodbye
    session.end

RULE:
  Do not rename a random voice asset to one of these phrases unless we
  actually hear that phrase. Semantic use is fine; fake transcription isn't.


4) 04-optional-sims-sfx/
------------------------
Only two non-spoken fillers:
  - Minigame Success (~2 sec)
  - Wish Fulfilled (~3 sec)

These can fill a completion/progress slot if needed, but spoken Simlish should
be the majority of the final pack.


5) 05-good-but-needs-trim/
--------------------------
Bustin' Out "Angry 05 - Bye!"

You already liked the actual goodbye utterance, but the full file is way too
long. Keep only if we trim the useful ~1-2 sec "Bye!" portion.


TARGET FINAL PACK
=================
Aim for ~10-14 UNIQUE files total, reused where useful.

Ideal mix:
  ~8-10 spoken Simlish
  ~2-3 iconic nonverbal Sims sounds MAX

Each peon category can still have ~2 choices through reuse.

Provisional semantic map:
  session.start       -> 2x clean Sul Sul
  task.acknowledge    -> Yibs / Vadish or short positive speech
  task.complete       -> Ooh Be Gah / Whippna Choba Dog / success SFX
  task.error          -> Choo wagga... / Sass Awrful / short angry speech
  input.required      -> Gerb Woof Em / Plerg Majah Bliff / attention speech
  resource.limit      -> Oh Feebee Lay / short frustrated speech
  user.spam           -> Blursh Meshaloob / short angry speech
  session.end         -> Dag Dag / trimmed Bye
  task.progress       -> reuse positive acknowledgement/completion speech
EOF

rm -rf "$TMP"

echo
echo "============================================================"
echo "Downloaded audition set to:"
echo "  $ROOT"
echo
echo "Start with:"
echo "  $VERIFIED/sul-sul"
echo
echo "Then listen to:"
echo "  $DAG"
echo "  $SPEECH"
echo
echo "Notes:"
echo "  $ROOT/AUDITION.txt"
echo "============================================================"
