#!/usr/bin/env bash

# Flashes one half of the Advantage 360 Pro from a Mac; see "Flashing from a Mac" in
# KEYMAP.md. Usage: bin/flash.sh left|right [file.uf2]
#
# For testing with a disk image instead of the keyboard (see AGENTS.md):
#   ADV360_FLASH_WAIT             seconds to wait for the drive (default 120)
#   ADV360_FLASH_RESTART_WAIT     seconds to wait for the drive to go away (default 20)
#   ADV360_FLASH_SERIAL           use this instead of the drive's USB serial number;
#                                 set but empty, it acts like a serial that can't be read
#   ADV360_FLASH_KEYBOARD_SERIAL  use this instead of the USB serial number of the left
#                                 half running normally; set but empty, it acts like no
#                                 left half on USB
#   XDG_CONFIG_HOME               the saved serials are in its adv360-flash/halves

set -u

die() {
    echo "flash.sh: $*" >&2
    exit 1
}

usage() {
    echo "Usage: bin/flash.sh left|right [file.uf2]" >&2
    exit 2
}

[ "$(uname)" = Darwin ] || die "this script only runs on macOS"
[ $# -eq 1 ] || [ $# -eq 2 ] || usage
half=$1
case "$half" in
    left) other=right build_cmd="make left" ;;
    right) other=left build_cmd=make ;;
    *) usage ;;
esac

file=
if [ $# -eq 2 ]; then
    [ -f "$2" ] || die "no such file: $2"
    file="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
fi
repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo" || exit 1
python3 -c '' 2>/dev/null || die "needs python3 to read USB serial numbers; xcode-select --install installs it"

# Without a file, the newest build of this half
if [ -z "$file" ]; then
    for f in firmware/*-"$half"*.uf2; do
        [ -f "$f" ] || continue
        if [ -z "$file" ] || [ "$f" -nt "$file" ]; then
            file=$f
        fi
    done
    [ -n "$file" ] || die "no $half-half build in firmware/; run $build_cmd first"
    file="$repo/$file"
fi
name=$(basename "$file")
case "$name" in
    *-"$other"*) die "$name is a $other-half build" ;;
esac

# A UF2 file is 512-byte blocks. Each starts with two magic numbers and the flags; the
# block count is at byte 24, and with flag 0x2000 the family ID is at byte 28.
size=$(stat -f %z "$file")
read -r magic0 magic1 flags _ _ _ blocks family <<< "$(od -An -N32 -tx4 -v "$file" | tr '\n' ' ')"
[ "$magic0 $magic1" = "0a324655 9e5d5157" ] && [ "$size" -ge 512 ] && [ $((size % 512)) -eq 0 ] ||
    die "$name isn't a UF2 file"
[ $((0x$blocks * 512)) -eq "$size" ] || die "$name is incomplete: it has $((size / 512)) of its $((0x$blocks)) blocks"
[ $((0x$flags & 0x2000)) -ne 0 ] && [ "$family" = ada52840 ] || die "$name isn't built for the nRF52840"

age=$(($(date +%s) - $(stat -f %m "$file")))
if [ "$age" -lt 120 ]; then
    age="$age s"
elif [ "$age" -lt 7200 ]; then
    age="$((age / 60)) min"
elif [ "$age" -lt 172800 ]; then
    age="$((age / 3600)) h"
else
    age="$((age / 86400)) days"
fi
echo "Firmware: $name ($age old)"

# A build in firmware/ lacks changes made after it to the files it was built from. The
# right half only needs a new build after changes to its Kconfig, the board files or
# west.yml (AGENTS.md).
case "$file" in
    "$repo"/firmware/*)
        if [ "$half" = left ]; then
            changed=$(find config -type f -newer "$file" ! -name '.*' ! -name '*right*' \
                ! -name version.dtsi ! -name keymap.json ! -name info.json)
        else
            changed=$(find config/west.yml config/boards -type f -newer "$file" ! -name '.*' ! -name '*left*')
        fi
        if [ -n "$changed" ]; then
            echo "These files changed after this build, so it doesn't have those changes:"
            while IFS= read -r path; do
                echo "  $path"
            done <<< "$changed"
            printf 'Flash it anyway? [y/N] '
            read -r answer || answer=
            case "$answer" in
                y | Y | yes) ;;
                *) die "nothing flashed; run $build_cmd first" ;;
            esac
        fi
        ;;
esac

halves=${XDG_CONFIG_HOME:-$HOME/.config}/adv360-flash/halves
case "$halves" in
    "$HOME"/*) halves_shown="~${halves#"$HOME"}" ;;
    *) halves_shown=$halves ;;
esac

saved() {
    [ -f "$halves" ] && sed -n "s/^$1=//p" "$halves" | head -n 1
}

save() {
    mkdir -p "$(dirname "$halves")" || die "can't create $(dirname "$halves_shown")"
    {
        [ -f "$halves" ] && grep -v "^$1=" "$halves"
        echo "$1=$2"
    } > "$halves.new" || die "can't save the serial in $halves_shown"
    mv "$halves.new" "$halves" || die "can't save the serial in $halves_shown"
}

# The halves are told apart by their USB serial number, the nRF52840's chip ID. The
# bootloader reports it, and so does the left half running normally, when it shows up on
# USB as Adv360 Pro with the vendor and product IDs in the board's defconfig files. The
# right half's build has USB too, named Adv360 Pro rt (ZMK_KEYBOARD_NAME in
# Kconfig.defconfig), so the name tells them apart. Prints the left half's serial if
# exactly one is connected.
keyboard_serial() {
    python3 - 2>/dev/null <<'EOF'
import plistlib, subprocess

found = set()

def walk(node):
    if (node.get("IOObjectClass") == "IOUSBHostDevice" and node.get("idVendor") == 0x29EA
            and node.get("idProduct") == 0x0362 and node.get("USB Product Name") == "Adv360 Pro"):
        found.add(node.get("USB Serial Number") or node.get("kUSBSerialNumberString") or "")
    for child in node.get("IORegistryEntryChildren", []):
        walk(child)

roots = plistlib.loads(subprocess.run(["ioreg", "-a", "-l", "-r", "-c", "IOUSBHostDevice"],
                                      capture_output=True, check=True).stdout)
for root in roots if isinstance(roots, list) else [roots]:
    walk(root)
if len(found) == 1:
    print(found.pop())
EOF
}

left=$(saved left)
right=$(saved right)

learn_left() {
    [ -z "$left" ] || return 0
    if [ -n "${ADV360_FLASH_KEYBOARD_SERIAL+set}" ]; then
        left=$ADV360_FLASH_KEYBOARD_SERIAL
    else
        left=$(keyboard_serial)
    fi
    [ -n "$left" ] || return 0
    save left "$left"
    echo "Saved the left half's USB serial number, $left, in $halves_shown."
}

# The right half's drive is the one that isn't the left half's
learn_left
[ "$half" = left ] || [ -n "$left" ] ||
    die "the script doesn't know the left half's USB serial number yet, so it couldn't tell the right half's drive from the left half's. Connect the left half by USB and run this again. It saves the serial, so after that the left half can be on Bluetooth."

# Both halves' bootloaders mount as ADV360PRO (a second one as "ADV360PRO 1"), so the
# drive is found by the Board-ID in its INFO_UF2.TXT. The factory bootloader (0.4.0,
# 2022) says nRF52840-ADV360PRO-v1; the adv360pro board in newer bootloader sources says
# kinesis-adv360pro.
scan() {
    count=0
    drive=
    for info in /Volumes/*/INFO_UF2.TXT; do
        grep -qi '^Board-ID:.*adv360' "$info" 2>/dev/null || continue
        count=$((count + 1))
        drive=${info%/INFO_UF2.TXT}
    done
}

scan
if [ "$count" -eq 0 ]; then
    if [ "$half" = left ]; then
        echo "Connect the left half by USB, then hold Mod (the key left of 6) and press the key right of T."
    else
        echo "Connect the right half by USB with the left half on, then hold Mod (the key left of 6) and press the key left of Y."
    fi
    echo "The half's reset button works too. Waiting for its drive..."
    wait_s=${ADV360_FLASH_WAIT:-120}
    deadline=$(($(date +%s) + wait_s))
    while scan; [ "$count" -eq 0 ]; do
        learn_left
        if [ "$(date +%s)" -ge "$deadline" ]; then
            for info in /Volumes/*/INFO_UF2.TXT; do
                [ -e "$info" ] || continue
                id=$(grep -m 1 '^Board-ID:' "$info" 2>/dev/null | tr -d '\r')
                echo "${info%/INFO_UF2.TXT} is a UF2 drive, but not an Adv360 half (${id:-no readable Board-ID})." >&2
            done
            die "no Adv360 drive showed up in $wait_s s"
        fi
        sleep 0.5
    done
fi
[ "$count" -eq 1 ] || die "$count Adv360 halves are in bootloader mode; unplug all but the $half half and run this again"
echo "Found the drive: $drive"

# The USB serial number of the device behind mount point $1: the nRF52840's chip ID,
# so each half has its own. Prints nothing if it can't be read.
usb_serial() {
    python3 - "$1" 2>/dev/null <<'EOF'
import plistlib, subprocess, sys

def plist(*cmd):
    return plistlib.loads(subprocess.run(cmd, capture_output=True, check=True).stdout)

disk = plist("diskutil", "info", "-plist", sys.argv[1]).get("ParentWholeDisk")
found = []

def has_disk(node):
    return node.get("BSD Name") == disk or any(
        has_disk(child) for child in node.get("IORegistryEntryChildren", []))

def walk(node):
    if node.get("IOObjectClass") == "IOUSBHostDevice" and has_disk(node):
        found.append(node)
    for child in node.get("IORegistryEntryChildren", []):
        walk(child)

roots = plist("ioreg", "-a", "-l", "-r", "-c", "IOUSBHostDevice")
for root in roots if isinstance(roots, list) else [roots]:
    walk(root)
# The last match is the device itself, not a hub it's plugged into
if disk and found:
    print(found[-1].get("USB Serial Number") or found[-1].get("kUSBSerialNumberString") or "")
EOF
}

if [ -n "${ADV360_FLASH_SERIAL+set}" ]; then
    serial=$ADV360_FLASH_SERIAL
else
    serial=$(usb_serial "$drive")
fi
if [ "$half" = left ]; then
    mine=$left theirs=$right
else
    mine=$right theirs=$left
fi
if [ -z "$serial" ]; then
    die "can't read the drive's USB serial number, so the script can't tell which half it is, and flashed nothing"
elif [ "$serial" = "$mine" ]; then
    echo "It's the $half half (USB serial $serial)."
elif [ "$serial" = "$theirs" ]; then
    die "that's the $other half (USB serial $serial). Run bin/flash.sh $other, or put the $half half in bootloader mode instead."
elif [ -n "$mine" ]; then
    die "that drive (USB serial $serial) isn't the $half half saved in $halves_shown ($mine). If it's the $other half, run bin/flash.sh $other. If you replaced the $half half's controller, delete its line in that file and run this again."
elif [ "$half" = left ]; then
    die "the script doesn't know the left half's USB serial number yet, so it can't tell whether this drive (USB serial $serial) is the left half. It reads the serial from the left half running normally on USB: press the half's reset button, and once the keyboard works again, run this again."
else
    save right "$serial"
    echo "It's the right half: the drive's USB serial number, $serial, isn't the left half's. Saved it in $halves_shown."
fi

# The bootloader writes each block to flash as it arrives and restarts the half once it
# has them all, often before cp is done, so an error from cp doesn't mean much. The
# drive going away does: then the half has the whole file. -X leaves out extended
# attributes, such as a downloaded file's quarantine flag, which would go to the drive
# as a second, hidden file.
[ -e "$drive/INFO_UF2.TXT" ] || die "the drive went away before the copy, so nothing was flashed"
echo "Copying..."
cp_error=$(cp -X "$file" "$drive/" 2>&1)
cp_status=$?
sync
restart_s=${ADV360_FLASH_RESTART_WAIT:-20}
deadline=$(($(date +%s) + restart_s))
while [ -e "$drive/INFO_UF2.TXT" ]; do
    if [ "$(date +%s)" -ge "$deadline" ]; then
        [ "$cp_status" -eq 0 ] || echo "$cp_error" >&2
        die "the drive is still there after $restart_s s, so the $half half didn't take the firmware. Copy it again, or try another cable or USB port."
    fi
    sleep 0.5
done
echo "Done: the $half half restarted with the new firmware."

# Mod+V types the left half's version: build date, branch, commit and build type
# (bin/get_version*.sh), from the same date and commit as the file name.
if [ "$half" = left ]; then
    case "$name" in
        [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-*)
            commit=${name#*-}
            commit=${commit%%-*}
            branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null | cut -c1-4 | tr '[:upper:]' '[:lower:]')
            case "$name" in
                *clique*) kind=clique ;;
                *) kind=... ;;
            esac
            echo "To check, press Mod+V in an empty text field. It should type ${name:0:8}-$branch-$commit-$kind"
            ;;
        *)
            echo "To check, press Mod+V in an empty text field. It types the firmware version."
            ;;
    esac
fi
