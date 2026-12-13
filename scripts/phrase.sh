#!/usr/bin/env bash
# phrase.sh [maxpat] [steel_brain.js] — renders the transcribed real phrases (scripts/phrase_excerpts.json) through the brain and
# engine, copies them to mbox and scores them against the real excerpts there (scripts/phrase_score.py). The excerpts, their
# transcriptions (scripts/transcribe_phrase.py) and the real audio live in C:\Users\micha\steelphrase\real on mbox, not in the repo.
# AB=dir ./scripts/phrase.sh also copies loudness-matched real/engine WAV pairs to dir.
set -euo pipefail
cd "$(dirname "$0")/.."
PAT=${1:-m4l/PedalSteel.maxpat}
BRAIN=${2:-m4l/steel_brain.js}
OUT=$(mktemp -d)
scp -q 'micha@192.168.0.141:steelphrase/real/*.json' "$OUT"/
for n in "$OUT"/*.json; do node scripts/render_phrase.js "$PAT" "$BRAIN" "$n" "${n%.json}.wav" & done; wait
rm "$OUT"/*.json
B64=$(printf '%s' 'rm -rf /mnt/c/Users/micha/steelphrase/eng && mkdir -p /mnt/c/Users/micha/steelphrase/eng' | base64)
ssh micha@192.168.0.141 "wsl -d Ubuntu-20.04 -- bash -lc \"echo $B64 | base64 -d | bash\""
scp -q "$OUT"/*.wav micha@192.168.0.141:steelphrase/eng/
scp -q scripts/phrase_score.py scripts/realism_score.py micha@192.168.0.141:steelphrase/
B64=$(printf '%s' 'source ~/bpenv/bin/activate && cd /mnt/c/Users/micha/steelphrase && python phrase_score.py real eng --json score.json --ab ab' | base64)
ssh micha@192.168.0.141 "wsl -d Ubuntu-20.04 -- bash -lc \"echo $B64 | base64 -d | bash\""
if [ -n "${AB:-}" ]; then mkdir -p "$AB"; scp -q 'micha@192.168.0.141:steelphrase/ab/*.wav' "$AB"/; fi
rm -rf "$OUT"
