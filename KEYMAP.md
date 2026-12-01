# Keymap

What this fork's keymap does. One layout serves a Mac on Bluetooth profile 1 and a Windows PC on profile 2. For building, flashing and the full layer-colour table, see the [upstream README](README.md). The bindings are in [config/adv360.keymap](config/adv360.keymap). Numbers in brackets are key positions from [assets/key-positions.md](assets/key-positions.md).

<details>
<summary>Diagram of every layer</summary>

![Every layer of the keymap, from Base to Fn Win, and the Caps Lock and Caps Word combos](keymap-drawer/adv360.svg)

</details>

CI draws the diagram from the keymap with [keymap-drawer](https://github.com/caksoylar/keymap-drawer) whenever the keymap changes. In each key, the middle legend is the tap, the bottom one the hold and the top one what the key types with Shift. "toggle" under a layer's name means a tap turns that layer on or off. ▽ passes the key through to the layer below, and the highlighted key is the one you hold to reach the layer. Edits saved from Clique or ZMK Studio aren't in it.

## Mac and Windows

| Keys | Bluetooth profile | Layer |
| --- | --- | --- |
| Mod+1 | 1 | Base (Mac) |
| Mod+2 | 2 | Win |
| Mod+3, Mod+4, Mod+5 | 3, 4, 5 | unchanged |

- Mod+1 and Mod+2 also turn off Keypad and Mods off.
- The key right of T (20) turns Win on or off without changing the Bluetooth profile, for example over USB.
- Layers aren't saved, so the keyboard always starts on Base. The profile is saved about 30 s after a switch, so if the keyboard starts on profile 2, press Mod+2 again. Selecting the profile that's already active doesn't disconnect it.
- Win sits on top of Base and only replaces the keys that differ on Windows. On the PC, kanata provides the home-row mods, Shift selection, [Caps Lock from both Shifts](#caps-lock-mac), [Caps Word from F and J](#caps-word-mac), Shift+Backspace as Delete, Vim layer and Meh holds, so Win has a plain key in each of those places. Windows gets no Hyper, because Ctrl+Shift+Alt+Win is its Office key.

## Thumb keys

| Key | Base (Mac) | Win |
| --- | --- | --- |
| Left thumb, upper pair (35, 36) | Cmd, Opt | Ctrl, Alt |
| Right thumb, upper pair (37, 38) | Opt, Cmd | Alt, Ctrl |
| Home (52), PgUp (53) | tap: key, hold: Ctrl | tap: key, hold: Win |
| Backspace (65) | tap: key, hold: [Vim layer](#vim-layer-mac), with Shift: [Delete](#shiftbackspace-mac) | key |
| Space (70) | tap: key, hold: [Vim layer](#vim-layer-mac) | key |
| Del (66), Enter (69) | tap: key, hold: Meh (Ctrl+Opt+Shift) | key |
| End (67), PgDn (68) | tap: key, hold: Hyper (Ctrl+Opt+Cmd+Shift) | key |

On Base:

- Backspace, Space, Del, End, PgDn and Enter start their hold only when you press another key while holding them. Held on their own, they type their key once when you let go.
- To repeat Backspace, Del, End, PgDn or Enter, tap the key, then press and hold it straight away.
- While you type they stay plain keys: if you pressed another key less than 150 ms earlier, they type their key.
- Hyper and Meh only reach the computer once you press another key, so they don't work with the mouse.
- Meh is on Del and Enter, and Hyper on End and PgDn. You press Del and Enter while typing, so they can turn into a hold by accident, and Hyper with some keys starts macOS diagnostics (see [Hyper keys macOS uses](#hyper-keys-macos-uses)). macOS doesn't use Meh, and kanata puts Meh on Del and Enter on the PC too.

## Hyper keys macOS uses

macOS keeps these Hyper combinations for its own diagnostics:

| Hyper + | What macOS does |
| --- | --- |
| . (period) | runs a full sysdiagnose: the screen flashes, the Mac collects diagnostics for a few minutes, then Finder shows an archive of about 300 MB in `/private/var/tmp` |
| , (comma) | also triggers a sysdiagnose |
| / (slash) | also triggers a sysdiagnose |
| W | runs Wi-Fi diagnostics and saves an archive of a few hundred MB in `/private/var/tmp` |

- `man sysdiagnose` documents Hyper+period. Apple doesn't document slash or W. `man tailspin` lists Hyper+comma as the key for saving a trace of recent activity, which only works while tailspin is turned on; it's off by default (`tailspin info`).
- The archives stay in `/private/var/tmp` until you delete them.
- macOS doesn't use Meh (Ctrl+Opt+Shift): Apple's list of Mac keyboard shortcuts has none. VoiceOver commands use Ctrl+Opt with Shift, but only while VoiceOver is on.

## Home-row mods (Mac)

| Key | A | S | D | F | J | K | L | ; |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hold | Ctrl | Opt | Cmd | Shift | Shift | Cmd | Opt | Ctrl |

- A held key acts as a modifier only with a key on the other hand or a thumb key. For Cmd+C, hold K and press C. For the left-hand mods, = and the ← → keys also count as the other hand.
- While you type they stay letters: if you pressed another key less than 150 ms earlier (250 ms for A, S, L and ;), the key types its letter.
- Ctrl and Opt (A, S, L, ;) take 500 ms to count as held on their own; Cmd and Shift take 200 ms. If you hold A, S, L or ; and let go without pressing another key, it types its letter.
- Ctrl and Opt from A, S, L and ; only reach the computer once you press another key, so they don't work with the mouse. For Ctrl+click or Opt+drag, hold Home or PgUp (Ctrl) or an Opt thumb key. Cmd and Shift from D, F, J and K do work with the mouse once held for 200 ms.
- Pressed together, F and J turn on [Caps Word](#caps-word-mac).

## Shift selection (Mac)

Both Shift keys are still Shift when held. Tap one several times to select text towards its side:

| Taps | Left Shift | Right Shift |
| --- | --- | --- |
| 2 | previous word | next word |
| 3 | to start of line | to end of line |
| 4 | to start of document | to end of document |

A single tap does nothing. Tap quickly: the taps need to be about 200 ms apart or less.

## Caps Lock (Mac)

Hold one Shift and press the other within 200 ms to turn Caps Lock on or off, as kanata does on the PC. Either Shift can go first, and the Caps Lock LED on the left half shows the result.

- Nothing may happen in between: pressing or letting go of another key cancels it. Rolling from one Shift into the other while typing capitals stays Shift.
- Only the two Shift keys count, not F and J held as Shift. F and J together are [Caps Word](#caps-word-mac).
- The keyboard holds the first Shift back while it waits for the other, so it waits only as long as a Shift takes to count as held. After 200 ms, the other Shift is just Shift.
- Once Caps Lock changes, neither key is Shift until you let go of it.
- The keyboard holds Caps Lock down for 150 ms, because macOS ignores a shorter press when it turns Caps Lock on.
- It works on Base and Mods off, not on Keypad, Fn or the Vim layer. The Caps Lock key (62) works as before.

## Caps Word (Mac)

Press F and J together to type the next word in capitals, such as MAX_SIZE. C on the [Vim layer](#vim-layer-mac) turns on the same Caps Word.

- Press them within 40 ms of each other, after a pause: as with the [home-row mods](#home-row-mods-mac), if you pressed another key less than 150 ms earlier, F and J type their letters. Either key can go first, but pressing or letting go of a key in between cancels it.
- Letters come out as capitals and digits as digits. _, Backspace and Delete keep it on, and any other key ends it, such as Space, Enter, - or punctuation. Shift, the other modifiers and pauses don't end it. To end it early, press F and J together again.
- For _, hold the left Shift and press -. With the right Shift, the _ ends Caps Word.
- The Caps Lock LED stays off: Caps Word sends Shift with each letter instead of turning on Caps Lock.
- F and J are also the home-row Shifts. If you hold J for a capital F and press F less than 40 ms later, Caps Word turns on instead, so hold J a moment longer first, or use a Shift key. The same goes for F and a capital J.
- It works on Base and Mods off, not on Keypad, Fn or the Vim layer, where F and J are Shift and ↓.
- Win sends F and J to the PC as plain keys, and kanata turns them into the same chord there: less than 40 ms apart, after a 150 ms pause, and only while its home-row mods are on. kanata's Caps Word works a little differently: - types _, and Shift or 2 s without a key ends it. Its Vim layer's C turns it on too.

## Shift+Backspace (Mac)

With Shift held, Backspace types Delete, as kanata does on the PC. Either Shift key counts, and so do F and J held as Shift.

- Shift is left out of the Delete, but Opt stays: Opt+Shift+Backspace deletes the next word. With the home-row mods, hold S and F and tap Backspace.
- Hold Backspace to repeat Delete; there's no need to tap it first. With Shift held, Backspace doesn't start the Vim layer; Space still does.
- With Ctrl or Cmd held too, Backspace stays Backspace, so Cmd+Shift+Backspace still empties the Trash in Finder. Meh+Backspace and Hyper+Backspace don't change either, since both include Ctrl.
- After a Delete, the computer only sees Shift again with your next keypress, so for Shift+click straight after, let go of Shift and press it again.
- On Keypad and the Vim layer, Shift doesn't change Backspace.

## Vim layer (Mac)

Hold Backspace or Space.

| Key | Does | Key | Does |
| --- | --- | --- | --- |
| H J K L | ← ↓ ↑ → | W, B | next, previous word |
| 0, 4 | start, end of line | S, F | Opt, Shift: hold with H J K L to move by word or select |
| Y, P | copy, paste | D | cut |
| U, R | undo, redo | X | delete forward |
| / | find | C | [Caps Word](#caps-word-mac) |
| Tab | Cmd+Tab | Backspace (while holding Space) | delete previous word |
| Esc | Esc | Enter | Enter |
| Q, held | quit app (Cmd+Q) | M, held | [Mods off](#mods-off) on or off |

## Mods off

On the Vim layer, or with [Fn](#fn-layer) held, hold M for about a third of a second to turn the home-row mods into plain letters. Do it again, or press Mod+1, to turn them back on. Everything else keeps working.

## Keypad

The top-row key right of 5 (6) turns it on or off. The right half becomes a number pad: 7 8 9 on U I O, 4 5 6 on J K L, 1 2 3 on M , . and 0 on Space, with . on [, Num Lock, =, / and * on 7 8 9 0, and −, + and Enter on P ; /. The rest of the keyboard has plain keys with no holds, except the upper thumb keys, which keep their Base or Win modifiers.

## Fn layer

Hold either outer bottom corner key (60, 75). The top row from = to - gives F1 to F12. The other keys do what kanata's system layer does on the PC (hold ˋ there), with macOS shortcuts on the Mac. On Windows, the Fn Win layer swaps in the Windows shortcuts.

| Key | Mac | Windows |
| --- | --- | --- |
| H, L | previous, next track | same |
| J, K | volume down, up | same |
| ; | mute | same |
| Backspace, Space | play/pause | same |
| ' | mute in Teams (Cmd+Shift+M) | mute the microphone (Win+Alt+K) |
| T | Force Quit (Opt+Cmd+Esc) | Task Manager (Ctrl+Shift+Esc) |
| U | Accessibility Shortcuts (Opt+Cmd+F5) | Accessibility settings (Win+U) |
| V | clipboard history in Spotlight (Cmd+Space, then Cmd+4) | clipboard history (Win+V) |
| S | screenshot of an area to the clipboard (Ctrl+Shift+Cmd+4) | snip an area (Win+Shift+S) |
| F | screenshot of the whole screen to a file (Shift+Cmd+3) | screenshot to a file (Win+PrtSc) |
| R | Screenshot toolbar, which also records (Shift+Cmd+5) | record the screen (Win+Shift+R) |
| O | Sound settings (Opt+Volume Up) | sound output (Win+Ctrl+V) |
| P | Displays settings (Opt+Brightness Up) | project to a display (Win+P) |
| Q, held | lock the screen (Ctrl+Cmd+Q) | lock (Win+L) |
| Z | power key, see below | held: sleep (Win+X, then U, S) |
| M, held | [Mods off](#mods-off) on or off | nothing |
| A, I, N | nothing | Quick Settings, Settings, notifications (Win+A, Win+I, Win+N) |
| C | nothing | Cast (Win+K) |
| X | nothing | Win+X menu |

- "Held" means about a third of a second. A quick tap does nothing.
- Each key sends its shortcut once, however long you hold it. Only the volume keys repeat.
- Every other letter, symbol and arrow key, plus Tab, ˋ and Caps Lock, does nothing. Esc, Shift, the Fn keys and the thumb keys other than Backspace and Space work as usual.
- On the Mac, Z is the power key: macOS ignores a quick press, sleeps on a deliberate press and shows the restart and shut down prompt on a long press. With Ctrl or Cmd held it does nothing, because Ctrl+Cmd+power restarts the Mac without asking to save.
- V on the Mac needs clipboard history turned on in Spotlight's settings.

## Mod layer

Hold Mod, the top-row key left of 6 (7).

| Key | Does |
| --- | --- |
| 1 to 5 | Bluetooth profile, see [Mac and Windows](#mac-and-windows) |
| = | send keystrokes over USB or Bluetooth, see below |
| Right thumb, upper left (37), held for 1 s | clear the active profile's pairing |
| Key right of T (20), key left of Y (21) | bootloader for the left, right half |
| Esc | unlock ZMK Studio and Clique |
| V | type the firmware version |
| Key left of H (39), held | show the battery level, see [LEDs](#leds) |
| Enter | backlight on or off |
| ↑, ↓ | backlight brighter, dimmer |
| Space | status LEDs on or off |

While the left half is plugged into a computer and a Bluetooth profile is connected too, keystrokes go over USB. Mod+= switches them to Bluetooth, and pressing it again switches back. The keyboard remembers the choice. When only USB or only Bluetooth is connected, that one is used.

## LEDs

Each half has a layer LED that shows the highest layer that's on:

| # | Layer | Left, right |
| ---: | --- | :---: |
| 0 | Base | <img valign='middle' src='assets/swatches/000000.svg'/> <img valign='middle' src='assets/swatches/000000.svg'/> |
| 1 | Win | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/FFFFFF.svg'/> |
| 2 | Mods off | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/0000FF.svg'/> |
| 3 | Keypad | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/00FF00.svg'/> |
| 4 | Fn | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/FF0000.svg'/> |
| 5 | Mod | <img valign='middle' src='assets/swatches/FF00FF.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> |
| 6 | Vim | <img valign='middle' src='assets/swatches/00FFFF.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> |
| 7 | Fn Win | <img valign='middle' src='assets/swatches/FFFF00.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> |

- Keypad, Fn and Mod sit above Win and Mods off, so they show the same colour on the Mac and on Windows. The exception is Fn on Windows: holding it also turns on Fn Win, so the LED shows yellow.
- The left half also has a Caps Lock LED and a Bluetooth LED: profile 1 white, 2 blue, 3 red, 4 green, 5 off. It blinks fast while the profile isn't paired, and slowly while it's paired but not connected.
- The right half also has Num Lock and Scroll Lock LEDs. All its LEDs blink red while it isn't connected to the left half.
- While you hold Mod and key 39, each half shows its own battery level: green at 80 % or more, yellow at 50 % or more, orange at 20 % or more, red below that.

## Clique and ZMK Studio

Edits saved from Clique or ZMK Studio are stored on the keyboard and applied over the flashed keymap at every start, so flashing doesn't remove them. If a flashed change doesn't show up, that key was probably edited in Clique. Each edit belongs to a layer number, so reordering the layers in the keymap moves saved edits onto other layers.

"Restore Stock Settings" (unlock first with Mod+Esc) deletes those edits, along with saved layer names and order. It can't be undone, so copy any edit worth keeping into `config/adv360.keymap`, flash, and then restore. Bluetooth pairings and lighting aren't affected.

## Changing the keymap

- Keymap changes only need the left half: run `make left`, then flash it with `bin/flash.sh left` (see [Flashing from a Mac](#flashing-from-a-mac)).
- Put Windows-only differences on the Win layer, and Windows versions of Fn's system keys on Fn Win. Keep Win and Mods off below Keypad, Fn and Mod in the layer order, so those layers work the same on both computers; see [AGENTS.md](AGENTS.md).
- Update this file when a change alters how a key or layer behaves. `README.md` stays as upstream's, so syncing the fork never conflicts on it.
- CI redraws the [diagram](keymap-drawer/adv360.svg) and commits it after each keymap change, so pull before your next push. A new macro or Fn shortcut needs a legend in `keymap_drawer.config.yaml`. To check the diagram before pushing, run `open "$(bin/draw.sh)"`.

## Flashing from a Mac

`bin/flash.sh left` (or `right`) flashes a half from Terminal. It takes that half's newest build in `firmware/`, or the file you name after `left` or `right`.

- If files the build uses changed after that build, for example after a keymap edit or a `git pull`, it lists them and asks before flashing. For the right half, only its Kconfig, the board files and `west.yml` count.
- It tells you how to put the half in bootloader mode and waits for its drive.
- It checks which half is in bootloader mode by its USB serial number, so it won't put one half's firmware on the other half. It reads the left half's serial while that half works normally on USB, and saves it in `~/.config/adv360-flash/halves`. The first time, have the left half connected by USB and working when you start the script, even to flash the right half. The right half's drive is the one that isn't the left half's, and the script saves its serial too. You never type anything while a half is in bootloader mode.
- It copies the file and checks that the drive went away, which means the half restarted with the new firmware. For the left half, it then shows what Mod+V should type.

You can also copy the file to the drive in Finder, but Finder may then say that "some data … can't be read or written (Error code -36)". That's harmless. The half's drive isn't a real disk: it writes the firmware to flash as the file arrives and restarts the half as soon as it has all of it, while Finder is still finishing the copy.

- If the drive went away and the half restarted, the flash is complete. It only failed if the drive is still there after the error; then copy the file again.
- To check what the left half runs, press Mod+V in an empty text field. It types the version and then Enter: build date, branch, commit and `clique`, for example `20261130-v3.0-0671487-clique`. The date and commit match the file name. A build without Clique ends in `.` instead of `clique`.
- macOS may also say the disk wasn't ejected properly, with the script too. That's harmless as well.
- To copy by hand without the dialog, run `cp -X firmware/<file>.uf2 /Volumes/ADV360PRO/` while the half is in bootloader mode. `-X` leaves out macOS's extra file information, such as the quarantine flag on a file downloaded in a browser (CI's `firmware-clique` artifact, for example). Without it, `cp` writes that information to the drive as a second, hidden file.
