# BASM

BASM is the language for [Bricky OS](https://github.com/TEAM-Firestar-Entertainment/bricky) games. `brickc` turns a `.basm` text file into a `.brick` cartridge that runs on the PC and Raspberry Pi versions of Bricky OS.

By Firestar Entertainment. MIT license.

## Get the compiler

Download `brickc` for your system from the Releases page:

| System | File |
|---|---|
| Windows (64-bit) | `brickc-windows.zip` |
| Linux PC (64-bit) | `brickc-linux-x86_64.tar.gz` |
| Linux on Raspberry Pi (64-bit) | `brickc-linux-arm64.tar.gz` |

Or build it from source. You need a C compiler and the source files `brickc.c` and `brick.h` in the same folder.

On Linux (Ubuntu, Debian, Raspberry Pi OS):

```
sudo apt install build-essential
gcc -O2 brickc.c -o brickc
./brickc --version
```

On macOS, run `xcode-select --install` once, then the same `gcc` line.

On Windows with MinGW:

```
gcc -O2 brickc.c -o brickc.exe
```

`-O2` is the letter O, not a zero. On Linux and macOS, run the compiler as `./brickc`, or run `sudo make install` to use it as `brickc` from any folder. `make examples` builds the example games.

## Your first game

Save this as `hello.basm`:

```
title HELLO
reg x y moved
    mov x 4
    mov y 10
loop:
    press moved 0
    sub y moved
    press moved 1
    add y moved
    press moved 2
    sub x moved
    press moved 3
    add x moved
    cls 0
    board
    cell x y 5
    text 180 40 "MOVE THE BRICK" 2
    frame
    jmp loop
```

Compile it:

```
brickc hello.basm
```

On Windows use `brickc.exe` in place of `brickc` (in PowerShell, `.\brickc.exe`).

You now have `hello.brick`. Copy it into the `GAMES` folder of your Bricky OS drive or SD card and start Bricky OS.

## Commands

| Command | What it does |
|---|---|
| `brickc game.basm` | Makes `game.brick` |
| `brickc game.basm -o other.brick` | Chooses the output name |
| `brickc one.basm two.basm` | Makes several games |
| `brickc check game.basm` | Looks for mistakes and writes nothing |
| `brickc pack all.brickpack folder` | Puts every game in a folder into one file |
| `brickc pack all.brickpack a.brick b.basm` | Puts the named games into one file |
| `brickc info file` | Shows what is in a game or pack |
| `brickc --version` | Shows the version |

## Big libraries: `.brickpack`

A FAT32 folder can hold only about 65,000 directory entries, and each game file with a long name uses two or more. A pack is one file that holds many games, so that limit no longer applies. It also loads faster than thousands of separate files.

Put the `.brickpack` in `GAMES` next to your other games. Bricky OS 1.4 or newer is needed.

- One pack can be up to 512 MB. You can use several packs.
- Packing an existing pack adds its games to the new one.
- Each game in a pack needs its own file name.
- When a folder has both `name.basm` and `name.brick`, the `.basm` is used.

The number of games you can load still depends on the machine's memory and how long you are willing to wait at startup.

## How a game runs

A game is a list of instructions that runs from the top. It draws, then says `frame`, which shows the picture and waits for the next one, about 60 times a second. Games are usually a loop:

```
loop:
    frame
    jmp loop
```

- The picture is kept between frames. Use `cls` to clear it.
- One frame may run at most 100,000 instructions. After that the frame ends by itself and the game carries on from the same place.
- All numbers are whole, signed, 32-bit.
- Registers and memory start at 0 each time the game starts, except memory you fill with `data`.

## Writing a file

One instruction per line. Words are separated by spaces or commas. BASM has no comments. Names are case sensitive, can be up to 31 characters, and cannot start with a digit or `-`. Registers, constants, labels and sprites share one set of names, so each name can be used once.

Numbers can be written as `42`, `-7` or `0x1F`. A number starting with `0` is read as octal, so `010` is eight.

### Setup lines

| Line | Meaning |
|---|---|
| `title NAME` | Name shown in the menu, up to 15 characters. Required. |
| `const NAME value` | A named number |
| `reg a b c` | Named registers, up to 64 in total |
| `data address v1 v2 ...` | Fills memory before the game starts |
| `track C4:200 E4:200 -:100` | A tune. The first track is 0, the next is 1. Up to 64. |
| `sprite NAME` | 8 rows of 8 pixels follow. Up to 256. |
| `tilemap width height` | Rows of the map follow. One per game, up to 64 x 64. |

Define a constant before you use it in another setup line.

A label is a name followed by `:` on its own line:

```
start:
```

### Notes

A note is `name:milliseconds`. Names go from `C` to `B`, with `#` for sharp, then an octave from `0` to `9`, such as `A4` or `F#5`. `-` is a rest. A length is 1 to 65535.

### Pictures

Each character is one pixel or map square, written as a color from `0` to `f`. `.` means see-through in a sprite and empty in a tilemap. In a tilemap `0` is also empty.

```
sprite ALIEN
...aa...
..aaaa..
.aaaaaa.
aa.aa.aa
aaaaaaaa
..a..a..
.a.aa.a.
a.a..a.a
```

## Instructions

In the tables, `r` is a register. Every other value can be a register, a number or a constant.

### Math

| Instruction | Result |
|---|---|
| `mov r v` | r = v |
| `add r v` | r = r + v |
| `sub r v` | r = r - v |
| `mul r v` | r = r x v |
| `div r v` | r = r / v, rounded toward 0. Dividing by 0 gives 0. |
| `mod r v` | Remainder of r / v, with the sign of r. By 0 gives 0. |
| `and r v` | Bitwise and |
| `or r v` | Bitwise or |
| `xor r v` | Bitwise xor |
| `shl r v` | Shift left by v bits |
| `shr r v` | Shift right by v bits, filling with 0 |
| `rnd r n` | Random number from 0 to n - 1 |

### Memory

There are 1024 memory slots, 0 to 1023. Addresses outside that range wrap around.

| Instruction | Result |
|---|---|
| `load r address` | r = memory[address] |
| `store address v` | memory[address] = v |

### Flow

| Instruction | Result |
|---|---|
| `jmp label` | Go to label |
| `jeq a b label` | Go if a = b |
| `jne a b label` | Go if a is not b |
| `jlt a b label` | Go if a < b |
| `jge a b label` | Go if a >= b |
| `jgt a b label` | Go if a > b |
| `jle a b label` | Go if a <= b |
| `call label` | Go to label and remember where you were |
| `ret` | Go back. Calls can be 16 deep. |
| `frame` | Show the picture and wait for the next frame |
| `over score` | Game over with this score |
| `halt` | Leave the game and return to the menu |

The last line of a program must be `jmp`, `ret`, `halt` or `over`. A `ret` without a `call`, or a 17th nested `call`, stops the game with `BAD CART`.

### Buttons

| Instruction | Result |
|---|---|
| `key r button` | r = 1 while the button is held, else 0 |
| `press r button` | r = 1 only on the frame it is first pressed |

| Number | Button | PC keyboard |
|---|---|---|
| 0 | Up | Up arrow, W |
| 1 | Down | Down arrow, S |
| 2 | Left | Left arrow, A |
| 3 | Right | Right arrow, D |
| 4 | Action | Space, Z. `press` also sees Enter. |
| 5 | Second action | X |

Esc, pause and volume are handled by Bricky OS, so a game does not need them.

### Drawing

The screen is 320 wide and 240 tall. `0 0` is the top left. The board is a grid of 10 x 20 bricks, each 11 pixels, with its first brick at pixel `40 10`. Anything drawn off the screen or board is cut off.

| Instruction | Draws |
|---|---|
| `cls color` | Fills the screen |
| `rect x y width height color` | A filled rectangle, in pixels |
| `spr x y sprite` | A sprite, in pixels |
| `text x y "WORDS" color` | Text, 6 pixels per letter |
| `num x y value color` | A number |
| `board` | The empty board and its border |
| `cell column row color` | One brick on the board |
| `shape column row mask width color` | Several bricks at once |
| `map` | The tilemap as bricks on the board |
| `mget r column row` | Not drawing: r = the tilemap color there, 0 if empty or outside |

The font has capital letters, digits and common punctuation. Small letters show as capitals. Text cannot contain `"`.

`shape` reads `mask` as bits, counting from 1, 2, 4, 8 and so on, filling a box `width` bricks wide (1 to 8) row by row, up to 32 bricks. For a T shape 3 wide, the top row is 1 + 2 + 4 and the middle of the second row is 16, so the mask is 23:

```
shape 3 0 23 3 9
```

### Colors

| Number | Color | Number | Color |
|---|---|---|---|
| 0 | Background (dark navy) | 8 | Blue |
| 1 | Faint brick | 9 | Purple |
| 2 | White | 10 (a) | Gray |
| 3 | Red | 11 (b) | Dim gray |
| 4 | Orange | 12 (c) | Black |
| 5 | Yellow | 13 (d) | Pure white |
| 6 | Green | 14 (e) | Slate |
| 7 | Cyan | 15 (f) | Brown |

Letters in brackets are for sprites and tilemaps. In instructions, write the number.

### Sound

| Instruction | Result |
|---|---|
| `beep frequency milliseconds` | A short tone, at most 2000 ms. It plays over music. |
| `music track` | Plays a track on repeat. `music -1` stops it. |

Call `music` once when the game starts. Calling it every frame restarts the tune every frame.

## Examples

| File | Shows |
|---|---|
| `examples/serpent.basm` | Memory, random numbers, drawing with rectangles |
| `examples/starguard.basm` | Sprites and shooting |
| `examples/gemhollow.basm` | Tilemap, sprites, music and an enemy that chases you |

## Common errors

| Message | Fix |
|---|---|
| `'x' is not a register` | Add `x` to a `reg` line |
| `unknown label` | Check the spelling, labels are case sensitive |
| `the program can run past its last line` | End with `jmp`, `ret`, `halt` or `over` |
| `the title is longer than 15 characters` | Shorten it |
| `expected a row of 8 characters` | Every sprite row needs exactly 8 |

## License

MIT, see `LICENSE`. Games you write are yours.
