#!/usr/bin/env bash
# score.sh [maxpat] — renders the 15 Wavelore mf notes through the engine and scores them against the
# real notes on mbox (scripts/realism_score.py). Needs ssh to mbox and the real notes in ~/steel/wl there.
set -euo pipefail
cd "$(dirname "$0")/.."
PAT=${1:-m4l/PedalSteel.maxpat}
OUT=$(mktemp -d)
node scripts/render_notes.js "$PAT" "$OUT"
B64=$(printf '%s' 'rm -rf /mnt/c/Users/micha/steelscore && mkdir -p /mnt/c/Users/micha/steelscore' | base64)
ssh micha@192.168.0.141 "wsl -d Ubuntu-20.04 -- bash -lc \"echo $B64 | base64 -d | bash\""
scp -q "$OUT"/*.wav scripts/realism_score.py micha@192.168.0.141:steelscore/
B64=$(printf '%s' 'source ~/steelenv/bin/activate && python /mnt/c/Users/micha/steelscore/realism_score.py ~/steel/wl /mnt/c/Users/micha/steelscore --json /mnt/c/Users/micha/steelscore/score.json' | base64)
ssh micha@192.168.0.141 "wsl -d Ubuntu-20.04 -- bash -lc \"echo $B64 | base64 -d | bash\""
rm -rf "$OUT"
