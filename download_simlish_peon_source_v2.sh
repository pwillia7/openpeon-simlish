#!/usr/bin/env bash
set -euo pipefail

# Curated short Sims / Bustin' Out voice clips for a future peon-ping pack.
# v2: avoids long clips, censor bleeps, and misleading "Hiya!" karate sounds.
#
# Requires yt-dlp:
#   pipx install yt-dlp
#
# Usage:
#   ./download_simlish_peon_source_v2.sh
#   ./download_simlish_peon_source_v2.sh my-folder

command -v yt-dlp >/dev/null 2>&1 || {
  echo "yt-dlp is required. Install with: pipx install yt-dlp" >&2
  exit 1
}

ROOT="${1:-simlish-peon-source-v2}"
SOUNDS="$ROOT/sounds"
TRIM="$ROOT/needs-trim"
mkdir -p "$SOUNDS" "$TRIM"

YTDLP=(yt-dlp --no-playlist --quiet --no-warnings)

grab () {
  local outdir="$1"
  local filename="$2"
  local url="$3"
  echo "Downloading $filename ..."
  "${YTDLP[@]}" -o "$outdir/${filename}.%(ext)s" "$url"
}

# ---------------------------------------------------------------------------
# SESSION START
# Exact, recognizable Simlish "Sul Sul" + a very short attention/greeting bark.
# NOTE: Sul Sul comes from the general Sims board; the rest are Bustin' Out PS2.
# ---------------------------------------------------------------------------
grab "$SOUNDS" "session-start-sul-sul" \
  "https://www.101soundboards.com/sounds/24124628-sul-sul"

grab "$SOUNDS" "session-start-hey-01" \
  "https://www.101soundboards.com/sounds/54148567-speech-part-2-h-o-hey-01-hae"

# ---------------------------------------------------------------------------
# TASK ACKNOWLEDGE — short affirmative barks, 1 sec each
# ---------------------------------------------------------------------------
grab "$SOUNDS" "task-ack-heeeeey-yup-10" \
  "https://www.101soundboards.com/sounds/54148550-speech-part-2-h-o-heeeeey-yup-10-yep"

grab "$SOUNDS" "task-ack-heeeeey-yup-11" \
  "https://www.101soundboards.com/sounds/54148552-speech-part-2-h-o-heeeeey-yup-11-yeah"

# ---------------------------------------------------------------------------
# TASK COMPLETE — short positive/success barks
# ---------------------------------------------------------------------------
grab "$SOUNDS" "task-complete-ahah-02" \
  "https://www.101soundboards.com/sounds/54149751-speech-part-1-a-h-ahah-02-this-one-is-so-overused-in-game-aha"

grab "$SOUNDS" "task-complete-rah-01" \
  "https://www.101soundboards.com/sounds/54156129-speech-part-3-o-z-rah-01-right"

# ---------------------------------------------------------------------------
# TASK ERROR — short negative reactions; NO long angry-cursing / censor bleeps
# ---------------------------------------------------------------------------
grab "$SOUNDS" "task-error-annoyed-01" \
  "https://www.101soundboards.com/sounds/54150016-speech-part-1-a-h-annoyed-01-oh-uh-uh"

grab "$SOUNDS" "task-error-boo-09" \
  "https://www.101soundboards.com/sounds/54150225-speech-part-1-a-h-boo-09-boo"

# ---------------------------------------------------------------------------
# INPUT REQUIRED — short "hey / pardon" attention sounds
# session-start-hey-01 can also be reused here by the eventual pack.
# ---------------------------------------------------------------------------
grab "$SOUNDS" "input-required-pardon-e-01" \
  "https://www.101soundboards.com/sounds/54155985-speech-part-3-o-z-pardon-e-01-party"

# ---------------------------------------------------------------------------
# RESOURCE LIMIT — short depleted / frustrated sounds
# ---------------------------------------------------------------------------
grab "$SOUNDS" "resource-limit-hmph-02" \
  "https://www.101soundboards.com/sounds/54148586-speech-part-2-h-o-hmph-02-hmph"

grab "$SOUNDS" "resource-limit-huff-01" \
  "https://www.101soundboards.com/sounds/54148635-speech-part-2-h-o-huff-01-huh"

# ---------------------------------------------------------------------------
# USER SPAM — irritation, but short and without censor bleeps
# task-error-annoyed-01 can be reused as the second choice.
# ---------------------------------------------------------------------------
grab "$SOUNDS" "user-spam-annoyed-sigh-01" \
  "https://www.101soundboards.com/sounds/54150029-speech-part-1-a-h-annoyed-sigh-01-ah"

# ---------------------------------------------------------------------------
# SESSION END — immediately usable short "done" sound
# ---------------------------------------------------------------------------
grab "$SOUNDS" "session-end-phew-01" \
  "https://www.101soundboards.com/sounds/54156009-speech-part-3-o-z-phew-01-phew"

# This one is GOOD according to listening feedback, but the source is ~12 sec.
# Download separately so it cannot accidentally become a 12-second notification.
# Trim ONLY the actual short "Bye!" utterance to ~1–2 sec, then move it into
# sounds/session-end-bye.mp3 before building the final pack.
grab "$TRIM" "session-end-angry-05-BYE-TRIM-ME" \
  "https://www.101soundboards.com/sounds/54149831-speech-part-1-a-h-angry-05-bye"

cat > "$ROOT/MAPPING.txt" <<'EOF'
SIMLISH PEON SOURCE MAPPING — V2
================================

Selection rule:
- Prefer ~1–3 second clips.
- No long performances.
- No censor bleeps.
- No "Hiya!" clips (those turned out to be karate/action sounds).
- Reuse strong clips across categories instead of bloating the pack.

session.start
  1. sounds/session-start-sul-sul.mp3
     Exact recognizable "Sul Sul" greeting.
  2. sounds/session-start-hey-01.mp3
     Very short greeting/attention bark.

task.acknowledge
  1. sounds/task-ack-heeeeey-yup-10.mp3
  2. sounds/task-ack-heeeeey-yup-11.mp3

task.complete
  1. sounds/task-complete-ahah-02.mp3
     Cataloguer notes this one is heavily used in-game.
  2. sounds/task-complete-rah-01.mp3

task.error
  1. sounds/task-error-annoyed-01.mp3
  2. sounds/task-error-boo-09.mp3

input.required
  1. sounds/input-required-pardon-e-01.mp3
  2. REUSE sounds/session-start-hey-01.mp3

resource.limit
  1. sounds/resource-limit-hmph-02.mp3
  2. sounds/resource-limit-huff-01.mp3

user.spam
  1. sounds/user-spam-annoyed-sigh-01.mp3
  2. REUSE sounds/task-error-annoyed-01.mp3

session.end
  1. sounds/session-end-phew-01.mp3
  2. AFTER MANUAL TRIM: sounds/session-end-bye.mp3

task.progress
  1. REUSE sounds/task-ack-heeeeey-yup-11.mp3
  2. REUSE sounds/task-complete-ahah-02.mp3

MANUAL TRIM
-----------
needs-trim/session-end-angry-05-BYE-TRIM-ME.mp3

The source "Angry 05 - Bye!" is a good sound but ~12 seconds long.
Trim just the actual "Bye!" utterance to roughly 1–2 seconds and save as:

  sounds/session-end-bye.mp3

Do NOT use the untrimmed source in the final notification pack.

FINAL SIZE
----------
13 immediately usable unique short files
+ 1 long source file solely for extracting the short Bye
= 14 downloads total.

After trimming Bye, final pack needs only 14 unique sounds maximum, while all
nine peon event categories can still have two choices by reusing clips.
EOF

echo
echo "Done."
echo "Short clips: $SOUNDS"
echo "Trim source: $TRIM"
echo "Mapping:     $ROOT/MAPPING.txt"
