#!/usr/bin/env python3
"""prepare_gpos_card.py - make a Golden Phase OS SD card on Linux (Linux version of prepare_gpos_card.ps1).

Layout (same as the Windows script):
  partition 1: FAT32 (0x0C), bootable, from 1 MiB to the journal, label GPOS   -> BOOT.BIN goes here
  partition 2: GPOS journal (0xDA), the last 8 MiB of the card                 -> zero-filled, the OS uses it

THIS ERASES THE WHOLE SD CARD. Needs root (sudo) and the tools sfdisk, mkfs.vfat (dosfstools), mount.

  Dry run (changes nothing, shows what would happen):
    sudo python3 prepare_gpos_card.py --device /dev/sdX --image GPOS_v2.1_PZ7020_BOOT.BIN
  Real run:
    sudo python3 prepare_gpos_card.py --device /dev/sdX --image GPOS_v2.1_PZ7020_BOOT.BIN --execute --confirm-erase /dev/sdX

Find your card with:  lsblk -o NAME,SIZE,TRAN,RM,MODEL
"""
import argparse, hashlib, os, shutil, subprocess, sys, tempfile, time

EXPECTED_SHA256 = "eec6b35b858d11e6d995f2e4c2aacfcf78c673625997a7eb1cab1fb684472281"
# Same layout as prepare_gpos_card.ps1: FAT32 from 1 MiB to the journal, 8 MiB journal at the very END of the card.
S0, JOURNAL_SECTORS = 2048, 16384
NEED = 2097152                       # 1 GiB sanity floor, same as the Windows tool


def fail(msg):
    sys.exit(f"STOPPED: {msg}")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def run(cmd, **kw):
    print("  $ " + " ".join(cmd))
    return subprocess.run(cmd, check=True, **kw)


def part(dev, n):
    # /dev/sdb -> /dev/sdb1 ; /dev/mmcblk0 -> /dev/mmcblk0p1
    return f"{dev}p{n}" if dev[-1].isdigit() else f"{dev}{n}"


def main():
    ap = argparse.ArgumentParser(description="Make a Golden Phase OS SD card (Linux).")
    ap.add_argument("--device", required=True, help="EDIT: the whole SD card, e.g. /dev/sdb or /dev/mmcblk0 (not a partition)")
    ap.add_argument("--image", required=True, help="EDIT: path to GPOS_v2.1_PZ7020_BOOT.BIN")
    ap.add_argument("--execute", action="store_true", help="really build the card (otherwise dry run)")
    ap.add_argument("--confirm-erase", default="", help="must repeat --device to erase it")
    a = ap.parse_args()
    dev = a.device

    # 1. check the image
    if not os.path.isfile(a.image):
        fail(f"image not found: {a.image}")
    img_hash = sha256(a.image)
    if img_hash != EXPECTED_SHA256:
        fail(f"image SHA-256 {img_hash} does not match the release. Download it again.")

    # 2. check the device: whole removable disk, not mounted as system, big enough
    name = os.path.basename(dev)
    sysdir = f"/sys/block/{name}"
    if not os.path.isdir(sysdir):
        fail(f"{dev} is not a whole disk (use /dev/sdX or /dev/mmcblkN, not a partition)")
    size = int(open(f"{sysdir}/size").read()) * 512
    removable = open(f"{sysdir}/removable").read().strip() == "1"
    if not removable and not name.startswith("mmcblk"):
        fail(f"{dev} is not reported as removable; refusing to erase it")
    if size < NEED * 512:
        fail("card is too small")
    dev_sectors = size // 512
    s1 = ((dev_sectors - JOURNAL_SECTORS) // 2) * 2          # journal = the last 8 MiB of the card
    fat_sectors = ((s1 - S0) * 512 // (1 << 20)) * 2048       # FAT32 = everything from 1 MiB up to the journal, whole MiB
    mounts = open("/proc/mounts").read()
    for line in mounts.splitlines():
        src, mnt = line.split()[:2]
        if src.startswith(dev) and mnt in ("/", "/boot", "/home"):
            fail(f"{dev} holds a system mount ({mnt})")

    print(f"DISK   : {dev}  {size / 1e9:.1f} GB  removable")
    print(subprocess.run(["lsblk", "-o", "NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT", dev], capture_output=True, text=True).stdout)
    print(f"IMAGE  : {a.image}  sha256 {img_hash} (matches the release)")
    print(f"LAYOUT : FAT32 {fat_sectors * 512 / (1 << 30):.2f} GiB at 1 MiB (label GPOS) + 8 MiB GPOS journal (type 0xDA) at the end of the card")
    if not a.execute:
        print(f"DRY RUN: nothing changed. To build the card, add:  --execute --confirm-erase {dev}")
        return

    # 3. safety for the real run
    if os.geteuid() != 0:
        fail("run with sudo")
    if a.confirm_erase != dev:
        fail(f"--confirm-erase must be {dev}")
    for tool in ("sfdisk", "mkfs.vfat", "mount", "umount"):
        if not shutil.which(tool):
            fail(f"missing tool: {tool} (install util-linux and dosfstools)")

    # 4. unmount, partition, format
    for line in mounts.splitlines():
        src, mnt = line.split()[:2]
        if src.startswith(dev):
            run(["umount", src])
    layout = (
        "label: dos\n"
        f"start={S0}, size={fat_sectors}, type=c, bootable\n"
        f"start={s1}, size={JOURNAL_SECTORS}, type=da\n"
    )
    run(["sfdisk", "--wipe", "always", dev], input=layout, text=True)
    run(["partprobe", dev]) if shutil.which("partprobe") else time.sleep(2)
    time.sleep(2)
    run(["mkfs.vfat", "-F", "32", "-n", "GPOS", "-s", "8", part(dev, 1)])

    # 5. zero the journal partition
    with open(part(dev, 2), "r+b") as j:
        j.write(b"\0" * (JOURNAL_SECTORS * 512))
        j.flush(); os.fsync(j.fileno())

    # 6. copy BOOT.BIN and verify it
    mnt = tempfile.mkdtemp(prefix="gpos_card_")
    run(["mount", part(dev, 1), mnt])
    try:
        shutil.copyfile(a.image, os.path.join(mnt, "BOOT.BIN"))
        os.sync()
        if sha256(os.path.join(mnt, "BOOT.BIN")) != img_hash:
            fail("BOOT.BIN on the card does not match the image")
    finally:
        run(["umount", mnt]); os.rmdir(mnt)
    print("DONE: card ready.  BOOT.BIN verified  +  8 MiB GPOS journal partition.")
    print("NEXT: put the card in the board, set the boot jumpers to SD, open the serial port at 115200 8-N-1, power on.")


if __name__ == "__main__":
    main()
