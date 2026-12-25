# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `hacker.rom` (131,072 bytes, sha1 `920f141db0d42952130855ac1dce446c327e7d9c`):

    make comprueba    # the sha256 of the dump
    make              # the listing, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and the ROM of an MSX2)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes | 131,072 |
| of them, code | 13,550 |
| and data, with a name | 117,522 |
| unidentified bytes | 0 |
| instructions | 7,199 |
| commented instructions | 3,777 (52.5%) |
| routines and labels | 852 |

The whole program fits in two of the eight parts of the cartridge. The other six are pictures.

**72 screens compared** with the cartridge running, 0 dots differ. Everything is measured on our emulator, not on a real MSX.

## Who made it

The cartridge only names **Activision** and **Pony Canyon**, 1988. Not one person.

According to [Wikipedia](https://en.wikipedia.org/wiki/Hacker_(video_game)), the original game is from **1985** and was designed by **Steve Cartwright**.

## The other copy

There is a version going round fixed by an amateur, "JAM", for the MSX turbo R. It moves five small routines. We believe it is because they get overwritten on that computer, but we have not tried it on a turbo R.

**That version breaks the ending:** when it draws the newspaper, the computer restarts. Two of its jumps are wrong. We ran it on an MSX2.

## What we have not checked

- The translations from Arabic, Chinese, Hindi and Greek.
- Three technical names written in Japanese, such as the "Seruman" port.
- The night in eight of the eleven places: drawn with the same rule, not compared with the game.
