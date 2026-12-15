#!/usr/bin/env bash
# tab.sh [maxpat] [steel_brain.js] — plays the verified Greg Cutshaw tabs (scripts/tab_align.py ops) through the brain and engine on mbox
# (scripts/render_tab.js, node in ~/opt/node there) and scores the renders against his recordings of the same tabs: the phrase metrics
# (scripts/phrase_score.py) and the note-level ones (scripts/tab_score.py). The tabs, audio and ops stay in C:\Users\micha\steeltab on mbox,
# never in the repo (the kept ids are in kept.txt there; clean.txt lists the 15 he plays as written, which greg_card.py scores). Two passes:
# the second adds his volume-pedal swells (scripts/tab_pedal.py, measured against the first). QUICK=1 skips the phrase metrics. AB=dir also fetches loudness-matched real/engine WAV pairs; REVERB=n, VIB=n, SET=amp=0,... set those knobs / engine Params.
set -euo pipefail
cd "$(dirname "$0")/.."
PAT=${1:-m4l/PedalSteel.maxpat}
BRAIN=${2:-m4l/steel_brain.js}
M=micha@192.168.0.141
wsl() { B64=$(printf '%s' "$1" | base64); ssh $M "wsl -d Ubuntu-20.04 -- bash -lc \"echo $B64 | base64 -d | bash\""; }
ssh $M 'mkdir steeltab\run\scripts steeltab\run\tests steeltab\run\m4l' 2>/dev/null || true
scp -q "$PAT" "$BRAIN" $M:steeltab/run/m4l/
scp -q scripts/render_tab.js scripts/phrase_score.py scripts/realism_score.py scripts/tab_score.py scripts/tab_align.py scripts/tab_pedal.py scripts/greg_card.py $M:steeltab/run/scripts/
scp -q tests/gen_shim.js $M:steeltab/run/tests/
ENVS=""; [ -n "${REVERB:-}" ] && ENVS="$ENVS REVERB=$REVERB"; [ -n "${VIB:-}" ] && ENVS="$ENVS VIB=$VIB"; [ -n "${SET:-}" ] && ENVS="$ENVS SET=$SET"
wsl "cd /mnt/c/Users/micha/steeltab/run && rm -rf eng real ab && mkdir eng real && mkdir -p ab
for i in \$(cat ../kept.txt); do cp ../wav/\$i.wav real/; done
cat ../kept.txt | xargs -P 6 -I{} env $ENVS ~/opt/node/bin/node scripts/render_tab.js m4l/$(basename "$PAT") m4l/$(basename "$BRAIN") ../al.json_ops/{}.json eng/{}.wav
source ~/bpenv/bin/activate && rm -rf ../alp && mkdir ../alp && for i in \$(cat ../kept.txt); do python scripts/tab_pedal.py real/\$i.wav eng/\$i.wav ../al.json_ops/\$i.json ../alp/\$i.json; done
cat ../kept.txt | xargs -P 6 -I{} env $ENVS ~/opt/node/bin/node scripts/render_tab.js m4l/$(basename "$PAT") m4l/$(basename "$BRAIN") ../alp/{}.json eng/{}.wav
${QUICK:+true || }python scripts/phrase_score.py real eng --json score.json --ab ab --refpairs 40; python scripts/tab_score.py real eng ../al.json_ops --json tabscore.json; python scripts/greg_card.py real eng \$(cat ../clean.txt)"
if [ -n "${AB:-}" ]; then mkdir -p "$AB"; scp -q "$M:steeltab/run/ab/*.wav" "$AB"/; fi
