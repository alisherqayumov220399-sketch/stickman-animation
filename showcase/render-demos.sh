#!/usr/bin/env bash
# Render the offline demos that show what this installation can do.
#
#   bash showcase/render-demos.sh             # all four demos (about 6 minutes)
#   bash showcase/render-demos.sh b5 b1       # only some of: b8 b6 b5 b1
#
# Every demo runs locally with the skill's own renderers: no network, no API keys,
# no paid generation. Results:
#   showcase/renders/<demo>.mp4        the rendered video
#   showcase/previews/<demo>.gif       short animated preview for the README
#   showcase/previews/<demo>-sheet.jpg contact sheet of the whole video
#   showcase/renders/manifest.json     hashes, timings and automated-check results
# Set OUT=/some/dir to write the videos elsewhere. Run ./setup.sh once first.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SHOWCASE="$ROOT/showcase"
OUT="${OUT:-$SHOWCASE/renders}"
PREVIEWS="$SHOWCASE/previews"

[ -x "$ROOT/.venv/bin/python" ] && [ -d "$ROOT/skills/directing-stickman-videos/node_modules" ] \
  || { echo "Run ./setup.sh first" >&2; exit 1; }
# shellcheck source=../env.sh
source "$ROOT/env.sh"
SKILL="$STICKMAN_SKILL"
PY="$ROOT/.venv/bin/python"

if [ $# -gt 0 ]; then DEMOS=("$@"); else DEMOS=(b8 b6 b5 b1); fi
for demo in "${DEMOS[@]}"; do
  case "$demo" in b8|b6|b5|b1) ;; *) echo "Unknown demo '$demo' (choose from: b8 b6 b5 b1)" >&2; exit 2 ;; esac
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/stickman-demos.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT" "$PREVIEWS"
RESULTS="$WORK/results.jsonl"
: > "$RESULTS"

# Run a step quietly; on failure show the end of its log and stop.
run() {
  local log="$WORK/$1.log"; shift
  if ! "$@" >> "$log" 2>&1; then
    echo "  FAILED: $*" >&2
    tail -n 25 "$log" >&2
    exit 1
  fi
}
in_skill() { (cd "$SKILL" && "$@"); }
# Record one result: demo name, video file, seconds taken, then extra JSON fields.
record() { "$PY" -I -c 'import json, sys; e = json.loads(sys.argv[4]); e.update(demo=sys.argv[1], file=sys.argv[2], render_seconds=int(sys.argv[3])); print(json.dumps(e))' "$@" >> "$RESULTS"; }
json_field() { "$PY" -I -c 'import json, sys; d = json.load(open(sys.argv[1])); print(json.dumps({k: d[k] for k in sys.argv[2:] if k in d}))' "$@"; }

render_b8() {
  # Replays the maintainers' approved King Midas film through the local B8 renderer,
  # then measures how closely it matches the approved master (SSIM, 1.0 = identical).
  run b8 in_skill node scripts/autopilot.mjs demo --style B8 --output "$WORK/b8.mp4"
  mv "$WORK/b8.mp4" "$OUT/b8-midas-replay.mp4"
  run b8 ffmpeg -hide_banner -nostats -i "$OUT/b8-midas-replay.mp4" \
    -i "$SKILL/assets/b8/approved-midas-r3-v1/midas-b8-r3-full-v1.mp4" \
    -lavfi "[0:v][1:v]ssim=stats_file=$WORK/b8-ssim.txt" -f null -
  "$PY" -I -c '
import json, re, statistics, sys
values = [float(m.group(1)) for line in open(sys.argv[1]) for m in [re.search(r"All:([0-9.]+)", line)] if m]
print(json.dumps({"kind": "replay of the approved film (unchanged upstream example)",
                  "ssim_vs_approved_film": {"frames": len(values), "mean": round(statistics.mean(values), 4), "min": round(min(values), 4)}}))
' "$WORK/b8-ssim.txt" > "$WORK/b8-extra.json"
}

render_b6() {
  # The unchanged Hong Kong V90 example: the skill's named B6 installation fixture.
  local project="$WORK/b6-hong-kong-v90"
  run b6 in_skill node scripts/autopilot.mjs init "$project" --style B6 --ratio 16:9 --example hong-kong-v90
  run b6 in_skill node scripts/autopilot.mjs validate "$project"
  run b6 in_skill node scripts/autopilot.mjs preview "$project" --trusted-code --full-qc \
    --start 6.6 --seconds 9.933333333333334 --output outputs/showcase
  cp "$project/outputs/showcase/preview.mp4" "$OUT/b6-hong-kong-v90-preview.mp4"
  cp "$project/outputs/showcase/contact-sheet.jpg" "$PREVIEWS/b6-hong-kong-v90-preview-qc.jpg"
  json_field "$project/outputs/showcase/report.json" purpose new_story status checked_frames \
    arm_poses_checked straight_leg_poses_checked max_independent_prop_contact_error_px > "$WORK/b6-extra.json"
}

render_b5() {
  # The bundled causal-interruption scene: geometry verification, then a silent stage render.
  if ! in_skill node examples/b5-causal-interruption/verify.cjs > "$WORK/b5-verify.json" 2>> "$WORK/b5.log"; then
    echo "  FAILED: B5 geometry verification" >&2; cat "$WORK/b5-verify.json" "$WORK/b5.log" >&2; exit 1
  fi
  run b5 in_skill node examples/b5-causal-interruption/render-demo.cjs --output "$WORK/b5.mp4"
  mv "$WORK/b5.mp4" "$OUT/b5-causal-interruption.mp4"
  json_field "$WORK/b5-verify.json" passed dense_samples max_human_bone_error shared_contact_checks \
    | "$PY" -I -c 'import json, sys; print(json.dumps({"verification": json.load(sys.stdin)}))' > "$WORK/b5-extra.json"
}

render_b1() {
  # The bundled narrated B1 explainer, previewed after declaring its story-led motion.
  local project="$WORK/b1-example"
  cp -a "$SKILL/examples/b1" "$project"
  run b1 "$PY" -I "$SHOWCASE/tools/b1-motion-patch.py" "$project/project.json"
  run b1 in_skill node scripts/autopilot.mjs preview "$project/project.json" --seconds 16.4
  cp "$project/output/preview.mp4" "$OUT/b1-narrated-preview.mp4"
  "$PY" -I -c '
import json, sys
r = json.load(open(sys.argv[1]))
motion = r.get("local_motion", {})
windows = motion.get("windows") or []
print(json.dumps({"kind": "preview stage (the skill renders a final video only after approval)",
                  "full_decode": r.get("full_decode"), "captions": r.get("caption_count"),
                  # The preview stops unless every rolling window shows declared, story-led motion.
                  "motion_gate": {"window_s": motion.get("max_window"), "step_s": motion.get("sample_step"),
                                  "windows_passed": len(windows),
                                  "min_changed_pixels": min((w["changed_pixels"] for w in windows), default=None)},
                  "visual_acceptance": r.get("visual_acceptance"), "delivery_ready": r.get("delivery_ready")}))
' "$project/output/preview-report.json" > "$WORK/b1-extra.json"
}

# Short looping GIF for the README and a 4x2 contact sheet of the whole video.
make_previews() {
  local name="$1" start="$2" seconds="$3" video="$OUT/$1.mp4" duration
  duration="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$video")"
  ffmpeg -v error -y -ss "$start" -t "$seconds" -i "$video" -vf \
    "fps=8,scale=480:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
    "$PREVIEWS/$name.gif"
  ffmpeg -v error -y -i "$video" -vf "fps=8/$duration,scale=480:-2,tile=4x2:padding=6:margin=6:color=white" \
    -frames:v 1 -q:v 4 "$PREVIEWS/$name-sheet.jpg"
}

# Per demo: output name, preview clip start and length (seconds), title.
# (A case statement rather than associative arrays keeps macOS's bash 3.2 working.)
demo_info() {
  case "$1" in
    b8) echo "b8-midas-replay 0 6 B8 Greek mythology: approved King Midas film replay" ;;
    b6) echo "b6-hong-kong-v90-preview 2.4 6 B6 meme story: Hong Kong V90 fixture preview" ;;
    b5) echo "b5-causal-interruption 0 6 B5 character explainer: causal interruption scene" ;;
    b1) echo "b1-narrated-preview 4.8 6 B1 minimal hand-drawn: narrated explainer preview" ;;
  esac
}

for demo in "${DEMOS[@]}"; do
  read -r name clip_start clip_seconds title <<< "$(demo_info "$demo")"
  printf '==> %s\n' "$title"
  started=$(date +%s)
  "render_$demo"
  elapsed=$(( $(date +%s) - started ))
  make_previews "$name" "$clip_start" "$clip_seconds"
  record "$demo" "$name.mp4" "$elapsed" "$(cat "$WORK/$demo-extra.json")"
  printf '    %s.mp4 in %ss\n' "$name" "$elapsed"
done

# Merge this run into the manifest (demos not rendered this time keep their entries).
"$PY" -I - "$OUT" "$RESULTS" <<'EOF'
import hashlib, json, platform, subprocess, sys
from pathlib import Path

out, results = Path(sys.argv[1]), Path(sys.argv[2])
manifest_file = out / 'manifest.json'
manifest = json.loads(manifest_file.read_text()) if manifest_file.exists() else {}
demos = manifest.get('demos', {})

def probe(video):
    data = json.loads(subprocess.run(['ffprobe', '-v', 'error', '-show_entries',
        'stream=codec_type,codec_name,width,height,r_frame_rate,sample_rate,channels:format=duration',
        '-of', 'json', str(video)], check=True, capture_output=True, text=True).stdout)
    v = next(s for s in data['streams'] if s['codec_type'] == 'video')
    a = next((s for s in data['streams'] if s['codec_type'] == 'audio'), None)
    num, den = map(int, v['r_frame_rate'].split('/'))
    return {'resolution': f"{v['width']}x{v['height']}", 'fps': round(num / den, 3), 'video_codec': v['codec_name'],
            'audio': f"{a['codec_name']} {a['sample_rate']} Hz, {a['channels']} ch" if a else 'none',
            'duration_s': round(float(data['format']['duration']), 3)}

for line in results.read_text().splitlines():
    entry = json.loads(line)
    video = out / entry['file']
    entry.update(probe(video), bytes=video.stat().st_size,
                 sha256=hashlib.sha256(video.read_bytes()).hexdigest())
    demos[entry.pop('demo')] = entry

def version(cmd):
    try:
        return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout.split('\n')[0].strip()
    except (OSError, subprocess.CalledProcessError):
        return None

import PIL, numpy, scipy
manifest = {
    'about': 'Offline demo renders of the Stickman Video Director skill; regenerate with bash showcase/render-demos.sh',
    'toolchain': {'node': version(['node', '--version']), 'ffmpeg': ' '.join((version(['ffmpeg', '-version']) or '').split()[:3]),
                  'python': platform.python_version(), 'pillow': PIL.__version__, 'numpy': numpy.__version__,
                  'scipy': scipy.__version__, 'platform': f'{platform.system()} {platform.machine()}'},
    'demos': dict(sorted(demos.items())),
}
manifest_file.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + '\n')
print(f'Manifest: {manifest_file}')
EOF

echo "Done. Videos in $OUT, previews in $PREVIEWS"
