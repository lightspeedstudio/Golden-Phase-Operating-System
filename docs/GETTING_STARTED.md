# Getting started

How to boot Golden Phase OS on the board and reach the `gpos>` prompt.

## What you need

| Item | Details |
|---|---|
| Board | **Zynq-7000 PZ7020** (ARM Cortex-A9 dual core + FPGA) |
| microSD card | 32 GB or larger |
| USB-UART | Connected to the board's PS UART0 |
| Serial terminal | Any terminal at **115200 baud, 8-N-1** |
| Image | `GPOS_v2.1_PZ7020_BOOT.BIN` from the [Releases](https://github.com/lightspeedstudio/Golden-Phase-Operating-System/releases) page |

## 1. Check the download

```powershell
Get-FileHash GPOS_v2.1_PZ7020_BOOT.BIN
```

The SHA-256 must match the value on the release page.

## 2. Prepare the SD card

Golden Phase OS needs a specific card layout. **A plain FAT32 card will not boot**: the kernel stops with `fsj: no partition 1`.

| Partition | Type | Size | Contents |
|---|---|---|---|
| 0 | FAT32 (0x0C), active, starts at 1 MiB | The rest of the card | `BOOT.BIN` |
| 1 | Journal (0xDA) | 8 MiB, at the end of the card | The PhaseFS journal |

The card scripts in [`setup/`](../setup/README.md) build this layout for you (Windows and Linux).

## 3. Copy the image

Copy `GPOS_v2.1_PZ7020_BOOT.BIN` to the root of the FAT32 partition and rename it to **`BOOT.BIN`**.

## 4. Boot

1. Set the board's boot-mode jumpers to **SD**.
2. Open your serial terminal at **115200 8-N-1**.
3. Power on the board.

A good boot looks like this:

```
GP-S1 BEGIN
...
SD FAT BOOT.BIN PASS
BOOT AUTH SOFTWARE PASS (no hardware root of trust)
PL PASS
HANDOFF PASS
JUMP 00100060
fsj: partition 1 ...
Golden Phase Operating System boot splash
...
G1P TRACE pass=64 fail=0
PCPU ISA2 SUMMARY pass=19 fail=0
gpos>
```

## 5. First commands

| Step | Command | What it does |
|---|---|---|
| 1 | `help` | Lists all commands |
| 2 | `passwd` | Sets the Root password. A new card has none; you choose it |
| 3 | `login` | Logs in as Root |
| 4 | `phasedoctor` | Runs the read-only diagnostic suite |
| 5 | `mod app.install` then `phasedoctor --live` | Runs the full on-board exercises, including the math on the physical Phase CPU |

See [COMMANDS.md](COMMANDS.md) for every command.

## Troubleshooting

| You see | Cause |
|---|---|
| Nothing on the serial port | Wrong COM port or baud rate, or the jumpers are not set to SD |
| `fsj: no partition 1` then `boot failed` | The card is missing the 8 MiB journal partition (step 2) |
| Stops before `HANDOFF PASS` | The file is not named `BOOT.BIN`, or it is not in the root of the FAT32 partition |
