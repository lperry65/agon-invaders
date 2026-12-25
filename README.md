# Agon Invaders

A free game for the Agon Light 2, by Lee Perry, in the style of the 1978 arcade game Space Invaders.

It's written in BBC BASIC with the fast parts in inline eZ80 assembler. The rules, timings, difficulty and shapes follow the arcade original as closely as I could get them, so yes, it's meant to be hard!

I've added some colour, a title screen and a tune. Leave the title alone for a bit and the game plays itself.

| Title screen | Demo |
|---|---|
| ![Title screen with the score table](images/title.png) | ![Demo game in progress](images/demo.png) |

## What you need

- An Agon Light 2 with MOS 3.0.2 and Console8 VDP 2.16. That's what I have; I haven't tried other versions.
- `bbcbasic24.bin` (BBC BASIC ADL 1.03). The ordinary `bbcbasic.bin` won't run it.

## Running it

Copy `invaders.bas` to your SD card, then at the MOS prompt:

```
load bbcbasic24.bin
run . invaders.bas
```

If `bbcbasic24.bin` is in a folder, put that in too, for example `load bin/bbcbasic24.bin`.

The screen goes black for a good 20 seconds while it sets itself up, then the title appears.

## Keys

| Key | What it does |
|---|---|
| Z or cursor left | Move left |
| X or cursor right | Move right |
| Space | Start a game, fire |
| M | Sound off and on |
| Q | Quit |

The hi-score lasts until you quit. It isn't saved, same as the arcade.

## The files

- `invaders.bas` is the one to play. It has the comments taken out so it loads faster.
- `invaders_source.bas` is the same game with the comments left in, if you want to see how it works or change it.

If you edit either of them on a PC, keep the CRLF line endings.

## Licence

MIT, so play it, change it and share it. See `LICENSE`. It covers my code only.

This is an unofficial fan project, made for fun and given away free. It has nothing to do with Taito, who own Space Invaders.
