# Doorbell Camera — sources and credits

Preview: `film/output/preview.mp4` (first 8.6 s of the 2-minute B4 film).
Not yet approved by the owner. The full film has not been rendered.

## Voice

- Narration: ElevenLabs text-to-speech, voice "Brian" (`nPczCjzI2devNBz1zQrb`), output
  `mp3_44100_128`, made from `source/voice/narration.txt`.
- `source/voice/alignment.json` holds the character timings.
- `film/narration.wav` is the same audio converted to 44.1 kHz mono WAV.

## Pictures (AI-generated for this project)

| File | Tool / model | Prompt |
|---|---|---|
| `art/door-before.jpg` | vidIQ image generation | `source/prompts/door-before.vidiq.txt` |
| `art/door-after.jpg` | vidIQ image generation (door-before + B4 reference attached) | `source/prompts/door-after.vidiq.txt` |
| `art/office-a.png` | ElevenLabs, gemini-nano-banana-2.1 | `source/prompts/office-a.txt` |
| `art/office-b.png` | ElevenLabs image edit of office-a | `source/prompts/office-b-edit.txt` |
| `art/house-exterior.png` | ElevenLabs, gemini-nano-banana-2.1 | `source/prompts/house-exterior.txt` |

Each generation attached a bundled B4 style reference from
`skills/directing-stickman-videos/assets/b4/` as a drawing-style reference only. None of
those references is used as a layer.

Deviation from the skill: vidIQ limits prompts to 2,000 characters, so the two door
images used a condensed form of the B4 style lock rather than the full
`source/prompts/style-lock.txt`.

Edits:
- The film copies in `film/art/` center-crop the ElevenLabs images to 1365×768.
- `door-*-framed.jpg` shift the door images 120 px right and 40 px up on a dark fill, so the
  changed figure sits in the right-hand picture region that the B4 opening requires.

## Sound (from the skill's audio library, `skills/directing-stickman-videos/assets/b-audio-library/`)

- `key-lock.wav`: Key_Lock_Door_02 from
  [202 More Sound Effects](https://opengameart.org/content/202-more-sound-effects), OwlishMedia, CC0 1.0.
- `phone.wav`: Phone1, from the same OwlishMedia pack, CC0 1.0.
- `door-open.ogg`: doorOpen_1 from [RPG Audio](https://kenney.nl/assets/rpg-audio), Kenney, CC0 1.0.
- `night-outdoor.ogg`: amb_outdoor1_loop from
  [AMB Outside 1](https://opengameart.org/content/amb-outside-1), Kresiek The Furry, CC0 1.0.
- `office-drone.wav`: convenience-store drinks-fridge drone from
  [The Shop](https://opengameart.org/content/the-shop), LEGIT Audio, CC0 1.0.

## Music — attribution required

"Classic Horror 1" Kevin MacLeod (incompetech.com)
Licensed under Creative Commons: By Attribution 4.0 License
http://creativecommons.org/licenses/by/4.0/
Source: https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100471

Changes: the track is mixed under the narration at low gain (0.06), synchronized to the
picture and cut to the film's length. Put this attribution in the video description when
you publish.
