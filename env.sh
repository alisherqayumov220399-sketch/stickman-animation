# Runtime environment for the Stickman Video Director skill in this repository.
#
# Usage, from bash or zsh (any working directory):
#   source /path/to/stickman-animation/env.sh
#
# Run ./setup.sh once first; it creates the .venv this file points to.
# Sourcing is safe to repeat. It sets:
#   PATH                .venv/bin first, so `python3` is the pinned renderer Python
#   B6_PYTHON           interpreter used by the B6 meme-animation route
#   B8_PYTHON           interpreter used by the B8 Greek-mythology route
#   PYTHONPYCACHEPREFIX keeps Python bytecode caches outside video projects.
#                       The B6 production runner audits every file a scene opens;
#                       when bytecode is cached next to the project's scene.py,
#                       the import system's cache lookup is reported as an
#                       undeclared input and the render stops. The upstream
#                       maintainers test on a Python that caches outside the
#                       project, so this reproduces their tested setup.

STICKMAN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
STICKMAN_SKILL="$STICKMAN_ROOT/skills/directing-stickman-videos"
export STICKMAN_ROOT STICKMAN_SKILL

if [ -x "$STICKMAN_ROOT/.venv/bin/python" ]; then
  case ":$PATH:" in
    *":$STICKMAN_ROOT/.venv/bin:"*) ;;
    *) PATH="$STICKMAN_ROOT/.venv/bin:$PATH" ;;
  esac
  export PATH
  export B6_PYTHON="$STICKMAN_ROOT/.venv/bin/python"
  export B8_PYTHON="$STICKMAN_ROOT/.venv/bin/python"
else
  echo "env.sh: $STICKMAN_ROOT/.venv not found; run ./setup.sh first" >&2
fi

export PYTHONPYCACHEPREFIX="${PYTHONPYCACHEPREFIX:-${XDG_CACHE_HOME:-$HOME/.cache}/stickman-video-director/pycache}"
