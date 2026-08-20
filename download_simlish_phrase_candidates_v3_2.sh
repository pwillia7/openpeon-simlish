#!/usr/bin/env bash
set -euo pipefail

# Simlish phrase-first audition set v3.2
#
# IMPORTANT:
# - No YouTube dependency.
# - The ModTheSims Sul Sul ZIP has already been confirmed working by the user.
# - 101Soundboards individual-download via yt-dlp has already worked in the
#   user's earlier audition pass.
# - This script only downloads source material. It does NOT pretend random
#   clips are exact named Simlish phrases.
#
# Requirements:
#   curl, unzip, yt-dlp
#
# Usage:
#   chmod +x download_simlish_phrase_candidates_v3_2.sh
#   ./download_simlish_phrase_candidates_v3_2.sh
#
# Optional output dir:
#   ./download_simlish_phrase_candidates_v3_2.sh ~/Downloads/simlish-audition

ROOT="${1:-simlish-audition-v3_2}"
ROOT="$(mkdir -p "$ROOT" && cd "$ROOT" && pwd)"

VERIFIED="$ROOT/01-verified-sul-sul"
SPEECH="$ROOT/02-authentic-spoken-simlish"
GOODBYE="$ROOT/03-goodbye-needs-trim"
SFX="$ROOT/04-optional-sims-sfx"
TMP="$ROOT/.tmp"

mkdir -p "$VERIFIED" "$SPEECH" "$GOODBYE" "$SFX" "$TMP"

need () {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

need curl
need unzip
need yt-dlp

echo
echo "== 1/4: Directly-extracted Sims 3 Sul Sul greetings =="

SUL_ZIP="$TMP/ts3-sul-sul.zip"

curl -L --fail --retry 3 \
  -o "$SUL_ZIP" \
  "https://chii.modthesims.info/getfile.php?file=2130342"

# Fail loudly if the response is not actually a ZIP.
if ! unzip -t "$SUL_ZIP" >/dev/null 2>&1; then
  echo "ERROR: ModTheSims response was not a valid ZIP." >&2
  file "$SUL_ZIP" >&2 || true
  exit 1
fi

unzip -j -o "$SUL_ZIP" '*.mp3' -d "$VERIFIED" >/dev/null

COUNT="$(find "$VERIFIED" -maxdepth 1 -type f -name '*.mp3' | wc -l)"
if [[ "$COUNT" -lt 6 ]]; then
  echo "ERROR: Expected at least 6 Sul Sul MP3s, found $COUNT." >&2
  exit 1
fi

echo "Extracted:"
find "$VERIFIED" -maxdepth 1 -type f -name '*.mp3' -printf '  %f\n' | sort

grab101 () {
  local filename="$1"
  local url="$2"
  local outdir="$3"

  echo "  $filename"

  yt-dlp \
    --no-playlist \
    --no-warnings \
    -x \
    --audio-format mp3 \
    --force-overwrites \
    -o "$outdir/${filename}.%(ext)s" \
    "$url"

  # Validate that yt-dlp really produced an MP3-like output file.
  if [[ ! -f "$outdir/${filename}.mp3" ]]; then
    echo "ERROR: 101Soundboards download did not produce:" >&2
    echo "  $outdir/${filename}.mp3" >&2
    exit 1
  fi
}

echo
echo "== 2/4: Authentic spoken Sims 3 Mobile voice assets =="

# These keep their real asset labels. We are NOT claiming they say a specific
# dictionary phrase until they have been auditioned by ear.

grab101 \
  "female0-convo0" \
  "https://www.101soundboards.com/sounds/32932785-49-sfx-female0-convo0" \
  "$SPEECH"

grab101 \
  "female0-happy0" \
  "https://www.101soundboards.com/sounds/32932759-53-sfx-female0-happy0" \
  "$SPEECH"

grab101 \
  "female1-angry0" \
  "https://www.101soundboards.com/sounds/32932786-57-sfx-female1-angry0" \
  "$SPEECH"

grab101 \
  "male0-convo0" \
  "https://www.101soundboards.com/sounds/32932742-60-sfx-male0-convo0" \
  "$SPEECH"

grab101 \
  "male0-happy0" \
  "https://www.101soundboards.com/sounds/32932772-64-sfx-male0-happy0" \
  "$SPEECH"

grab101 \
  "male1-angry0" \
  "https://www.101soundboards.com/sounds/32932789-68-sfx-male1-angry0" \
  "$SPEECH"

echo
echo "== 3/4: Known-good Bustin' Out goodbye source =="

# User has already auditioned this source and confirmed the spoken "Bye!" is
# good. The full source is ~12 seconds, so it is deliberately NOT put in the
# usable sounds folder. We will trim the exact good utterance after audition.
grab101 \
  "bustin-out-angry-05-bye-TRIM-ME" \
  "https://www.101soundboards.com/sounds/54149831-speech-part-1-a-h-angry-05-bye" \
  "$GOODBYE"

echo
echo "== 4/4: Two optional Sims 3 Mobile UI sounds =="

grab101 \
  "minigame-success" \
  "https://www.101soundboards.com/sounds/32932791-24-minigame-success" \
  "$SFX"

grab101 \
  "wish-fulfilled" \
  "https://www.101soundboards.com/sounds/32932729-46-wish-fufilled" \
  "$SFX"

cat > "$ROOT/AUDITION.txt" <<'EOF'
SIMLISH AUDITION SET v3.2
=========================

WHAT IS VERIFIED
----------------
01-verified-sul-sul/
  These six files are directly extracted Sims 3 standard "Sul Sul" greetings.
  Pick the best 2-3 voices for session.start.

03-goodbye-needs-trim/
  The source contains the good "Bye!" utterance already auditioned by us,
  but the full source is much too long for a ping. Do not use untrimmed.

WHAT IS AUTHENTIC BUT NOT TRANSCRIBED
-------------------------------------
02-authentic-spoken-simlish/
  These are Sims 3 Mobile voice assets with their real game-style labels:
    female0-convo0
    female0-happy0
    female1-angry0
    male0-convo0
    male0-happy0
    male1-angry0

  Listen for short 1-3 second self-contained spoken Simlish chunks.
  Do NOT rename one to "Vadish", "Yibs", etc. unless we actually hear it.

PHRASE HIT LIST
---------------
We still want clean actual examples of:

  Dag Dag                    goodbye
  Yibs / Yibsy               yes / yep
  Vadish / Badeesh           thanks
  Ooh Be Gah                 very good
  Whippna Choba Dog          this is cool
  Choo/Chee wagga choo choo  obstruction / something in the way
  Sass Awrful                that's awful
  Gerb Woof Em               come here
  Plerg Majah Bliff          can I do something else?
  Oh Feebee Lay              hunger
  Blursh / Meshaloob         excuse me / get out of my way
  Nooboo                     baby

TARGET FINAL MIX
----------------
Roughly 10-14 unique sounds total:
  8-10 actual spoken Simlish
  2-3 Sims UI/nonverbal sounds maximum

We will reuse good spoken clips across peon hook categories instead of padding
the pack with weak grunts.
EOF

rm -rf "$TMP"

echo
echo "Done:"
echo "  $ROOT"
echo
echo "Start by auditioning:"
echo "  $VERIFIED"
echo "  $SPEECH"
echo "  $GOODBYE"
