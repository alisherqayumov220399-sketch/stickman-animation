#!/usr/bin/env python3
"""Declare story-led local motion on a copy of the bundled B1 example.

The B1 example in skills/directing-stickman-videos/examples/b1 declares no local
motion, so the skill's current B1-B3 motion gate (scripts/b-style-quality.mjs) stops
its preview: the gate fails when the principal picture is inactive for more than
2.5 seconds, and it only counts layers that declare a story reason for their motion.
This script declares the motion the narration already implies and adds two small
beats (the calendar drop and the YouTube pulse), so the example previews under the
current gate.

Run it on the project.json of a copy; the example in the skill stays untouched:

    python3 showcase/tools/b1-motion-patch.py /path/to/copy/project.json
"""
import json
import sys
from pathlib import Path


def main(project_file: Path) -> None:
    project = json.loads(project_file.read_text())
    shots = project['shots']

    def layer(shot, matches):
        hits = [item for item in shots[shot]['layers'] if matches(item)]
        if len(hits) != 1:
            sys.exit(f'shot {shot}: expected one matching layer, found {len(hits)}; is this the bundled B1 example?')
        return hits[0]

    def image(name):
        return lambda item: item.get('type') == 'image' and item.get('path', '').endswith(name)

    def declare(item, layer_id, role, reason):
        item['id'] = layer_id
        item['motion'] = {'role': role, 'reason': reason}

    declare(layer(0, image('camera-handdrawn.png')), 'camera-prop', 'prop',
            'The camera rocks while the narrator asks about a channel without being on camera.')
    declare(layer(1, image('idea-note-crayon.png')), 'idea-note-start', 'prop',
            'The idea note lifts into view as "Start with a stick figure" introduces the first step.')
    declare(layer(2, lambda item: item.get('type') == 'line'), 'crew-strike', 'information',
            'A pen stroke crosses out the film crew on "No camera crew."')
    declare(layer(3, image('idea-note-crayon.png')), 'idea-note-story', 'prop',
            'The note grows from hook to story as the narrator names both ingredients.')
    declare(layer(4, lambda item: item.get('type') == 'arrow'), 'workflow-arrow', 'information',
            'The arrow draws from open source to the workflow on "an open-source workflow."')
    declare(layer(5, image('idea-note-crayon.png')), 'idea-note-video', 'prop',
            'The idea note travels toward the YouTube frame as one idea becomes a video.')

    calendar = layer(2, image('calendar-crayon.png'))
    declare(calendar, 'calendar-drop', 'prop', 'The calendar drops in on "No weeks of animation."')
    calendar['keys'] = [{'t': 1.4, 'y': calendar['y'] - 26, 'angle': -0.06},
                        {'t': 1.75, 'y': calendar['y'], 'angle': 0}]

    youtube = layer(5, image('youtube-crayon.png'))
    declare(youtube, 'youtube-pulse', 'prop',
            'The YouTube frame pulses on "into a video" as the idea becomes a finished video.')
    youtube['keys'] = [{'t': 1.85, 'w': youtube['w']}, {'t': 2.1, 'w': youtube['w'] + 26},
                       {'t': 2.4, 'w': youtube['w']}]

    project_file.write_text(json.dumps(project, indent=2, ensure_ascii=False) + '\n')
    declared = sum(1 for shot in shots for item in shot['layers'] if 'motion' in item)
    print(f'declared story-led motion on {declared} layers')


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
