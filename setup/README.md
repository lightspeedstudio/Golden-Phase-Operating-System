# SD card setup

Golden Phase OS needs a special SD card layout. These scripts build it and copy the OS image onto it. The Windows script is the LightSpeed Studio card tool; the Linux script makes the same layout.

| Partition | Type | Size | What's on it |
|---|---|---|---|
| 1 | FAT32, active | The whole card except the last 8 MiB | `BOOT.BIN` |
| 2 | GPOS journal (0xDA) | 8 MiB, at the end of the card | The OS's file-system journal (starts empty) |

> ⚠️ **The script erases the whole SD card.** Use a card with nothing you need on it. Both scripts do a dry run first and change nothing until you add the erase confirmation.

## What you need

1. A microSD card
2. The OS image `GPOS_v2.1_PZ7020_BOOT.BIN` from the [Releases](https://github.com/lightspeedstudio/Golden-Phase-Operating-System/releases) page
3. The script for your computer:

| Your computer | Script |
|---|---|
| Windows | [`prepare_gpos_card.ps1`](prepare_gpos_card.ps1) |
| Linux | [`prepare_gpos_card.py`](prepare_gpos_card.py) |

To download a script: open it above, then click the **Download raw file** button (↓) at the top right of the file. Put the script and the `.BIN` in the same folder.

---

## Windows

### 1. Open PowerShell as administrator
Start menu → type **PowerShell** → right-click → **Run as administrator**.

### 2. Go to the folder with the files
```powershell
cd $HOME\Downloads
```

### 3. Find your SD card
```powershell
Get-Disk | Select Number,FriendlyName,SerialNumber,Size
```
Find your card by its **size**. Write down three things: its **Number**, **SerialNumber** and **Size**.
**Never pick disk 0**; that's your computer's own drive.

### 4. Dry run (changes nothing)
Put in **your** three values:
```powershell
powershell -ExecutionPolicy Bypass -File .\prepare_gpos_card.ps1 -DiskNumber 7 -ExpectedSerial 121220160204 -ExpectedSize 62534975488 -Image .\GPOS_v2.1_PZ7020_BOOT.BIN
```
Check that it shows your SD card and the files on it now.

### 5. Build the card
Same line plus `-Execute -ConfirmErase` and your serial number again:
```powershell
powershell -ExecutionPolicy Bypass -File .\prepare_gpos_card.ps1 -DiskNumber 7 -ExpectedSerial 121220160204 -ExpectedSize 62534975488 -Image .\GPOS_v2.1_PZ7020_BOOT.BIN -Execute -ConfirmErase 121220160204
```
It ends with `DONE: card ready`.

If it says diskpart could not format FAT32, your Windows is older than the builds that allow FAT32 over 32 GB. Use a 32 GB card, or the Linux script.

---

## Linux

### 1. Install the tools (once)
```bash
sudo apt install dosfstools util-linux     # Debian / Ubuntu
```

### 2. Find your SD card
```bash
lsblk -o NAME,SIZE,TRAN,RM,MODEL
```
Find your card by its **size**. It's usually `/dev/sdb` or `/dev/mmcblk0`. Use the **whole disk** name, not a partition like `/dev/sdb1`.

### 3. Dry run (changes nothing)
```bash
sudo python3 prepare_gpos_card.py --device /dev/sdX --image GPOS_v2.1_PZ7020_BOOT.BIN
```

### 4. Build the card
```bash
sudo python3 prepare_gpos_card.py --device /dev/sdX --image GPOS_v2.1_PZ7020_BOOT.BIN --execute --confirm-erase /dev/sdX
```
It ends with `DONE: card ready`.

---

## What to edit for your PC

You don't edit inside the scripts. You only change the values you type:

| Value | Windows | Linux | Where it comes from |
|---|---|---|---|
| Your SD card | `-DiskNumber`, `-ExpectedSerial`, `-ExpectedSize`, `-ConfirmErase` | `--device`, `--confirm-erase` | Step 3 |
| The image | `-Image .\GPOS_v2.1_PZ7020_BOOT.BIN` | `--image GPOS_v2.1_PZ7020_BOOT.BIN` | Its path, if it's in a different folder |

Both scripts check the image's SHA-256 against the release before writing anything, and stop if the download is damaged.

## Then boot

1. Put the card in the board.
2. Set the boot-mode jumpers to **SD**.
3. Open a serial terminal at **115200 baud, 8-N-1**.
4. Power on. You'll see the boot log, then `gpos>`.

Next: [Getting started](../docs/GETTING_STARTED.md). macOS is not supported yet.
