#!/usr/bin/env bash
# Play the pack as a simulated Claude Code session, so you can hear how it
# actually lands over a working stretch rather than category by category.
#
# The event order follows the CESP v1.0 reference mapping for Claude Code
# (spec section 7.2): SessionStart -> session.start, UserPromptSubmit ->
# task.acknowledge, Notification/permission -> input.required, PostToolUseFailure
# -> task.error, PreCompact -> resource.limit, Stop -> task.complete.
#
# Sound choice is random per event and avoids playing the same clip twice in a
# row, which is what a conforming player does (spec section 8.1).
#
#   ./scripts/preview-session.sh              # realistic pacing
#   ./scripts/preview-session.sh --gap 1      # faster, for a quick listen
#   ./scripts/preview-session.sh --volume 0.7 # override the peon-ping volume

set -euo pipefail
cd "$(dirname "$0")/.."
exec python3 - "$@" <<'PY'
import json, os, random, shutil, subprocess, sys, time

gap, volume = 3.0, None
args = sys.argv[1:]
for i, a in enumerate(args):
    if a == "--gap" and i + 1 < len(args): gap = float(args[i + 1])
    if a == "--volume" and i + 1 < len(args): volume = float(args[i + 1])

if volume is None:
    try:
        cfg = json.load(open(os.path.expanduser("~/.claude/hooks/peon-ping/config.json")))
        volume = float(cfg.get("volume", 0.5))
    except Exception:
        volume = 0.5

manifest = json.load(open("openpeon.json"))
cats = manifest["categories"]

# Pick a backend the same way peon-ping does, and match its volume scaling.
if shutil.which("pw-play"):
    play = lambda f: ["pw-play", "--media-role=Notification", f"--volume={volume}", f]
elif shutil.which("paplay"):
    play = lambda f: ["paplay", f"--volume={int(max(0, min(65536, volume * 65536)))}", f]
elif shutil.which("ffplay"):
    play = lambda f: ["ffplay", "-nodisp", "-autoexit", "-volume",
                      str(int(max(0, min(100, volume * 100)))), f]
else:
    sys.exit("no audio backend found (need pw-play, paplay, or ffplay)")

# A plausible working stretch: a couple of prompts, a permission gate, a tool
# failure and retry, a compaction, some impatience, then signing off.
SESSION = [
    ("session.start",    "you open Claude Code"),
    ("task.acknowledge", "you send a prompt"),
    ("task.progress",    "long tool call, still going"),
    ("input.required",   "it wants permission to edit a file"),
    ("task.acknowledge", "you approve, work resumes"),
    ("task.progress",    "still going"),
    ("task.error",       "a tool call fails"),
    ("task.acknowledge", "you tell it to try again"),
    ("task.complete",    "the task finishes"),
    ("task.acknowledge", "you send another prompt"),
    ("user.spam",        "you fire off three more, impatiently"),
    ("resource.limit",   "context fills up, compaction kicks in"),
    ("task.complete",    "the task finishes"),
    ("session.end",      "you close the session"),
]

last = {}
print(f"\n  Simulated Claude Code session — volume {volume}, {gap}s between events")
print(f"  {len(SESSION)} events\n")
for i, (cat, note) in enumerate(SESSION, 1):
    sounds = cats.get(cat, {}).get("sounds", [])
    if not sounds:
        print(f"  {i:2}. {cat:<18} (no sounds)"); continue
    choices = [s for s in sounds if s["file"] != last.get(cat)] or sounds
    pick = random.choice(choices)
    last[cat] = pick["file"]
    name = pick["file"].split("/")[-1]
    print(f"  {i:2}. {cat:<18} {note}")
    print(f"      -> {pick['label']}  [{name}]", flush=True)
    subprocess.run(play(pick["file"]), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if i < len(SESSION):
        time.sleep(gap)
print("\n  done\n")
PY
