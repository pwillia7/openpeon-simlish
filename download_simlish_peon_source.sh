#!/usr/bin/env bash
set -euo pipefail

# Compact Sims: Bustin' Out (PS2) voice set for a future OpenPeon/peon-ping pack.
#
# Requires yt-dlp:
#   pipx install yt-dlp
# or:
#   python3 -m pip install --user yt-dlp
#
# If 101Soundboards gives you Cloudflare trouble, open the site in a browser
# first. If that browser is available in the same environment, you can change:
#   YTDLP=(yt-dlp --no-playlist)
# to:
#   YTDLP=(yt-dlp --no-playlist --cookies-from-browser chromium)
#
# This script ONLY downloads + renames the curated source clips. It does not
# build openpeon.json or otherwise construct the pack.

command -v yt-dlp >/dev/null 2>&1 || {
  echo "yt-dlp is required. Install it with: pipx install yt-dlp" >&2
  exit 1
}

ROOT="${1:-simlish-peon-source}"
SOUNDS="$ROOT/sounds"
mkdir -p "$SOUNDS"

YTDLP=(yt-dlp --no-playlist --quiet --no-warnings)

grab () {
  local filename="$1"
  local url="$2"

  echo "Downloading $filename ..."
  "${YTDLP[@]}" \
    -o "$SOUNDS/${filename}.%(ext)s" \
    "$url"
}

# ---------------------------------------------------------------------------
# SESSION START — functional equivalent of "Sul Sul" / hello
# ---------------------------------------------------------------------------
grab "session-start-hiya-01" \
  "https://www.101soundboards.com/sounds/54148574-speech-part-2-h-o-hiya-01-hi-ya"

grab "session-start-hiya-05" \
  "https://www.101soundboards.com/sounds/54148578-speech-part-2-h-o-hiya-05-hiya"

# ---------------------------------------------------------------------------
# TASK ACKNOWLEDGE — "got it / yep / I'm on it"
# ---------------------------------------------------------------------------
grab "task-ack-heeeeey-yup-10" \
  "https://www.101soundboards.com/sounds/54148550-speech-part-2-h-o-heeeeey-yup-10-yep"

grab "task-ack-heeeeey-yup-11" \
  "https://www.101soundboards.com/sounds/54148552-speech-part-2-h-o-heeeeey-yup-11-yeah"

# ---------------------------------------------------------------------------
# TASK COMPLETE — positive success noises
# Ahah 02 is specifically labelled by the uploader as heavily used in-game.
# ---------------------------------------------------------------------------
grab "task-complete-ahah-02" \
  "https://www.101soundboards.com/sounds/54149751-speech-part-1-a-h-ahah-02-this-one-is-so-overused-in-game-aha"

grab "task-complete-rah-01" \
  "https://www.101soundboards.com/sounds/54156129-speech-part-3-o-z-rah-01-right"

# ---------------------------------------------------------------------------
# TASK ERROR — unmistakably unhappy Simlish
# ---------------------------------------------------------------------------
grab "task-error-aggravated-04" \
  "https://www.101soundboards.com/sounds/54149738-speech-part-1-a-h-aggravated-04-ah-flach-who-is-this-globa"

grab "task-error-angry-cursing-08" \
  "https://www.101soundboards.com/sounds/54149890-speech-part-1-a-h-angry-cursing-08-rubeck-slammach-florbatala"

# ---------------------------------------------------------------------------
# INPUT REQUIRED — "hey!" / "pardon?" attention-getters
# ---------------------------------------------------------------------------
grab "input-required-hey-hey-hey-01" \
  "https://www.101soundboards.com/sounds/54148568-speech-part-2-h-o-hey-hey-hey-01-yeah"

grab "input-required-pardon-e-01" \
  "https://www.101soundboards.com/sounds/54155985-speech-part-3-o-z-pardon-e-01-party"

# ---------------------------------------------------------------------------
# RESOURCE LIMIT — annoyed / depleted noises
# Functional stand-in for the "Oh Feebee Lay / I'm hungry" idea.
# ---------------------------------------------------------------------------
grab "resource-limit-hmph-02" \
  "https://www.101soundboards.com/sounds/54148586-speech-part-2-h-o-hmph-02-hmph"

grab "resource-limit-huff-01" \
  "https://www.101soundboards.com/sounds/54148635-speech-part-2-h-o-huff-01-huh"

# ---------------------------------------------------------------------------
# USER SPAM — irritated / sarcastic
# ---------------------------------------------------------------------------
grab "user-spam-angry-cursing-07" \
  "https://www.101soundboards.com/sounds/54149887-speech-part-1-a-h-angry-cursing-07-ha-flea-butter-flea-butter-ha-puss"

grab "user-spam-sarcastic-laugh-11" \
  "https://www.101soundboards.com/sounds/54156536-speech-part-3-o-z-sarcastic-laugh-11-oh-flimmernder-ha"

# ---------------------------------------------------------------------------
# SESSION END — actual "Bye!"-like line + relieved "done" sound
# Functional equivalent of "Dag Dag" / goodbye.
# ---------------------------------------------------------------------------
grab "session-end-angry-05-bye" \
  "https://www.101soundboards.com/sounds/54149831-speech-part-1-a-h-angry-05-bye"

grab "session-end-phew-01" \
  "https://www.101soundboards.com/sounds/54156009-speech-part-3-o-z-phew-01-phew"

cat > "$ROOT/MAPPING.txt" <<'EOF'
SIMLISH PEON SOURCE MAPPING
===========================

All downloaded clips are from:
The Sims: Bustin' Out (PlayStation 2) speech boards on 101Soundboards.

The labels below describe how we intend to use the sounds. They do NOT claim
the auto-transcribed text on 101Soundboards is an authoritative Simlish
translation.

session.start
  - sounds/session-start-hiya-01.mp3
  - sounds/session-start-hiya-05.mp3
  Intent: "Sul Sul" / hello

task.acknowledge
  - sounds/task-ack-heeeeey-yup-10.mp3
  - sounds/task-ack-heeeeey-yup-11.mp3
  Intent: "got it", "yep", positive acknowledgement

task.complete
  - sounds/task-complete-ahah-02.mp3
  - sounds/task-complete-rah-01.mp3
  Intent: success / "very good!" / "checkmate!"

task.error
  - sounds/task-error-aggravated-04.mp3
  - sounds/task-error-angry-cursing-08.mp3
  Intent: "that's awful!" / something went wrong

input.required
  - sounds/input-required-hey-hey-hey-01.mp3
  - sounds/input-required-pardon-e-01.mp3
  Intent: "come here", "hey", "need something from you"

resource.limit
  - sounds/resource-limit-hmph-02.mp3
  - sounds/resource-limit-huff-01.mp3
  Intent: depleted / frustrated; functional stand-in for "I'm hungry"

user.spam
  - sounds/user-spam-angry-cursing-07.mp3
  - sounds/user-spam-sarcastic-laugh-11.mp3
  Intent: "get out of my way!" / irritated response

session.end
  - sounds/session-end-angry-05-bye.mp3
  - sounds/session-end-phew-01.mp3
  Intent: "Dag Dag" / goodbye / we're done

task.progress
  - REUSE sounds/task-ack-heeeeey-yup-11.mp3
  - REUSE sounds/task-complete-ahah-02.mp3
  Intent: upbeat "still working / progress" response

NOTES FOR PACK BUILD
--------------------
- 16 unique source files.
- 9 CESP categories, two choices per category.
- task.progress deliberately reuses two existing files.
- Keep the original source-label portion in filenames; do not rename a clip
  to "sul-sul" or "dag-dag" unless we have actually verified that phrase.
- Before publishing, listen to every clip and remove anything annoying,
  too long, too loud, or semantically wrong.
EOF

echo
echo "Done."
echo "Audio:   $SOUNDS"
echo "Mapping: $ROOT/MAPPING.txt"
echo
echo "Files:"
find "$SOUNDS" -maxdepth 1 -type f -printf '  %f\n' | sort
