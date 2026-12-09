# CLAUDE.md

This repository holds a complete, working copy of **Stickman Video Director**
(upstream: `kaomei/stickman-video-director`, MIT): the skill
`directing-stickman-videos` in `skills/directing-stickman-videos/`, plus its docs,
README media and checks. `.claude/skills/directing-stickman-videos` is a symlink to
that folder, so Claude Code loads the skill in this repository. `showcase/README.md`
(Uzbek) describes the installation and its demo renders.

The owner writes in Uzbek. Reply in the language the user writes in; the skill's own
guidance (`references/getting-started.md`) says the same.

## Environment

- Run `./setup.sh` once per machine or fresh container. It installs the pinned Node
  runtime (`npm ci` in the skill folder), creates `.venv` with the pinned Python
  renderer packages, and runs the skill's doctor checks. It is safe to re-run.
- Load the runtime in the same shell command as any skill command or test:
  `source ./env.sh && ...`. It puts `.venv/bin` first on `PATH`, sets `B6_PYTHON` and
  `B8_PYTHON`, and sets `PYTHONPYCACHEPREFIX`. The last one matters: the B6 production
  runner audits every file a scene opens, and bytecode-cache lookups next to a
  project's `scene.py` are reported as undeclared inputs that stop the render.
- Skill commands run from the skill folder, for example
  `cd skills/directing-stickman-videos && node scripts/autopilot.mjs doctor --style B6`.

## Making videos

- Follow `skills/directing-stickman-videos/SKILL.md` and the references it names for the
  chosen style. Keep its stages: brief, then script or storyboard, then a short preview,
  then the user's explicit approval, then the full render. Never infer an approval, and
  never present automated checks as visual acceptance.
- Create production projects outside the skill folder, under `productions/<name>/` at
  the repository root.
- Cloud sessions are ephemeral: send previews and finished videos to the user as files,
  and commit a project the user wants to keep (sources and the final video).
- Voice-over needs a named TTS provider (B styles); new raster art for some styles needs
  an image tool. Check what is actually available before promising either.

## Rules from upstream (CONTRIBUTING.md)

- Do not change approved samples, reference media, prompts or anything whose SHA-256 is
  pinned (reference manifests, `TRUSTED_*_SHA256` in `scripts/b6_production.py`,
  license evidence). The evidence folders are stored byte-for-byte (`-text` in
  `.gitattributes`); keep it that way.
- Keep `README.md` identical to `README.en.md`, and keep style IDs, paths and commands.
- Keep exactly one `SKILL.md` in the repository.
- Record source, license and credit for any media you add; never commit secrets.

## Checks

From the repository root, after `source ./env.sh`:

```bash
for f in tests/verify-*.py; do python3 "$f" >/dev/null || echo "FAILED: $f"; done
bash tests/verify-readmes.sh && bash tests/verify-classic-character.sh
python3 tests/b6_asset_isolation_test.py
(cd skills/directing-stickman-videos && npm test)
bash showcase/render-demos.sh b5   # end-to-end render, about 90 s
```

Known results that do not indicate a broken installation:

- `tests/verify-a-mode-workflow.py`: its fixture `tests/fixtures/a-mode-b-boundary.json`
  predates five newer upstream references (B9 files and
  `b6-b8-cross-platform-production.md`), so it reports "B reference inventory changed".
- `tests/verify-a6-finishing.py`: needs the macOS font Impact (CONTRIBUTING.md says so).
- `tests/verify-voice-continuity.py`: compares with `origin/main`; it passes once `main`
  contains this project.
- B6 Python tests on Linux: the caption-width test in
  `skills/directing-stickman-videos/tests/b6_caption_test.py` fails by 3 to 8 px because
  Pillow uses its Raqm text layout here (the maintainers' macOS Pillow uses the basic
  layout); two tests skip without the proprietary Arial Black.
