#!/usr/bin/env bash
# One-time runtime setup for the Stickman Video Director skill in this repository.
#
#   ./setup.sh
#
# Installs the skill's pinned Node runtime (@napi-rs/canvas, sharp), creates a
# Python virtual environment in .venv for the B6/B8 renderers, and finishes with
# the skill's own doctor checks. Safe to run again. System tools (Node.js 20+,
# FFmpeg with libx264, Python) are checked but never installed by this script.
#
# Set STICKMAN_PYTHON=/path/to/python to choose the interpreter yourself.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="$ROOT/skills/directing-stickman-videos"
VENV="$ROOT/.venv"

step() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

step "Checking system tools"
command -v node >/dev/null 2>&1 || fail "Node.js 20+ is required: https://nodejs.org"
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 20 ] || fail "Node.js 20+ is required (found $(node --version))"
command -v npm >/dev/null 2>&1 || fail "npm is required"
command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1 || fail "FFmpeg and FFprobe are required"
# Capture first: `grep -q` would close the pipe early and, under pipefail, the
# resulting SIGPIPE in ffmpeg would read as a missing encoder.
encoders="$(ffmpeg -hide_banner -encoders 2>/dev/null)" || true
[[ "$encoders" == *libx264* ]] || fail "FFmpeg must be built with libx264"
echo "node $(node --version), $(ffmpeg -hide_banner -version 2>/dev/null | awk 'NR==1 {print $1, $2, $3}')"

# The renderer versions pinned in requirements-b8.txt (the maintainers' tested set)
# publish wheels for Python 3.9-3.12. Newer interpreters get current releases instead.
pick_python() {
  local candidate
  for candidate in "${STICKMAN_PYTHON:-}" python3.12 python3.11 python3.10 python3.9; do
    [ -n "$candidate" ] && command -v "$candidate" >/dev/null 2>&1 || continue
    if "$candidate" -c 'import sys; sys.exit(0 if (3, 9) <= sys.version_info[:2] <= (3, 12) else 1)' 2>/dev/null; then
      echo "$candidate"; return 0
    fi
  done
  return 1
}

if [ -x "$VENV/bin/python" ]; then
  step "Reusing Python environment .venv ($("$VENV/bin/python" --version))"
else
  if ! PY="$(pick_python)"; then
    command -v python3 >/dev/null 2>&1 || fail "Python 3.9+ is required"
    python3 -c 'import sys; sys.exit(0 if sys.version_info[:2] >= (3, 9) else 1)' || fail "Python 3.9+ is required"
    PY=python3
  fi
  step "Creating Python environment .venv ($("$PY" --version))"
  "$PY" -m venv "$VENV" || fail "Could not create .venv (on Debian/Ubuntu install the matching python3.X-venv package)"
fi

if "$VENV/bin/python" -c 'import sys; sys.exit(0 if sys.version_info[:2] <= (3, 12) else 1)'; then
  REQS=(-r "$SKILL/scripts/requirements-b8.txt")
else
  echo "Note: Python $("$VENV/bin/python" -c 'import platform; print(platform.python_version())') has no wheels for the pinned renderer versions; installing current releases."
  REQS=(Pillow numpy scipy)
fi
step "Installing Python renderer packages"
"$VENV/bin/python" -m pip install --quiet --disable-pip-version-check --upgrade pip
"$VENV/bin/python" -m pip install --quiet --disable-pip-version-check "${REQS[@]}" opencv-python-headless
"$VENV/bin/python" -c 'import PIL, numpy, scipy, cv2; print(f"Pillow {PIL.__version__}, NumPy {numpy.__version__}, SciPy {scipy.__version__}, OpenCV {cv2.__version__}")'

step "Installing the pinned Node runtime (npm ci)"
(cd "$SKILL" && npm ci --no-audit --no-fund --loglevel=error)

step "Running the skill's doctor checks"
# shellcheck source=env.sh
source "$ROOT/env.sh"
status=0
for style in "" B6 B8; do
  label="${style:-core (B1-B5)}"
  if out="$(cd "$SKILL" && node scripts/autopilot.mjs doctor ${style:+--style "$style"} 2>&1)"; then
    printf '  %-14s OK\n' "$label"
  else
    printf '  %-14s FAILED\n%s\n' "$label" "$out"; status=1
  fi
done
[ "$status" -eq 0 ] || fail "Some doctor checks failed (see above)"

cat <<'EOF'

Setup complete. In each new shell, load the runtime environment first:

  source ./env.sh

Then ask Claude Code for a video, or render the offline demos:

  bash showcase/render-demos.sh
EOF
